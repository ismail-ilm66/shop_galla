import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../core/domain/party_kind.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/photos/photo_store.dart';
import '../../../core/money/calculator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/entry_draft.dart';
import '../../../shared/widgets/line_height.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/calc_keypad.dart';
import '../../../shared/widgets/discard_guard.dart';
import '../../../shared/widgets/party_avatar.dart';
import '../../../shared/widgets/segmented_tabs.dart';
import '../../../shared/widgets/toast.dart';
import '../../../shared/widgets/text_prompt.dart';
import '../../accounts/application/accounts_providers.dart';
import '../../khata/application/khata_providers.dart';
import '../../khata/data/khata_queries.dart';
import '../../parties/presentation/party_picker_sheet.dart';
import '../application/entry_rules.dart';
import '../application/saved_entry.dart';
import 'over_limit_sheet.dart';
import '../../scan/presentation/scan_pill.dart';

/// Quick entry · 3 taps (brief §7.2 #7): amount → who → You gave / You got.
/// Tapping a bottom button saves.
class QuickEntryScreen extends ConsumerStatefulWidget {
  const QuickEntryScreen({super.key, this.kind = PartyKind.customer});

  final PartyKind kind;

  static const recentCount = 10;

  @override
  ConsumerState<QuickEntryScreen> createState() => _QuickEntryScreenState();
}

class _QuickEntryScreenState extends ConsumerState<QuickEntryScreen> {
  late PartyKind _kind = widget.kind;
  CalcBuffer _calc = const CalcBuffer();
  Party? _party;
  String? _note;
  DateTime? _due;
  bool _saving = false;

  /// The bill photo; deleted if no entry is saved with it.
  StoredPhoto? _photo;
  late final PhotoStore _photos;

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

  int get _amount => _calc.evaluate() ?? 0;

  void _onKey(String k) {
    HapticFeedback.selectionClick();
    setState(() => _calc = _calc.press(k));
  }

  void _reset() => setState(() {
    _calc = const CalcBuffer();
    _party = null;
    _note = null;
    _due = null;
    _photo = null;
  });

  Future<void> _editNote() async {
    final l10n = context.l10n;
    final v = await showTextPrompt(
      context,
      title: l10n.itemsOrNote,
      initial: _note,
      saveLabel: l10n.done,
      maxLength: 200,
      allowEmpty: true,
      capitalization: TextCapitalization.sentences,
    );
    if (v != null) setState(() => _note = v.isEmpty ? null : v);
  }

