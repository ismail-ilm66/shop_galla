import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/money_format.dart';
import '../../../core/share/a4_pages.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../data/db/app_database.dart';
import '../../entries/presentation/entry_text.dart';
import '../../entries/presentation/history_text.dart';
import '../application/statement_data.dart';

/// "Dec 1 – Dec 22, 2026".
String statementPeriod(AppLocalizations l10n, DateTime from, DateTime to) {
  final loc = l10n.localeName;
  final a = from.year == to.year
      ? DateFormat.MMMd(loc).format(from)
      : DateFormat.yMMMd(loc).format(from);
  return '$a – ${DateFormat.yMMMd(loc).format(to)}';
}

/// The statement laid out as A4 pages (brief §10.2): shop header,
/// summary, entries table with running balance (header repeated on every
/// page), payment note, bill photos, edit log, "Page X of Y · Made with
/// Galla". Self-contained (no Theme / MediaQuery), so the same widgets are
/// the on-screen preview and the PDF.
class StatementPages {
  StatementPages(this.data, this.l10n, this.fmt);

  final StatementData data;
  final AppLocalizations l10n;
  final MoneyFormat fmt;

  static const _rowH = 20.0;
  static const _headH = 22.0;
  static const _editH = 28.0;
  static const _titleH = 30.0;
  static const _photoH = 330.0;

  bool get _rtl => const {'ur', 'ar', 'sd', 'ps'}.contains(l10n.localeName);
  bool get _customer => data.party.kind.isCustomer;

  late final List<List<Widget>> _pages = _paginate();

  int get count => _pages.length;

  /// Page [i] (0-based), to be shown at [a4] logical size.
  Widget page(int i) => A4Page(
    rtl: _rtl,
    footer: l10n.pageOf(i + 1, _pages.length),
    style: _t(8, color: AppColors.muted),
    children: _pages[i],
  );

  List<Widget> get all => [for (var i = 0; i < count; i++) page(i)];

  // ---- layout ----

  List<List<Widget>> _paginate() {
    final blocks = <A4Block>[
      A4Block(data.party.phone == null ? 96 : 108, _header()),
      A4Block(70, _summary()),
      A4Block(_headH, _tableHead()),
      if (data.lines.isEmpty)
        A4Block(
          40,
          Center(
            child: Text(
              l10n.noEntriesInRange,
              style: _t(10, color: AppColors.muted),
            ),
          ),
        ),
      for (final l in data.lines) A4Block(_rowH, _row(l), repeatsHeader: true),
      if (_note() case final note?) A4Block(48, note),
      for (final (i, p) in data.photos.indexed)
        A4Block(i == 0 ? _titleH + _photoH : _photoH, _photo(p, title: i == 0)),
      for (final (i, e) in data.edits.indexed)
        A4Block(i == 0 ? _titleH + _editH : _editH, _edit(e, title: i == 0)),
    ];
    return paginateA4(blocks, header: A4Block(_headH, _tableHead()));
  }

  // ---- blocks ----

  Widget _header() {
    final b = data.business;
    final p = data.party;
    final shopLine = [
      if ((b.address ?? '').trim().isNotEmpty) b.address!.trim(),
      if ((b.phone ?? '').trim().isNotEmpty) b.phone!.trim(),
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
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
                  if (shopLine.isNotEmpty)
                    Text(
                      shopLine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _t(9, color: AppColors.muted),
                    ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  l10n.accountStatement.toUpperCase(),
                  style: _t(9, weight: FontWeight.w700, spacing: 0.6),
                ),
                Text(
                  statementPeriod(l10n, data.from, data.to),
                  style: _t(9, color: AppColors.muted),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(height: 2, color: AppColors.indigo),
        const SizedBox(height: 12),
        Text(
          p.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _t(14, weight: FontWeight.w700),
        ),
        if (p.phone != null)
          Text(p.phone!, style: _t(9, color: AppColors.muted)),
      ],
    );
  }

