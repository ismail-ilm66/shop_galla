import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/router.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/money_format.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/segmented_tabs.dart';
import '../../accounts/data/account_queries.dart';
import '../../accounts/presentation/account_text.dart';
import '../../entries/presentation/entry_details_sheet.dart';
import '../../expenses/presentation/expense_text.dart';
import '../../expenses/presentation/shop_expenses_view.dart';
import '../application/cash_providers.dart';

/// Cash book tab (brief §7.1 #5): Daily cash (cash in hand, in / out,
/// the day's entries, Cash out / Cash in) | Shop expenses.
class CashBookScreen extends ConsumerStatefulWidget {
  const CashBookScreen({super.key});

  @override
  ConsumerState<CashBookScreen> createState() => _CashBookScreenState();
}

class _CashBookScreenState extends ConsumerState<CashBookScreen> {
  int _tab = 0;
  DateTime _day = dayOf(DateTime.now());
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  Future<void> _pickMonth() async {
    final l10n = context.l10n;
    final now = DateTime.now();
    final months = [
      for (var i = 0; i < 12; i++) DateTime(now.year, now.month - i),
    ];
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.6,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final m in months)
                ListTile(
                  title: Text(monthLabel(l10n, m)),
                  selected: m == _month,
                  onTap: () => Navigator.pop(context, m),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) setState(() => _month = picked);
  }

  Future<void> _pickDay() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (d != null) setState(() => _day = dayOf(d));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = dayOf(DateTime.now());
    final dayLabel = _day == today
        ? l10n.todayWithDate(monthDay(l10n, _day))
        : shortDate(l10n, _day);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.cashBookTab,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (_tab == 0)
                    PillButton(
                      key: const Key('cashDayPill'),
                      icon: Icons.calendar_today_outlined,
                      label: dayLabel,
                      onPressed: _pickDay,
                    )
                  else
                    PillButton(
                      key: const Key('expenseMonthPill'),
                      icon: Icons.calendar_month_outlined,
                      label: monthLabel(l10n, _month),
                      onPressed: _pickMonth,
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: SegmentedTabs(
                labels: [l10n.dailyCash, l10n.shopExpenses],
                selected: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
            ),
            Expanded(
              child: _tab == 0
                  ? _DailyCash(day: _day, isToday: _day == today)
                  : ShopExpensesView(month: _month),
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyCash extends ConsumerWidget {
  const _DailyCash({required this.day, required this.isToday});

  final DateTime day;
  final bool isToday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final data = ref.watch(cashDayProvider(day));
    final lines = data?.lines ?? const <AccountLine>[];
    final hand = fmt.parts(data?.closing ?? 0);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              AppCard(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isToday ? l10n.cashInHand : l10n.cashAtDayEnd,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),
                    AmountText(
                      key: const Key('cashInHand'),
                      sign: hand.sign,
                      symbol: hand.symbol,
                      number: hand.number,
                      size: 32,
                      symbolSize: 20,
                      color: (data?.closing ?? 0) < 0
                          ? AppColors.red
                          : AppColors.ink,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _Figure(
                            key: const Key('cashInToday'),
                            label: isToday ? l10n.inToday : l10n.inThatDay,
                            amount: data?.moneyIn ?? 0,
                            fmt: fmt,
                            color: AppColors.green,
                            tint: const Color(0xFFE9F6EF),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _Figure(
                            key: const Key('cashOutToday'),
                            label: isToday ? l10n.outToday : l10n.outThatDay,
                            amount: data?.moneyOut ?? 0,
                            fmt: fmt,
                            color: AppColors.red,
                            tint: const Color(0xFFFCEDEC),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.entriesCount(lines.length),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      l10n.openingAmount(fmt.format(data?.opening ?? 0)),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              if (data != null && lines.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    l10n.noCashToday,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                )
              else
                AppCard(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      for (var i = 0; i < lines.length; i++) ...[
                        if (i > 0)
                          const Divider(
                            height: 1,
                            indent: 66,
                            color: AppColors.separator,
                          ),
                        _CashRow(line: lines[i], fmt: fmt),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: BigButton(
                  key: const Key('cashOutButton'),
                  label: l10n.cashOut,
                  icon: Icons.remove_rounded,
                  color: AppColors.red,
                  onPressed: () =>
                      context.push(Routes.cashEntry(EntryKind.cashOut)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BigButton(
                  key: const Key('cashInButton'),
                  label: l10n.cashIn,
                  icon: Icons.add_rounded,
                  color: AppColors.green,
                  onPressed: () =>
                      context.push(Routes.cashEntry(EntryKind.cashIn)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    super.key,
    required this.label,
    required this.amount,
    required this.fmt,
    required this.color,
    required this.tint,
  });

  final String label;
  final int amount;
  final MoneyFormat fmt;
  final Color color;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final p = fmt.parts(amount);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: AmountText(
              symbol: p.symbol,
              number: p.number,
              size: 18,
              symbolSize: 13,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _CashRow extends StatelessWidget {
  const _CashRow({required this.line, required this.fmt});

  final AccountLine line;
  final MoneyFormat fmt;

  IconData get _icon {
    final e = line.entry;
    return switch (e.kind) {
      EntryKind.expense => expenseIcon(line.categoryIcon ?? ''),
      EntryKind.transferIn || EntryKind.transferOut => Icons.swap_horiz_rounded,
      EntryKind.got || EntryKind.paid => Icons.person_outline_rounded,
      EntryKind.cashIn when e.isSale => Icons.storefront_outlined,
      EntryKind.opening => Icons.flag_outlined,
      _ =>
        line.delta >= 0 ? Icons.south_west_rounded : Icons.north_east_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (title, _) = accountLineText(l10n, fmt, line, inStatement: true);
    final into = line.delta >= 0;
    final color = into ? AppColors.green : AppColors.red;
    final p = fmt.parts(line.delta, signed: true);
    final note = line.entry.note?.trim();
    final sub = [
      timeOfDay(l10n, line.entry.date),
      if (note != null && note.isNotEmpty && note != title) note,
    ].join(' · ');
    return InkWell(
      onTap: () => showEntryDetails(context, line.entry.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: into ? const Color(0xFFE3F3EB) : const Color(0xFFFCEDEC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_icon, size: 20, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            AmountText(
              sign: p.sign,
              symbol: p.symbol,
              number: p.number,
              size: 15.5,
              symbolSize: 11,
              color: color,
            ),
          ],
        ),
      ),
    );
  }
}
