import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../core/domain/party_kind.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/calculator.dart';
import '../../../core/photos/photo_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/entry_draft.dart';
import '../../../shared/widgets/bill_photo.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/calc_amount_card.dart';
import '../../../shared/widgets/calc_keypad.dart';
import '../../../shared/widgets/discard_guard.dart';
import '../../../shared/widgets/kind_widgets.dart';
import '../../../shared/widgets/party_avatar.dart';
import '../../../shared/widgets/toast.dart';
import '../../bill/presentation/customer_picker.dart';
import '../../entries/application/entry_rules.dart';
import '../../entries/application/saved_entry.dart';
import '../../entries/presentation/over_limit_sheet.dart';
import '../../parties/application/party_providers.dart';
import '../application/pending_bills.dart';

/// What opens the Handwritten bill screen.
class HandBillArgs {
  const HandBillArgs({
    this.photo,
    this.kind = HandKind.supplier,
    this.partyId,
    this.unreadable = false,
  });

  final StoredPhoto? photo;
  final HandKind kind;
  final int? partyId;

  /// The bill could not be read: say so (brief §9.1 #10).
  final bool unreadable;
}

/// Handwritten bill (brief §7.3 #13, canvas HandBill): CASH SALE /
/// CUSTOMER / SUPPLIER, the photo, the party, the total on the keypad,
/// "Add items now or later". Saved with `detailsStatus = pending`, so it
/// waits in Bills to complete; items never change the total.
class HandBillScreen extends ConsumerStatefulWidget {
  const HandBillScreen({super.key, this.args = const HandBillArgs()});

  final HandBillArgs args;

  @override
  ConsumerState<HandBillScreen> createState() => _HandBillScreenState();
}

class _HandBillScreenState extends ConsumerState<HandBillScreen> {
  late HandKind _kind = widget.args.kind;
  late StoredPhoto? _photo = widget.args.photo;
  late final PhotoStore _photos;
  CalcBuffer _calc = const CalcBuffer();
  Party? _picked;
  bool _itemsNow = false;
  bool _saving = false;

  int get _amount => _calc.evaluate() ?? 0;

  PartyKind? get _partyKind => switch (_kind) {
    HandKind.cashSale => null,
    HandKind.customer => PartyKind.customer,
    HandKind.supplier => PartyKind.supplier,
  };

  @override
  void initState() {
    super.initState();
    _photos = ref.read(photoStoreProvider);
  }

  @override
  void dispose() {
    final unsaved = _photo;
    if (unsaved != null) unawaited(_photos.delete(unsaved));
    super.dispose();
  }

  Party? get _party {
    final want = _partyKind;
    if (want == null) return null;
    final id = widget.args.partyId;
    final fixed = id == null ? null : ref.watch(partyProvider(id)).value;
    final p = _picked ?? fixed;
    return p != null && p.kind == want ? p : null;
  }

  void _onKey(String k) {
    unawaited(HapticFeedback.selectionClick());
    setState(() => _calc = _calc.press(k));
  }

  Future<void> _pickParty() async {
    final kind = _partyKind;
    if (kind == null) return;
    final p = await pickParty(context, kind);
    if (p != null) setState(() => _picked = p);
  }

