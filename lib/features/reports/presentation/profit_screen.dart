import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../app/formatters.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/money_format.dart';
import '../../../core/money/qty.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/line_height.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../application/report_providers.dart';
import '../data/profit_queries.dart';
import '../data/report_queries.dart';

/// Profit (brief §7 #27): sales − cost of goods − shop expenses for a
/// month; profit by week; most profitable items.
class ProfitScreen extends ConsumerStatefulWidget {
  const ProfitScreen({super.key, this.now});

  /// Test seam for "today".
  final DateTime? now;

  @override
  ConsumerState<ProfitScreen> createState() => _ProfitScreenState();
}

class _ProfitScreenState extends ConsumerState<ProfitScreen> {
  late DateTime _now = widget.now ?? DateTime.now();
  late DateTime _month = DateTime(_now.year, _now.month);

  bool get _isThisMonth =>
      _month.year == _now.year && _month.month == _now.month;

  void _shift(int by) {
    setState(() {
      _now = widget.now ?? DateTime.now();
      _month = DateTime(_month.year, _month.month + by);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final range = ReportRange.month(_month);
    final p = ref.watch(profitProvider(range)).value;
    final monthName = _month.year == _now.year
        ? DateFormat.MMMM(l10n.localeName).format(_month)
        : DateFormat.yMMMM(l10n.localeName).format(_month);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        toolbarHeight: 68,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.profit),
            Text(
              l10n.profitSub(monthName),
              key: const Key('profitMonth'),
              maxLines: 2,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w400,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('profitPrev'),
            tooltip: l10n.previousMonth,
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: () => _shift(-1),
          ),
          IconButton(
            key: const Key('profitNext'),
            tooltip: l10n.nextMonth,
            icon: const Icon(Icons.chevron_right_rounded),
            onPressed: _isThisMonth ? null : () => _shift(1),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: p == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.only(top: 6, bottom: 24),
              children: [
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Column(
                    children: [
                      _Line(l10n.sales, p.sales, fmt, key: const Key('pSales')),
                      _Line(l10n.cogs, -p.cogs, fmt, key: const Key('pCogs')),
                      _Line(
                        l10n.grossProfit,
                        p.gross,
                        fmt,
                        key: const Key('pGross'),
                      ),
                      _Line(
                        l10n.shopExpenses,
                        -p.expenses,
                        fmt,
                        key: const Key('pExpenses'),
                      ),
                      _Line(
                        l10n.netProfit,
                        p.net,
                        fmt,
                        total: true,
                        key: const Key('pNet'),
                      ),
                    ],
                  ),
                ),
                if (p.noCost > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: Container(
                      key: const Key('noItemCost'),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.amberTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: AppColors.amber,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.noItemCost(fmt.format(p.noCost)),
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                AppCard(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: _Weeks(
                    weeks: p.weeks,
                    fmt: fmt,
                    now: _isThisMonth ? _now : null,
                  ),
                ),
                SectionLabel(l10n.mostProfitableItems.toUpperCase()),
                AppCard(
                  child: p.items.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            l10n.noProfitItems,
                            style: const TextStyle(color: AppColors.muted),
                          ),
                        )
                      : Column(
                          children: [
                            for (final (i, it) in p.items.indexed) ...[
                              if (i > 0)
                                const Divider(
                                  height: 1,
                                  indent: 14,
                                  color: AppColors.separator,
                                ),
                              _ItemRow(it, fmt, key: ValueKey('profitItem$i')),
                            ],
                          ],
                        ),
                ),
              ],
            ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(
    this.label,
    this.value,
    this.fmt, {
    super.key,
    this.total = false,
  });

  final String label;
  final int value;
  final MoneyFormat fmt;
  final bool total;

  @override
  Widget build(BuildContext context) {
    final parts = fmt.parts(value);
    final color = total
        ? (value < 0 ? AppColors.red : AppColors.green)
        : (value < 0 ? AppColors.red : AppColors.ink);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: total
          ? null
          : const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.separator)),
            ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: total ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
          AmountText(
            symbol: parts.symbol,
            number: '${parts.sign}${parts.number}',
            size: total ? 17 : 14.5,
            symbolSize: total ? 12 : 10,
            color: color,
          ),
        ],
      ),
    );
  }
}

class _Weeks extends StatelessWidget {
  const _Weeks({required this.weeks, required this.fmt, required this.now});

  final List<ProfitWeek> weeks;
  final MoneyFormat fmt;

  /// Set for the current month: the running week is drawn lighter.
  final DateTime? now;

  static const _maxBar = 103.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final peak = weeks.fold<int>(
      1,
      (m, w) => w.profit.abs() > m ? w.profit.abs() : m,
    );
    final today = now == null ? null : dayOf(now!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.profitByWeek,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        RepaintBoundary(
          child: SizedBox(
            // Bars plus the value and week labels, which grow with the
            // phone's font size and script.
            height:
                _maxBar +
                14 +
                2 *
                    lineHeight(
                      context,
                      const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (i, w) in weeks.indexed)
                  if (today == null || !w.start.isAfter(today))
                    Expanded(
                      key: ValueKey('profitWeek$i'),
                      child: _WeekBar(
                        week: w,
                        label: l10n.weekN(i + 1),
                        value: fmt.compact(w.profit),
                        share: w.profit.abs() / peak,
                        running:
                            today != null &&
                            !today.isBefore(w.start) &&
                            today.isBefore(w.end),
                      ),
                    )
                  else
                    const Expanded(child: SizedBox.shrink()),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WeekBar extends StatelessWidget {
  const _WeekBar({
    required this.week,
    required this.label,
    required this.value,
    required this.share,
    required this.running,
  });

  final ProfitWeek week;
  final String label;
  final String value;
  final double share;
  final bool running;

  @override
  Widget build(BuildContext context) {
    final loss = week.profit < 0;
    final base = loss ? AppColors.red : AppColors.green;
    final color = running ? Color.lerp(base, Colors.white, 0.45)! : base;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          value,
          maxLines: 1,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: loss ? AppColors.red : AppColors.ink,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 34,
          height: week.profit == 0
              ? 2
              : (_Weeks._maxBar * share).clamp(4, _Weeks._maxBar),
          decoration: BoxDecoration(
            color: week.profit == 0 ? AppColors.separator : color,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(8),
              bottom: Radius.circular(3),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.clip,
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow(this.item, this.fmt, {super.key});

  final ItemProfit item;
  final MoneyFormat fmt;

  @override
  Widget build(BuildContext context) {
    final parts = fmt.parts(item.profit);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  context.l10n.soldEach(
                    qtyText(item.qty),
                    fmt.format(item.each),
                  ),
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          AmountText(
            symbol: parts.symbol,
            number: parts.number,
            size: 14.5,
            symbolSize: 10,
            color: AppColors.green,
          ),
        ],
      ),
    );
  }
}
