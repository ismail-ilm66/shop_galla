import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../../core/l10n/l10n.dart';
import '../../../core/money/money_format.dart';
import '../../../core/share/offscreen.dart';
import '../presentation/statement_pages.dart';
import 'statement_data.dart';

/// The statement as PDF bytes (pages painted, packed in an isolate).
Future<Uint8List> statementPdf(
  StatementData data,
  AppLocalizations l10n,
  MoneyFormat fmt,
  ui.FlutterView view,
) => pagesToPdf(
  StatementPages(data, l10n, fmt).all,
  view: view,
  title: '${data.party.name} · ${l10n.accountStatement}',
);

/// "Statement-Imran-Butt-20261201-20261222.pdf".
String statementFileName(StatementData d) {
  final who = d.party.name
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  String day(DateTime x) =>
      '${x.year}${x.month.toString().padLeft(2, '0')}'
      '${x.day.toString().padLeft(2, '0')}';
  return 'Statement-$who-${day(d.from)}-${day(d.to)}.pdf';
}