  Future<void> _save({bool paidNow = false}) async {
    final l10n = context.l10n;
    if (_saving) return;
    final amount = _amount;
    if (amount <= 0) {
      showToast(context, l10n.enterAmount);
      return;
    }
    var party = _party;
    final pk = _partyKind;
    if (pk != null && party == null) {
      party = await pickParty(context, pk);
      if (party == null || !mounted) return;
      setState(() => _picked = party);
    }
    if (party != null &&
        !paidNow &&
        EntryRules.overLimit(party, EntryKind.gave, amount) &&
        _kind == HandKind.customer) {
      final choice = await showOverLimitSheet(
        context,
        party: party,
        amount: amount,
        allowPartial: false,
      );
      if (!mounted) return;
      switch (choice) {
        case null || GiveUpToLimit():
          return;
        case AskToPayFirst():
          await context.push(Routes.paymentReminder(party.id));
          return;
        case GiveAnyway():
          break;
      }
    }
    setState(() => _saving = true);
    final db = ref.read(databaseProvider);
    final biz = ref.read(businessIdProvider);
    final ledger = ref.read(ledgerRepositoryProvider);
    final cash = (await ref.read(shopRepositoryProvider).cashAccount(biz)).id;
    final now = DateTime.now();
    final photo = _photo;
    final int id;
    try {
      id = await ledger.addEntry(
        EntryDraft(
          businessId: biz,
          partyId: party?.id,
          kind: switch (_kind) {
            HandKind.cashSale => EntryKind.cashIn,
            HandKind.customer => EntryKind.gave,
            HandKind.supplier => EntryKind.bought,
          },
          isSale: _kind == HandKind.cashSale,
          accountId: _kind == HandKind.cashSale ? cash : null,
          amount: amount,
          date: now,
          photoPath: photo?.photo,
          thumbPath: photo?.thumb,
          detailsStatus: DetailsStatus.pending,
          source: EntrySource.scan,
        ),
      );
      // Paid at the counter: the bill and its payment, so the balance
      // nets to zero and the cash book shows the money.
      if (paidNow && party != null) {
        await ledger.addEntry(
          EntryDraft(
            businessId: biz,
            partyId: party.id,
            kind: _kind == HandKind.customer ? EntryKind.got : EntryKind.paid,
            accountId: cash,
            amount: amount,
            date: now.add(const Duration(seconds: 1)),
            note: l10n.paidForBill,
            source: EntrySource.scan,
          ),
        );
      }
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      rethrow;
    }
    _photo = null;
    if (!mounted) return;
    if (_itemsNow) {
      context.pushReplacement(Routes.completeBill(id));
      return;
    }
    final saved = await SavedEntry.load(db, id, againLocation: Routes.scan());
    if (!mounted) return;
    context.pushReplacement(Routes.saved, extra: saved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final amount = _amount;
    final party = _party;
    final photo = _photo;
    final red = _kind != HandKind.cashSale;
    final color = red ? AppColors.red : AppColors.green;
    final money = fmt.format(amount);

    return DiscardGuard(
      dirty: (amount > 0 || photo != null) && !_saving,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.handwrittenBill),
              Text(
                photo == null ? l10n.handBillSubNoPhoto : l10n.handBillSub,
                style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.only(bottom: 12),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: _KindSwitch(
                kind: _kind,
                onChanged: (k) => setState(() => _kind = k),
              ),
            ),
            if (photo != null || _partyKind != null || widget.args.unreadable)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (photo != null) ...[
                        Transform.rotate(
                          angle: -0.035,
                          child: BillThumb(
                            key: const Key('handPhoto'),
                            path: photo.thumb,
                            size: 92,
                            onTap: () => showBillPhoto(context, photo.photo),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (widget.args.unreadable)
                              Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF6E3),
                                  border: Border.all(
                                    color: const Color(0xFFF2D9A6),
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  l10n.couldNotRead,
                                  key: const Key('couldNotRead'),
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    height: 1.4,
                                    color: Color(0xFF6B4600),
                                  ),
                                ),
                              ),
                            if (_partyKind != null)
                              _PartyButton(
                                party: party,
                                kind: _partyKind!,
                                onTap: _pickParty,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            CalcAmountCard(
              calc: _calc,
              color: color,
              fmt: fmt,
              footer: '',
              label: l10n.billTotal,
              margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
              child: TextButton.icon(
                key: const Key('addItemsNow'),
                style: TextButton.styleFrom(
                  alignment: AlignmentDirectional.centerStart,
                  minimumSize: const Size(0, 44),
                ),
                onPressed: () => setState(() => _itemsNow = !_itemsNow),
                icon: Icon(
                  _itemsNow
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  color: AppColors.indigo,
                ),
                label: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${l10n.addItemsNow} '),
                      if (!_itemsNow)
                        TextSpan(
                          text: l10n.orLaterFromBills,
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            color: AppColors.muted,
                          ),
                        ),
                    ],
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.indigo,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CalcKeypad(onKey: _onKey, keyHeight: 50),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.cardBorder)),
          ),
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            12 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: BigButton(
                  key: const Key('handSave'),
                  icon: _kind == HandKind.cashSale
                      ? Icons.payments_outlined
                      : Icons.receipt_long_rounded,
                  label: switch (_kind) {
                    HandKind.cashSale => l10n.cashSaleAmount(money),
                    HandKind.customer => l10n.creditAmount(money),
                    HandKind.supplier => l10n.boughtAmount(money),
                  },
                  color: color,
                  onPressed: _saving ? null : _save,
                ),
              ),
              if (_kind != HandKind.cashSale) ...[
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: BigButton(
                    key: const Key('handPaid'),
                    icon: Icons.check_rounded,
                    label: l10n.paid,
                    color: AppColors.green,
                    onPressed: _saving ? null : () => _save(paidNow: true),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _KindSwitch extends StatelessWidget {
  const _KindSwitch({required this.kind, required this.onChanged});

  final HandKind kind;
  final ValueChanged<HandKind> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget seg(HandKind k, IconData icon, String label, Color on) {
      final selected = k == kind;
      return Expanded(
        child: Material(
          color: selected ? on : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          child: InkWell(
            key: ValueKey('hand${k.name}'),
            borderRadius: BorderRadius.circular(11),
            onTap: () => onChanged(k),
            child: SizedBox(
              height: 38,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 16,
                    color: selected ? Colors.white : AppColors.muted,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        letterSpacing: 0.5,
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w700,
                        color: selected ? Colors.white : AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFECE8DF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            seg(
              HandKind.cashSale,
              Icons.payments_outlined,
              l10n.cashSaleCaps,
              AppColors.green,
            ),
            const SizedBox(width: 4),
            seg(
              HandKind.customer,
              PartyKind.customer.icon,
              l10n.customer.toUpperCase(),
              PartyKind.customer.line,
            ),
            const SizedBox(width: 4),
            seg(
              HandKind.supplier,
              PartyKind.supplier.icon,
              l10n.supplier.toUpperCase(),
              PartyKind.supplier.line,
            ),
          ],
        ),
      ),
    );
  }
}

class _PartyButton extends StatelessWidget {
  const _PartyButton({
    required this.party,
    required this.kind,
    required this.onTap,
  });

  final Party? party;
  final PartyKind kind;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = party;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.cardBorder),
      ),
      child: InkWell(
        key: const Key('handParty'),
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              if (p != null)
                PartyAvatar(name: p.name, size: 28)
              else
                Icon(kind.icon, size: 22, color: AppColors.muted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  p?.name ??
                      (kind.isCustomer ? l10n.pickCustomer : l10n.pickSupplier),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: p == null ? AppColors.indigo : AppColors.ink,
                  ),
                ),
              ),
              const Icon(Icons.unfold_more_rounded, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