  Widget _summary() {
    final closing = data.closing;
    Widget tile(String label, String value, {Color color = AppColors.ink}) =>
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
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: _t(
                      12,
                      weight: FontWeight.w700,
                      color: color,
                      family: AppFonts.display,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          tile(l10n.openingCol, fmt.format(data.opening)),
          const SizedBox(width: 8),
          tile(
            _customer ? l10n.gaveGotCol : l10n.boughtPaidCol,
            '${fmt.number(data.up)} / ${fmt.number(data.down)}',
          ),
          const SizedBox(width: 8),
          tile(
            _customer ? l10n.dueNow : l10n.youOweNow,
            fmt.format(closing.abs()),
            color: _customer && closing > 0 ? AppColors.red : AppColors.ink,
          ),
        ],
      ),
    );
  }

  Widget _cells(List<Widget> c, {Color? background, Border? border}) =>
      Container(
        decoration: BoxDecoration(color: background, border: border),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          children: [
            SizedBox(width: 48, child: c[0]),
            Expanded(child: c[1]),
            SizedBox(width: 66, child: c[2]),
            SizedBox(width: 66, child: c[3]),
            SizedBox(width: 72, child: c[4]),
          ],
        ),
      );

  Widget _tableHead() {
    final s = _t(8, weight: FontWeight.w700, color: AppColors.muted);
    Text end(String t, [Color? c]) => Text(
      t,
      textAlign: TextAlign.end,
      style: c == null ? s : s.copyWith(color: c),
    );
    return _cells([
      Text(l10n.date, style: s),
      Text(l10n.detailsCol, style: s),
      end(_customer ? l10n.gaveCol : l10n.stmtBoughtCol, AppColors.red),
      end(_customer ? l10n.gotCol : l10n.stmtPaidCol, AppColors.green),
      end(l10n.balance),
    ], background: const Color(0xFFF1EFE9));
  }

  Widget _row(StatementLine l) {
    final e = l.entry;
    final details = l.details.isNotEmpty
        ? l.details
        : e.kind == EntryKind.opening
        ? l10n.openingBalanceRow
        : kindVerb(l10n, e.kind);
    String n(int v) => v == 0 ? '' : fmt.number(v);
    final s = _t(9);
    final num = _t(9, family: AppFonts.display);
    return _cells([
      Text(monthDay(l10n, e.date), style: _t(9, color: AppColors.muted)),
      Text(details, maxLines: 1, overflow: TextOverflow.ellipsis, style: s),
      Text(
        n(l.up),
        textAlign: TextAlign.end,
        style: num.copyWith(color: AppColors.red),
      ),
      Text(
        n(l.down),
        textAlign: TextAlign.end,
        style: num.copyWith(color: AppColors.green),
      ),
      Text(
        '${l.running < 0 ? '−' : ''}${fmt.number(l.running)}',
        textAlign: TextAlign.end,
        style: num.copyWith(fontWeight: FontWeight.w700),
      ),
    ], border: const Border(bottom: BorderSide(color: AppColors.separator)));
  }

  Widget? _note() {
    final closing = data.closing;
    if (!_customer || closing <= 0) return null;
    final amount = fmt.format(closing);
    final due = data.party.dueDate;
    final date = due == null ? null : shortDate(l10n, due);
    final via = data.payTo.isEmpty ? null : data.payTo.join(' / ');
    final text = date != null && via != null
        ? l10n.payNoteDateVia(amount, date, via)
        : date != null
        ? l10n.payNoteDate(amount, date)
        : via != null
        ? l10n.payNoteVia(amount, via)
        : l10n.payNote(amount);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(text, maxLines: 2, style: _t(9, color: AppColors.muted)),
    );
  }

  Widget _sectionTitle(String t) => SizedBox(
    height: _titleH,
    child: Align(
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
    ),
  );

  Widget _photo(StatementPhoto p, {bool title = false}) {
    final e = p.entry;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title) _sectionTitle(l10n.billPhotos),
        Text(
          '${monthDay(l10n, e.date)} · ${fmt.format(e.amount)}'
          '${(e.note ?? '').trim().isEmpty ? '' : ' · ${e.note!.trim()}'}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _t(9, weight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: RawImage(image: p.image, fit: BoxFit.contain),
            ),
          ),
        ),
      ],
    );
  }

  Widget _edit((EntryChange, Entry) x, {bool title = false}) {
    final (h, e) = x;
    final detail = historyDetail(l10n, fmt, h, const {});
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title) _sectionTitle(l10n.editLog),
        Text(
          '${shortDate(l10n, h.changedAt)} · '
          '${l10n.entryNo('E-${e.id.toString().padLeft(4, '0')}')} · '
          '${historyTitle(l10n, h.field)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _t(8.5, weight: FontWeight.w600),
        ),
        if (detail != null)
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _t(8.5, color: AppColors.muted),
          ),
      ],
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
