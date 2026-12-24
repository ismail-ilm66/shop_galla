import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/money_format.dart';
import '../../../core/share/a4_pages.dart';
import '../../../core/share/offscreen.dart';
import '../../../core/share/share_service.dart';
import '../../../core/share/xlsx.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../data/db/app_database.dart';
import '../../entries/presentation/entry_text.dart';
import '../../khata/application/khata_providers.dart';
import '../../khata/data/khata_queries.dart';
import '../../statement/presentation/statement_pages.dart' show statementPeriod;
import '../application/report_providers.dart';
import '../data/report_queries.dart';
import 'reports_screen.dart' show bucketLabel;

/// PDF or Excel, then the share sheet.
Future<void> showReportExport(
  BuildContext context,
  WidgetRef ref,
  ReportRange range,
) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  showDragHandle: true,
  builder: (sheet) {
    final l10n = sheet.l10n;
    Future<void> go(bool pdf) async {
      Navigator.pop(sheet);
      await (pdf ? exportReportPdf : exportReportXlsx)(context, ref, range);
    }

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              l10n.exportReport,
              style: Theme.of(sheet).textTheme.titleLarge,
            ),
          ),
          ListTile(
            key: const Key('exportPdf'),
            leading: const Icon(
              Icons.picture_as_pdf_outlined,
              color: AppColors.red,
            ),
            title: Text(l10n.pdf),
            subtitle: Text(l10n.exportPdfSub),
            onTap: () => go(true),
          ),
          ListTile(
            key: const Key('exportExcel'),
            leading: const Icon(
              Icons.table_chart_outlined,
              color: AppColors.green,
            ),
            title: Text(l10n.excel),
            subtitle: Text(l10n.exportExcelSub),
            onTap: () => go(false),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  },
);

/// What a report export reads once.
typedef ReportData = ({
  Business business,
  FlowReport flow,
  DuesByAge ages,
  List<Party> balances,
});

Future<ReportData> _load(WidgetRef ref, ReportRange range) async {
  final q = ref.read(reportQueriesProvider);
  final biz = ref.read(businessIdProvider);
  final business = ref.read(currentBusinessProvider).value!;
  return (
    business: business,
    flow: await q.watchFlow(biz, range).first,
    ages: await ref
        .read(khataQueriesProvider)
        .watchDuesByAge(biz, DateTime.now())
        .first,
    balances: await q.openBalances(biz),
  );
}

String _base(AppLocalizations l10n, ReportRange r) {
  String d(DateTime x) =>
      '${x.year}${x.month.toString().padLeft(2, '0')}'
      '${x.day.toString().padLeft(2, '0')}';
  return 'Galla-Report-${d(r.from)}-${d(r.to)}';
}

Future<void> exportReportPdf(
  BuildContext context,
  WidgetRef ref,
  ReportRange range,
) async {
  final l10n = context.l10n;
  final fmt = ref.read(moneyFormatProvider);
  final view = View.of(context);
  final share = ref.read(shareServiceProvider);
  final data = await _load(ref, range);
  final pages = ReportPages(data, range, l10n, fmt);
  final bytes = await pagesToPdf(
    pages.all,
    view: view,
    title: '${data.business.name} · ${l10n.reportTitle}',
  );
  final path = await share.writeFile('${_base(l10n, range)}.pdf', bytes);
  await share.toOtherApps(path: path, mime: 'application/pdf');
}

Future<void> exportReportXlsx(
  BuildContext context,
  WidgetRef ref,
  ReportRange range,
) async {
  final l10n = context.l10n;
  final share = ref.read(shareServiceProvider);
  final biz = ref.read(businessIdProvider);
  final q = ref.read(reportQueriesProvider);
  final entries = await q.entries(biz, range);
  final balances = await q.openBalances(biz);
  // Major units with decimals, so Excel can add them up.
  double money(int minor) => minor / 100;
  final sheets = [
    XlsxSheet(
      l10n.sheetEntries,
      [l10n.date, l10n.colWho, l10n.name, l10n.colType, l10n.amount, l10n.note],
      [
        for (final e in entries)
          [
            e.entry.date,
            e.partyKind.isCustomer ? l10n.customer : l10n.supplier,
            e.partyName,
            kindVerb(l10n, e.entry.kind),
            money(e.entry.amount),
            e.entry.note,
          ],
      ],
      widths: [12, 14, 24, 14, 12, 30],
    ),
    XlsxSheet(
      l10n.sheetBalances,
      [l10n.name, l10n.colWho, l10n.colPhone, l10n.dueDate, l10n.balance],
      [
        for (final p in balances)
          [
            p.name,
            p.kind.isCustomer ? l10n.customer : l10n.supplier,
            p.phone,
            p.dueDate,
            money(p.balance),
          ],
      ],
      widths: [24, 14, 16, 12, 12],
    ),
  ];
  final bytes = await Isolate.run(() => buildXlsx(sheets));
  final path = await share.writeFile('${_base(l10n, range)}.xlsx', bytes);
  await share.toOtherApps(
    path: path,
    mime: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  );
}

