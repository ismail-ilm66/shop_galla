import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../core/domain/party_kind.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/discard_guard.dart';
import '../../../shared/widgets/kind_widgets.dart';
import '../../../shared/widgets/party_avatar.dart';
import '../../bill/presentation/customer_picker.dart';
import '../../entries/application/entry_rules.dart';
import '../../entries/application/saved_entry.dart';
import '../../entries/presentation/over_limit_sheet.dart';
import '../../parties/application/party_providers.dart';
import '../../products/presentation/product_text.dart';
import '../application/voice_bill.dart';
import '../domain/voice_bill_parser.dart';
import 'voice_bill_screen.dart';
import 'voice_line_sheet.dart';

/// Check & save (brief §7.13.4, canvas VoiceBillReview): every line with
/// its amount; amber lines must be fixed first, so a guess is never saved.
class VoiceBillCheckScreen extends ConsumerStatefulWidget {
  const VoiceBillCheckScreen({super.key, required this.draft});

  final VoiceBillDraft draft;

  @override
  ConsumerState<VoiceBillCheckScreen> createState() =>
      _VoiceBillCheckScreenState();
}

class _VoiceBillCheckScreenState extends ConsumerState<VoiceBillCheckScreen> {
  late final _lines = [...widget.draft.lines];
  final _at = DateTime.now();
  Party? _picked;
  bool _saving = false;

  Party? get _party {
    final id = widget.draft.partyId;
    if (id == null) return _picked;
    return ref.watch(partyProvider(id)).value ?? _picked;
  }

  int get _total => _lines.fold(0, (t, l) => t + (l.price ?? 0));
  bool get _amber => _lines.any((l) => l.amber);

  Future<void> _fix(BillVoiceLine l) async {
    final out = await showVoiceLineSheet(context, l);
    if (!mounted) return;
    switch (out) {
      case LineSaved(:final line):
        setState(() => _lines[_lines.indexOf(l)] = line);
      case LineRemoved():
        setState(() => _lines.remove(l));
      case null:
        break;
    }
  }

  void _useLast(BillVoiceLine l) => setState(() {
    l
      ..price = l.lastPrice
      ..issue = LineIssue.none;
  });

  Future<void> _addByVoice() async {
    final more = await context.push<List<BillVoiceLine>>(
      Routes.voiceBill,
      extra: const VoiceBillArgs(addMore: true),
    );
    if (more != null && mounted) setState(() => _lines.addAll(more));
  }

  Future<void> _typeItem() async {
    final out = await showVoiceLineSheet(
      context,
      BillVoiceLine(
        heard: '',
        name: '',
        qty: 1000,
        unit: 'piece',
        source: LineSource.typed,
      ),
      canRemove: false,
    );
    if (out case LineSaved(:final line) when mounted) {
      setState(() => _lines.add(line));
    }
  }

