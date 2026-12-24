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
import '../../../core/money/qty.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/entry_draft.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/discard_guard.dart';
import '../../../shared/widgets/kind_widgets.dart';
import '../../../shared/widgets/party_avatar.dart';
import '../../entries/application/entry_rules.dart';
import '../../entries/application/saved_entry.dart';
import '../../entries/presentation/over_limit_sheet.dart';
import '../../parties/application/party_providers.dart';
import '../../products/application/product_providers.dart';
import '../../products/presentation/product_scan_flow.dart';
import '../../voice/application/voice_bill.dart';
import '../../voice/presentation/voice_bill_screen.dart';
import 'customer_picker.dart';

import 'bill_lines.dart';

/// Bill from product list (brief §7.6 #21, canvas PickItems): search, add
/// with a stepper, total, then **Udhaar** (to the customer's khata) or
/// **Cash sale** (to the Cash book).
class BillScreen extends ConsumerStatefulWidget {
  const BillScreen({super.key, this.partyId});

  /// The customer, when opened from their ledger.
  final int? partyId;

  @override
  ConsumerState<BillScreen> createState() => _BillScreenState();
}

class _BillScreenState extends ConsumerState<BillScreen> {
  final _search = TextEditingController();
  String _query = '';
  final _lines = <BillLine>[];
  Party? _picked;
  bool _saving = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Party? get _party {
    final id = widget.partyId;
    if (id == null) return _picked;
    return ref.watch(partyProvider(id)).value ?? _picked;
  }

  int get _total => _lines.fold(0, (t, l) => t + l.total);

  Future<void> _add(Product p) async {
    unawaited(HapticFeedback.selectionClick());
    final i = _lines.indexWhere((l) => l.product.id == p.id);
    if (i >= 0) {
      setState(() => _lines[i].qty += qtyScale);
      return;
    }
    final price = p.unitPrice;
    if (price == null || price <= 0) {
      final line = await _editLine(BillLine(p, qty: qtyScale, price: 0));
      if (line != null) setState(() => _lines.add(line));
      return;
    }
    setState(() => _lines.add(BillLine(p, qty: qtyScale, price: price)));
  }

  void _step(BillLine l, int by) {
    setState(() {
      final next = l.qty + by * qtyScale;
      if (next <= 0) {
        _lines.remove(l);
      } else {
        l.qty = next;
      }
    });
  }

  /// Quantity and price of one line; null when cancelled.
  Future<BillLine?> _editLine(BillLine l) async {
    final out = await showLineSheet(context, l);
    if (out != null && out.qty <= 0) {
      setState(() => _lines.remove(l));
      return null;
    }
    return out;
  }

  Future<void> _tapLine(BillLine l) async {
    final out = await _editLine(l);
    if (out == null) return;
    setState(() {
      l.qty = out.qty;
      l.price = out.price;
    });
  }

  /// Carries the bill over to Voice bill, which adds what is said.
  void _addByVoice() {
    final lines = [
      for (final l in _lines)
        BillVoiceLine(
          heard: '',
          name: l.product.name,
          qty: l.qty,
          unit: l.product.unit,
          price: l.total,
          product: l.product,
          source: LineSource.list,
        ),
    ];
    _lines.clear();
    context.pushReplacement(
      Routes.voiceBill,
      extra: VoiceBillArgs(
        partyId: widget.partyId ?? _picked?.id,
        lines: lines,
      ),
    );
  }