  Future<void> _pickDue() async {
    final now = dayOf(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _due ?? now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 2)),
      cancelText: _due == null ? null : context.l10n.removeDate,
    );
    setState(() => _due = picked);
  }

  Future<void> _findOrAdd() async {
    final p = await showPartyPicker(context, _kind);
    if (p != null && mounted) setState(() => _party = p);
  }

  Future<void> _save(EntryKind kind) async {
    final l10n = context.l10n;
    var amount = _amount;
    if (amount <= 0) {
      showToast(context, l10n.enterAmount);
      return;
    }
    // Re-read: the balance may have changed since the name was tapped.
    final db = ref.read(databaseProvider);
    final party = _party == null
        ? null
        : await (db.select(
            db.parties,
          )..where((x) => x.id.equals(_party!.id))).getSingleOrNull();
    if (!mounted) return;
    if (party == null) {
      showToast(context, l10n.pickAName);
      return;
    }
    if (_saving) return;
    if (EntryRules.overLimit(party, kind, amount)) {
      final choice = await showOverLimitSheet(
        context,
        party: party,
        amount: amount,
      );
      if (!mounted) return;
      switch (choice) {
        case null || AskToPayFirst():
          return;
        case GiveUpToLimit(:final amount) when amount > 0:
          setState(() => _calc = CalcBuffer.fromMinor(amount));
        case GiveAnyway() || GiveUpToLimit():
          break;
      }
      amount = _amount;
    }
    setState(() => _saving = true);
    final accounts = ref.read(accountsProvider).value;
    final cash =
        accounts?.where((a) => a.type == AccountType.cash).firstOrNull ??
        await ref.read(shopRepositoryProvider).cashAccount(party.businessId);
    final raises = EntryRules.raisesBalance(kind);
    final id = await ref
        .read(ledgerRepositoryProvider)
        .addEntry(
          EntryDraft(
            businessId: party.businessId,
            partyId: party.id,
            kind: kind,
            amount: amount,
            date: DateTime.now(),
            note: _note,
            dueDate: raises ? _due : null,
            accountId: EntryRules.usesAccount(kind) ? cash.id : null,
            photoPath: _photo?.photo,
            thumbPath: _photo?.thumb,
            source: EntrySource.quick,
          ),
        );
    _photo = null;
    if (!mounted) return;
    final fast = ref.read(lastQuickSaveProvider.notifier).mark(DateTime.now());
    if (fast) {
      // Repeat entries stay fast: a 1-second toast, form ready again.
      final fmt = ref.read(moneyFormatProvider);
      final ledger = ref.read(ledgerRepositoryProvider);
      final removed = l10n.entryRemoved;
      final messenger = ScaffoldMessenger.of(context);
      showToast(
        context,
        l10n.amountSaved(fmt.format(amount)),
        duration: const Duration(seconds: 1),
        actionLabel: l10n.undo,
        onAction: () async {
          await ledger.discardNew(id);
          messenger.showSnackBar(SnackBar(content: Text(removed)));
        },
      );
      _reset();
      setState(() => _saving = false);
      return;
    }
    final saved = await SavedEntry.load(
      db,
      id,
      againLocation: Routes.quickEntry(_kind),
      undoable: true,
    );
    if (!mounted) return;
    context.pushReplacement(Routes.saved, extra: saved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final isCustomer = _kind.isCustomer;
    final recent =
        ref
            .watch(
              partyListProvider((
                kind: _kind,
                search: '',
                sort: PartySort.recent,
                filter: PartyFilter.all,
                limit: QuickEntryScreen.recentCount,
              )),
            )
            .value
            ?.map((r) => r.party)
            .toList() ??
        const <Party>[];
    final parties = [
      if (_party != null && !recent.any((p) => p.id == _party!.id)) _party!,
      ...recent,
    ];
    final amount = _amount;
    final amountText = fmt.format(amount);
    final outKind = isCustomer ? EntryKind.gave : EntryKind.bought;
    final inKind = isCustomer ? EntryKind.got : EntryKind.paid;
    final display = _calc.isEmpty ? '0' : fmt.number(amount);

    return DiscardGuard(
      dirty: (amount > 0 || _photo != null) && !_saving,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.quickEntry,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(
                                        fontSize: 21,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.quickEntryHint,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SquareIconButton(
                            icon: Icons.close_rounded,
                            tooltip: l10n.close,
                            onPressed: () => Navigator.maybePop(context),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text.rich(
                                  key: const Key('quickAmount'),
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '${fmt.currency.symbol} ',
                                        style: const TextStyle(
                                          fontSize: 22,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                      TextSpan(text: display),
                                    ],
                                  ),
                                  style: TextStyle(
                                    fontFamily: AppFonts.display,
                                    fontFamilyFallback: AppFonts.fallback,
                                    fontFeatures: AppFonts.tabular,
                                    fontSize: 40,
                                    fontWeight: FontWeight.w700,
                                    color: _calc.isEmpty
                                        ? AppColors.muted
                                        : AppColors.ink,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (_party != null) ...[
                            const SizedBox(width: 10),
                            Flexible(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Text(
                                  l10n.toName(_party!.name),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: SegmentedTabs(
                        labels: [l10n.customerLabel, l10n.supplierLabel],
                        icons: const [
                          Icons.person_rounded,
                          Icons.local_shipping_rounded,
                        ],
                        uppercase: true,
                        selected: isCustomer ? 0 : 1,
                        selectedColor: AppColors.indigo,
                        selectedTextColor: Colors.white,
                        onChanged: (i) => setState(() {
                          _kind = i == 0
                              ? PartyKind.customer
                              : PartyKind.supplier;
                          _party = null;
                        }),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Text(
                        isCustomer
                            ? l10n.recentCustomers
                            : l10n.recentSuppliers,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                    SizedBox(
                      // Avatar and name; the name grows with the phone's
                      // font size and script (86 at normal size).
                      height:
                          68 +
                          lineHeight(
                            context,
                            const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                        children: [
                          for (final p in parties)
                            _PartyChoice(
                              key: ValueKey('quickParty${p.id}'),
                              name: p.name,
                              selected: _party?.id == p.id,
                              onTap: () => setState(
                                () => _party = _party?.id == p.id ? null : p,
                              ),
                            ),
                          _PartyChoice(
                            key: const Key('quickFindOrAdd'),
                            name: parties.isEmpty
                                ? l10n.newParty
                                : l10n.findOrAdd,
                            isNew: true,
                            onTap: _findOrAdd,
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: CalcKeypad(onKey: _onKey, keyHeight: 54),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          PillButton(
                            icon: Icons.edit_note_rounded,
                            label: _note ?? l10n.note,
                            highlighted: _note != null,
                            height: 34,
                            onPressed: _editNote,
                          ),
                          ScanPill(
                            photo: _photo,
                            supplier: _kind == PartyKind.supplier,
                            height: 34,
                            onChanged: (p) => setState(() => _photo = p),
                          ),
                          PillButton(
                            icon: Icons.event_outlined,
                            label: _due == null
                                ? l10n.dueDate
                                : l10n.dueOn(monthDay(l10n, _due!)),
                            highlighted: _due != null,
                            height: 34,
                            onPressed: _pickDue,
                          ),
                          Text(
                            l10n.optional,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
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
                        key: const Key('quickOutButton'),
                        label: isCustomer ? l10n.youGave : l10n.boughtMaal,
                        subtitle: isCustomer
                            ? l10n.amountUdhaar(amountText)
                            : l10n.amountPurchase(amountText),
                        color: AppColors.red,
                        height: 60,
                        onPressed: _saving ? null : () => _save(outKind),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: BigButton(
                        key: const Key('quickInButton'),
                        label: isCustomer ? l10n.youGot : l10n.paid,
                        subtitle: l10n.amountPayment(amountText),
                        color: AppColors.green,
                        height: 60,
                        onPressed: _saving ? null : () => _save(inKind),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PartyChoice extends StatelessWidget {
  const _PartyChoice({
    super.key,
    required this.name,
    required this.onTap,
    this.selected = false,
    this.isNew = false,
  });

  final String name;
  final VoidCallback onTap;
  final bool selected;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final first = name.split(RegExp(r'\s+')).first;
    return SizedBox(
      width: isNew ? 88 : 68,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Column(
          children: [
            if (isNew)
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: AppColors.dashed, width: 1.5),
                ),
                child: const Icon(Icons.add_rounded, color: AppColors.indigo),
              )
            else
              Padding(
                padding: const EdgeInsets.all(2),
                child: PartyAvatar(name: name, size: 48, ring: selected),
              ),
            const SizedBox(height: 6),
            Text(
              isNew ? name : first,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