  Future<void> _save({required bool udhaar}) async {
    if (_saving || _lines.isEmpty || _amber) return;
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
    final id = await saveVoiceBill(
      db: db,
      ledger: ref.read(ledgerRepositoryProvider),
      products: ref.read(productRepositoryProvider),
      businessId: biz,
      lines: _lines,
      heard: [
        for (final l in _lines)
          if (l.source == LineSource.voice && l.heard.isNotEmpty) l.heard,
      ].join(', '),
      party: udhaar ? party : null,
      cashAccountId: cash,
    );
    final saved = await SavedEntry.load(
      db,
      id,
      againLocation: Routes.voiceBill,
    );
    if (!mounted) return;
    _lines.clear();
    context.pushReplacement(Routes.saved, extra: saved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final party = _party;
    final total = _total;
    final amber = _lines.where((l) => l.amber).toList();
    final blocked = _lines.isEmpty || amber.isNotEmpty || _saving;
    final unpriced = [
      for (final l in amber)
        if (l.price == null) l.name,
    ];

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
                                key: const Key('voicePickCustomer'),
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
                                l10n.voiceBillToday(timeOfDay(l10n, _at)),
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
                  if (amber.isNotEmpty)
                    Container(
                      key: const Key('voiceBillBanner'),
                      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.amberTint,
                        border: Border.all(
                          color: AppColors.amber.withValues(alpha: 0.35),
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: AppColors.amber,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              unpriced.length == amber.length
                                  ? l10n.linesNeedPrice(amber.length)
                                  : l10n.linesNeedCheck(amber.length),
                              style: const TextStyle(
                                color: AppColors.amber,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 7),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.inThisBill(_lines.length), style: _colStyle),
                        Text(l10n.amountCol, style: _colStyle),
                      ],
                    ),
                  ),
                  if (_lines.isNotEmpty)
                    AppCard(
                      child: Column(
                        children: [
                          for (final (i, l) in _lines.indexed) ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                color: AppColors.separator,
                              ),
                            Dismissible(
                              key: ObjectKey(l),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                color: AppColors.red,
                                alignment: AlignmentDirectional.centerEnd,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                child: Text(
                                  l10n.removeLine,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              onDismissed: (_) =>
                                  setState(() => _lines.remove(l)),
                              child: _VoiceLineRow(
                                key: ValueKey('voiceLine$i'),
                                line: l,
                                index: i,
                                onTap: () => _fix(l),
                                onUseLast: () => _useLast(l),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  for (final (key, icon, label, onTap) in [
                    (
                      'voiceAddByVoice',
                      Icons.mic_none_rounded,
                      l10n.addByVoice,
                      _addByVoice,
                    ),
                    (
                      'voiceTypeItem',
                      Icons.keyboard_outlined,
                      l10n.typeAnItem,
                      _typeItem,
                    ),
                  ])
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton.icon(
                          key: Key(key),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.ink,
                            side: const BorderSide(
                              color: AppColors.fieldBorder,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: onTap,
                          icon: Icon(icon, color: AppColors.indigo),
                          label: Text(label),
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(30, 16, 30, 0),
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
                          key: const Key('voiceCheckTotal'),
                          symbol: fmt.parts(total).symbol,
                          number: fmt.parts(total).number,
                          size: 20,
                          symbolSize: 14,
                        ),
                      ],
                    ),
                  ),
                  if (unpriced.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(30, 2, 30, 0),
                      child: Text(
                        l10n.whenPriced(unpriced.join(', ')),
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.amber,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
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
                  key: const Key('voiceUdhaar'),
                  label: l10n.onCreditButton,
                  subtitle: l10n.addToKhata(fmt.format(total)),
                  color: AppColors.red,
                  height: 60,
                  onPressed: blocked ? null : () => _save(udhaar: true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BigButton(
                  key: const Key('voiceCashSale'),
                  label: l10n.cashSale,
                  subtitle: l10n.paidNow,
                  color: AppColors.green,
                  height: 60,
                  onPressed: blocked ? null : () => _save(udhaar: false),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VoiceLineRow extends ConsumerWidget {
  const _VoiceLineRow({
    super.key,
    required this.line,
    required this.index,
    required this.onTap,
    required this.onUseLast,
  });

  final BillVoiceLine line;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onUseLast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final l = line;
    final qty = voiceQtyText(l10n, l.qty, l.unit);
    final each = l.unitPrice;
    final sub = switch (l.issue) {
      LineIssue.noPrice => '$qty · ${l10n.priceNotHeard}',
      LineIssue.priceCheck when l.lastPrice != null =>
        '$qty · ${l10n.lastTimeAmount(fmt.format(l.lastPrice!))}',
      LineIssue.whichItem => '$qty · ${l10n.whichItem}',
      _ =>
        each == null || l.unit == 'piece' && l.qty == 1000
            ? qty
            : '$qty · ${priceText(l10n, fmt, each, l.unit)}',
    };
    final price = l.price;
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: l.amber
            ? const BoxDecoration(
                color: AppColors.amberTint,
                border: BorderDirectional(
                  start: BorderSide(color: AppColors.saffron, width: 4),
                ),
              )
            : null,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          l.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (l.isNew && !l.amber) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.customerBand,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            l10n.newItemTag,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.indigo,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    sub,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: l.amber ? AppColors.amber : AppColors.muted,
                      fontWeight: l.amber ? FontWeight.w600 : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (l.amber &&
                l.lastPrice != null &&
                l.issue != LineIssue.whichItem)
              OutlinedButton(
                key: ValueKey('voiceUse$index'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.amber,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.saffron),
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: onUseLast,
                child: Text(l10n.useAmount(fmt.format(l.lastPrice!))),
              )
            else if (price != null)
              AmountText(
                symbol: fmt.parts(price).symbol,
                number: fmt.parts(price).number,
                size: 16,
                symbolSize: 11,
                color: l.amber ? AppColors.amber : AppColors.ink,
              ),
          ],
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