  Future<void> _save({required bool udhaar}) async {
    if (_saving || _lines.isEmpty) return;
    var party = _party;
    if (udhaar && party == null) {
      party = await pickCustomer(context);
      if (party == null || !mounted) return;
      setState(() => _picked = party);
    }
    final amount = _total;
    if (udhaar && EntryRules.overLimit(party!, EntryKind.gave, amount)) {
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
    final cash = udhaar
        ? null
        : (await ref.read(shopRepositoryProvider).cashAccount(biz)).id;
    final id = await ref
        .read(ledgerRepositoryProvider)
        .addEntry(
          EntryDraft(
            businessId: biz,
            partyId: udhaar ? party!.id : null,
            kind: udhaar ? EntryKind.gave : EntryKind.cashIn,
            isSale: !udhaar,
            accountId: cash,
            amount: amount,
            date: DateTime.now(),
            items: [for (final l in _lines) l.toDraft()],
            source: EntrySource.list,
          ),
        );
    final saved = await SavedEntry.load(
      db,
      id,
      againLocation: Routes.bill(partyId: widget.partyId),
    );
    if (!mounted) return;
    _lines.clear();
    context.pushReplacement(Routes.saved, extra: saved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final all = ref.watch(productsProvider).value ?? const <Product>[];
    final aliases = ref.watch(productAliasesProvider).value ?? const {};
    final party = _party;
    final shown = _query.trim().isEmpty
        ? ([...all]..sort((a, b) {
                final c = b.soldCount.compareTo(a.soldCount);
                return c != 0 ? c : a.name.compareTo(b.name);
              }))
              .take(12)
              .toList()
        : searchProducts(all, aliases, _query).take(30).toList();
    final total = _total;

    return DiscardGuard(
      dirty: _lines.isNotEmpty,
      child: Scaffold(
        body: Column(
          children: [
            PartyBand(
              kind: PartyKind.customer,
              child: Row(
                children: [
                  const BackButton(),
                  if (party != null) ...[
                    PartyAvatar(name: party.name, ring: true),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          party?.name ?? l10n.newBill,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            if (party != null)
                              KindChip(
                                kind: PartyKind.customer,
                                label: l10n.customer.toUpperCase(),
                              )
                            else
                              PillButton(
                                key: const Key('billPickCustomer'),
                                icon: Icons.person_outline_rounded,
                                label: l10n.walkIn,
                                height: 28,
                                onPressed: () async {
                                  final p = await pickCustomer(context);
                                  if (p != null) setState(() => _picked = p);
                                },
                              ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                party == null ? '' : l10n.newBill,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: TextField(
                      key: const Key('billSearch'),
                      controller: _search,
                      onChanged: (v) => setState(() => _query = v),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: l10n.searchProducts,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _query.isEmpty
                            ? IconButton(
                                key: const Key('billScanCode'),
                                tooltip: l10n.scanBarcode,
                                icon: const Icon(Icons.qr_code_scanner_rounded),
                                onPressed: () async {
                                  final p = await scanProductCode(context, ref);
                                  if (p != null && mounted) await _add(p);
                                },
                              )
                            : IconButton(
                                tooltip: l10n.close,
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () => setState(() {
                                  _search.clear();
                                  _query = '';
                                }),
                              ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: PillButton(
                        key: const Key('billAddByVoice'),
                        icon: Icons.mic_none_rounded,
                        label: l10n.addByVoice,
                        onPressed: _addByVoice,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (all.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Text(
                            l10n.noProductsYetBill,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.muted),
                          ),
                          const SizedBox(height: 12),
                          PillButton(
                            key: const Key('billAddProduct'),
                            icon: Icons.add_rounded,
                            label: l10n.addProduct,
                            onPressed: () => context.push(Routes.newProduct),
                          ),
                        ],
                      ),
                    )
                  else if (shown.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        l10n.noProductsMatch,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    )
                  else
                    AppCard(
                      child: Column(
                        children: [
                          for (final (i, p) in shown.indexed) ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                indent: 14,
                                color: AppColors.separator,
                              ),
                            ProductResultRow(
                              product: p,
                              query: _query,
                              fmt: fmt,
                              onAdd: () => _add(p),
                            ),
                          ],
                        ],
                      ),
                    ),
                  if (_lines.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 7),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.inThisBill(_lines.length),
                            style: _colStyle,
                          ),
                          Text(l10n.amountCol, style: _colStyle),
                        ],
                      ),
                    ),
                    AppCard(
                      child: Column(
                        children: [
                          for (final (i, l) in _lines.indexed) ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                indent: 14,
                                color: AppColors.separator,
                              ),
                            BillLineRow(
                              key: ValueKey('billLine${l.product.id}'),
                              line: l,
                              fmt: fmt,
                              onLess: () => _step(l, -1),
                              onMore: () => _step(l, 1),
                              onTap: () => _tapLine(l),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(30, 12, 30, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.total,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          AmountText(
                            key: const Key('billTotal'),
                            symbol: fmt.parts(total).symbol,
                            number: fmt.parts(total).number,
                            size: 20,
                            symbolSize: 14,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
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
                child: BigButton(
                  key: const Key('billUdhaar'),
                  label: l10n.onCreditButton,
                  subtitle: l10n.addToKhata(fmt.format(total)),
                  color: AppColors.red,
                  height: 60,
                  onPressed: _lines.isEmpty || _saving
                      ? null
                      : () => _save(udhaar: true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BigButton(
                  key: const Key('billCashSale'),
                  label: l10n.cashSale,
                  subtitle: l10n.paidNow,
                  color: AppColors.green,
                  height: 60,
                  onPressed: _lines.isEmpty || _saving
                      ? null
                      : () => _save(udhaar: false),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _colStyle = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w700,
  letterSpacing: 0.7,
  color: AppColors.muted,
);
