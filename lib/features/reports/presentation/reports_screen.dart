import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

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
import '../../../shared/widgets/party_avatar.dart';
import '../../khata/application/khata_providers.dart';
import '../../khata/data/khata_queries.dart';
import '../application/report_providers.dart';
import '../data/report_queries.dart';
import 'report_export.dart';

/// Reports (brief §7.1 #6): this week / month / custom; credit given vs
/// collected; dues by age; highest dues; PDF / Excel export.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key, this.now});

  /// Test seam for "today".
  final DateTime? now;

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  int _tab = 0;
  ReportRange? _custom;

  ReportRange get _range {
    final now = widget.now ?? DateTime.now();
    return switch (_tab) {
      0 => ReportRange.week(now),
      1 => ReportRange.month(now),
      _ => _custom ?? ReportRange.month(now),
    };
  }

  Future<void> _pickCustom() async {
    final now = widget.now ?? DateTime.now();
    final r = _range;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: dayOf(now),
      initialDateRange: DateTimeRange(
        start: r.from,
        end: r.to.isAfter(now) ? dayOf(now) : r.to,
      ),
    );
    if (picked == null) return;
    setState(() {
      _custom = ReportRange.custom(picked.start, picked.end);
      _tab = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final range = _range;
    final flow = ref.watch(flowReportProvider(range)).value;
    final ages = ref.watch(customerDuesByAgeProvider).value;
    final top = ref.watch(highestDuesProvider).value ?? const <Party>[];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.reportsTab,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  PillButton(
                    key: const Key('reportExport'),
                    icon: Icons.ios_share_rounded,
                    label: l10n.reportPdfExcel,
                    onPressed: () => showReportExport(context, ref, range),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (i, label) in [
                    l10n.rangeWeek,
                    l10n.rangeMonth,
                    l10n.customRange,
                  ].indexed)
                    PillButton(
                      key: ValueKey('reportRange$i'),
                      label: label,
                      selected: _tab == i,
                      onPressed: i == 2
                          ? _pickCustom
                          : () => setState(() => _tab = i),
                    ),
                ],
              ),
            ),
            if (_tab == 2 && _custom != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Text(
                  '${shortDate(l10n, range.from)} – ${shortDate(l10n, range.to)}',
                  style: const TextStyle(color: AppColors.muted),
                ),
              ),
            const SizedBox(height: 14),
            _ProfitRow(now: widget.now ?? DateTime.now(), fmt: fmt),
            const SizedBox(height: 12),
            AppCard(
              padding: const EdgeInsets.all(16),
              child: _FlowChart(flow: flow, range: range, fmt: fmt),
            ),
            const SizedBox(height: 12),
            AppCard(
              padding: const EdgeInsets.all(16),
              child: _DuesByAge(ages: ages, fmt: fmt),
            ),
            SectionLabel(l10n.highestDues.toUpperCase()),
            AppCard(
              child: top.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        l10n.noDues,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    )
                  : Column(
                      children: [
                        for (final (i, p) in top.indexed) ...[
                          if (i > 0)
                            const Divider(
                              height: 1,
                              indent: 70,
                              color: AppColors.separator,
                            ),
                          ListTile(
                            key: ValueKey('highestDue${p.id}'),
                            leading: PartyAvatar(name: p.name),
                            title: Text(
                              p.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            trailing: AmountText(
                              symbol: fmt.parts(p.balance).symbol,
                              number: fmt.parts(p.balance).number,
                              size: 15,
                              symbolSize: 11,
                              color: AppColors.red,
                            ),
                            onTap: () => context.push(Routes.party(p.id)),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Mon", "1–7", "Dec 1", "Jan": the label under a bar.
String bucketLabel(AppLocalizations l10n, ReportRange range, FlowBucket b) {
  final loc = l10n.localeName;
  return switch (range.unit) {
    BucketUnit.day =>
      range.to.difference(range.from).inDays == 6 &&
              range.from.weekday == DateTime.monday
          ? DateFormat.E(loc).format(b.start)
          : DateFormat.d(loc).format(b.start),
    BucketUnit.week =>
      b.start.month == range.from.month &&
              b.start.year == range.from.year &&
              range.from.day == 1 &&
              range.to.month == range.from.month
          ? l10n.weekOf(
              '${b.start.day}',
              '${b.end.subtract(const Duration(days: 1)).day}',
            )
          : monthDay(l10n, b.start),
    BucketUnit.month => DateFormat.MMM(loc).format(b.start),
  };
}

class _FlowChart extends StatelessWidget {
  const _FlowChart({
    required this.flow,
    required this.range,
    required this.fmt,
  });

  final FlowReport? flow;
  final ReportRange range;
  final MoneyFormat fmt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final f = flow;
    final buckets = f?.buckets ?? const <FlowBucket>[];
    final peak = buckets.fold<int>(
      1,
      (m, b) => [m, b.gave, b.got].reduce((a, c) => a > c ? a : c),
    );
    Widget legend(Color c, String text, Key key) => Row(
      key: key,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            color: c,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.creditVsCollected,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            legend(
              AppColors.red,
              l10n.legendGave(fmt.format(f?.gave ?? 0)),
              const Key('reportGave'),
            ),
            legend(
              AppColors.green,
              l10n.legendGot(fmt.format(f?.got ?? 0)),
              const Key('reportGot'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        // Bars repaint on their own (brief §4.2).
        RepaintBoundary(
          child: SizedBox(
            height: 146,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final b in buckets)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SizedBox(
                          height: 120,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _Bar(b.gave / peak, AppColors.red),
                              const SizedBox(width: 3),
                              _Bar(b.got / peak, AppColors.green),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          bucketLabel(l10n, range, b),
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar(this.share, this.color);

  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 11,
    height: share <= 0 ? 0 : (120 * share).clamp(3, 120),
    decoration: BoxDecoration(
      color: color,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
    ),
  );
}

class _DuesByAge extends StatelessWidget {
  const _DuesByAge({required this.ages, required this.fmt});

  final DuesByAge? ages;
  final MoneyFormat fmt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = ages ?? const DuesByAge(0, 0, 0);
    final total = a.total;
    Widget amount(int v, {double size = 14, Color color = AppColors.ink}) =>
        AmountText(
          symbol: fmt.parts(v).symbol,
          number: fmt.parts(v).number,
          size: size,
          symbolSize: size * 0.72,
          color: color,
        );
    Widget row(String label, int v, Color c, Key key) => Padding(
      key: key,
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              amount(v),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : v / total,
              minHeight: 8,
              color: c,
              backgroundColor: AppColors.segmentTrack,
            ),
          ),
        ],
      ),
    );
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.duesByAge,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
            amount(total, size: 15),
          ],
        ),
        row(l10n.age0to30, a.upTo30, AppColors.green, const Key('age0')),
        row(l10n.age31to60, a.days31to60, AppColors.saffron, const Key('age1')),
        row(l10n.age60plus, a.over60, AppColors.red, const Key('age2')),
      ],
    );
  }
}

/// This month's net profit; opens Profit.
class _ProfitRow extends ConsumerWidget {
  const _ProfitRow({required this.now, required this.fmt});

  final DateTime now;
  final MoneyFormat fmt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = ref.watch(profitProvider(ReportRange.month(now))).value;
    final net = p?.net ?? 0;
    final parts = fmt.parts(net);
    return AppCard(
      child: ListTile(
        key: const Key('openProfit'),
        contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 8),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFE7F4EE),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.trending_up_rounded, color: AppColors.green),
        ),
        title: Text(
          l10n.profitThisMonth,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        subtitle: Text(
          l10n.netProfit,
          style: const TextStyle(color: AppColors.muted, fontSize: 12.5),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AmountText(
              symbol: parts.symbol,
              number: '${parts.sign}${parts.number}',
              size: 15,
              symbolSize: 11,
              color: net < 0 ? AppColors.red : AppColors.green,
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
        onTap: () => context.push(Routes.profit),
      ),
    );
  }
}