/// The report as A4 pages: header, gave / got per period, dues by age,
/// everyone who owes.
class ReportPages {
  ReportPages(this.data, this.range, this.l10n, this.fmt);

  final ReportData data;
  final ReportRange range;
  final AppLocalizations l10n;
  final MoneyFormat fmt;

  static const _rowH = 20.0;
  static const _headH = 22.0;

  bool get _rtl => const {'ur', 'ar', 'sd', 'ps'}.contains(l10n.localeName);

  late final List<List<Widget>> _pages = _paginate();

  int get count => _pages.length;

  List<Widget> get all => [
    for (var i = 0; i < count; i++)
      A4Page(
        rtl: _rtl,
        footer: l10n.pageOf(i + 1, count),
        style: _t(8, color: AppColors.muted),
        children: _pages[i],
      ),
  ];

  List<List<Widget>> _paginate() {
    final owes = [
      for (final p in data.balances)
        if (p.kind.isCustomer && p.balance > 0) p,
    ];
    final flowHead = _cells([l10n.date, l10n.gaveCol, l10n.gotCol], head: true);
    final owesHead = _cells([
      l10n.name,
      l10n.colPhone,
      l10n.balance,
    ], head: true);
    final blocks = <A4Block>[
      A4Block(70, _header()),
      A4Block(
        70,
        _tiles([
          (l10n.gaveCol, fmt.format(data.flow.gave), AppColors.red),
          (l10n.gotCol, fmt.format(data.flow.got), AppColors.green),
          (l10n.youWillGet, fmt.format(data.ages.total), AppColors.ink),
        ]),
      ),
      A4Block(30, _title(l10n.creditVsCollected)),
      A4Block(_headH, flowHead),
      for (final b in data.flow.buckets)
        A4Block(
          _rowH,
          _cells([
            bucketLabel(l10n, range, b),
            b.gave == 0 ? '' : fmt.number(b.gave),
            b.got == 0 ? '' : fmt.number(b.got),
          ]),
          repeatsHeader: true,
        ),
      A4Block(30, _title(l10n.duesByAge)),
      for (final (label, v) in [
        (l10n.age0to30, data.ages.upTo30),
        (l10n.age31to60, data.ages.days31to60),
        (l10n.age60plus, data.ages.over60),
      ])
        A4Block(_rowH, _cells([label, '', fmt.number(v)])),
      A4Block(30, _title(l10n.everyoneWhoOwes)),
      A4Block(_headH, owesHead),
      if (owes.isEmpty)
        A4Block(
          30,
          Center(
            child: Text(l10n.noDues, style: _t(10, color: AppColors.muted)),
          ),
        ),
      for (final p in owes)
        A4Block(
          _rowH,
          _cells([p.name, p.phone ?? '', fmt.number(p.balance)]),
          repeatsHeader: true,
        ),
    ];
    // Rows after "Everyone who owes" repeat its header; the flow table is
    // short enough to stay on page one.
    return paginateA4(blocks, header: A4Block(_headH, owesHead));
  }

  Widget _header() {
    final b = data.business;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                b.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _t(
                  18,
                  weight: FontWeight.w700,
                  color: AppColors.indigo,
                  family: AppFonts.display,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  l10n.reportTitle.toUpperCase(),
                  style: _t(9, weight: FontWeight.w700, spacing: 0.6),
                ),
                Text(
                  statementPeriod(l10n, range.from, range.to),
                  style: _t(9, color: AppColors.muted),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(height: 2, color: AppColors.indigo),
      ],
    );
  }

  Widget _tiles(List<(String, String, Color)> tiles) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (label, value, color)) in tiles.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F6F2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: _t(8, color: AppColors.muted)),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    style: _t(
                      12,
                      weight: FontWeight.w700,
                      color: color,
                      family: AppFonts.display,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _title(String t) => Align(
    alignment: AlignmentDirectional.bottomStart,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        t.toUpperCase(),
        style: _t(
          8.5,
          weight: FontWeight.w700,
          color: AppColors.muted,
          spacing: 0.6,
        ),
      ),
    ),
  );

  Widget _cells(List<String> c, {bool head = false}) {
    final s = head
        ? _t(8, weight: FontWeight.w700, color: AppColors.muted)
        : _t(9);
    return Container(
      decoration: BoxDecoration(
        color: head ? const Color(0xFFF1EFE9) : null,
        border: head
            ? null
            : const Border(bottom: BorderSide(color: AppColors.separator)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              c[0],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: s,
            ),
          ),
          SizedBox(
            width: 120,
            child: Text(c[1], textAlign: TextAlign.end, style: s),
          ),
          SizedBox(
            width: 100,
            child: Text(
              c[2],
              textAlign: TextAlign.end,
              style: s.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _t(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    String family = AppFonts.body,
    double spacing = 0,
  }) => TextStyle(
    fontFamily: family,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: spacing,
    fontFeatures: AppFonts.tabular,
    decoration: TextDecoration.none,
    height: 1.3,
  );
}
