import 'dart:typed_data';

import 'package:archive/archive.dart';

/// One sheet: a header row (bold) and rows of String / num / DateTime /
/// null cells. A DateTime is written as a real Excel date (yyyy-mm-dd).
class XlsxSheet {
  const XlsxSheet(this.name, this.header, this.rows, {this.widths});

  final String name;
  final List<String> header;
  final List<List<Object?>> rows;

  /// Column widths in characters (optional).
  final List<double>? widths;
}

/// A minimal .xlsx (Office Open XML) that Excel, Google Sheets and
/// LibreOffice open: inline strings, numbers, a bold header, frozen first
/// row. Small and dependency-light (the `excel` package needs an older
/// `archive` than `pdf` allows).
Uint8List buildXlsx(List<XlsxSheet> sheets) {
  final a = Archive()
    ..addFile(ArchiveFile.string('[Content_Types].xml', _contentTypes(sheets)))
    ..addFile(ArchiveFile.string('_rels/.rels', _rootRels))
    ..addFile(ArchiveFile.string('xl/workbook.xml', _workbook(sheets)))
    ..addFile(
      ArchiveFile.string('xl/_rels/workbook.xml.rels', _workbookRels(sheets)),
    )
    ..addFile(ArchiveFile.string('xl/styles.xml', _styles));
  for (final (i, s) in sheets.indexed) {
    a.addFile(ArchiveFile.string('xl/worksheets/sheet${i + 1}.xml', _sheet(s)));
  }
  return ZipEncoder().encodeBytes(a);
}

const _head = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n';
const _ns = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main';
const _rns =
    'http://schemas.openxmlformats.org/officeDocument/2006/relationships';

String _contentTypes(List<XlsxSheet> sheets) =>
    '$_head<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
    '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
    '<Default Extension="xml" ContentType="application/xml"/>'
    '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
    '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
    '${[for (var i = 1; i <= sheets.length; i++) '<Override PartName="/xl/worksheets/sheet$i.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'].join()}'
    '</Types>';

const _rootRels =
    '$_head<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
    '<Relationship Id="rId1" Type="$_rns/officeDocument" Target="xl/workbook.xml"/>'
    '</Relationships>';

String _workbook(List<XlsxSheet> sheets) =>
    '$_head<workbook xmlns="$_ns" xmlns:r="$_rns"><sheets>'
    '${[for (final (i, s) in sheets.indexed) '<sheet name="${_esc(_sheetName(s.name))}" sheetId="${i + 1}" r:id="rId${i + 1}"/>'].join()}'
    '</sheets></workbook>';

String _workbookRels(List<XlsxSheet> sheets) =>
    '$_head<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
    '${[for (var i = 1; i <= sheets.length; i++) '<Relationship Id="rId$i" Type="$_rns/worksheet" Target="worksheets/sheet$i.xml"/>'].join()}'
    '<Relationship Id="rId${sheets.length + 1}" Type="$_rns/styles" Target="styles.xml"/>'
    '</Relationships>';

const _styles =
    '$_head<styleSheet xmlns="$_ns">'
    '<numFmts count="1"><numFmt numFmtId="164" formatCode="yyyy-mm-dd"/></numFmts>'
    '<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font>'
    '<font><b/><sz val="11"/><name val="Calibri"/></font></fonts>'
    '<fills count="2"><fill><patternFill patternType="none"/></fill>'
    '<fill><patternFill patternType="gray125"/></fill></fills>'
    '<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>'
    '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
    '<cellXfs count="4">'
    '<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
    '<xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/>'
    '<xf numFmtId="4" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
    '<xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
    '</cellXfs></styleSheet>';

String _sheet(XlsxSheet s) {
  final b = StringBuffer(
    '$_head<worksheet xmlns="$_ns"><sheetViews><sheetView workbookViewId="0">'
    '<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/>'
    '</sheetView></sheetViews>',
  );
  final w = s.widths;
  if (w != null && w.isNotEmpty) {
    b.write('<cols>');
    for (final (i, width) in w.indexed) {
      b.write(
        '<col min="${i + 1}" max="${i + 1}" width="$width" customWidth="1"/>',
      );
    }
    b.write('</cols>');
  }
  b.write('<sheetData>');
  void row(int r, List<Object?> cells, {bool bold = false}) {
    b.write('<row r="$r">');
    for (final (c, v) in cells.indexed) {
      final ref = '${_col(c)}$r';
      if (v == null) continue;
      if (v is num) {
        b.write('<c r="$ref" s="2"><v>$v</v></c>');
      } else if (v is DateTime) {
        b.write('<c r="$ref" s="3"><v>${excelSerial(v)}</v></c>');
      } else {
        b.write(
          '<c r="$ref" t="inlineStr"${bold ? ' s="1"' : ''}>'
          '<is><t xml:space="preserve">${_esc('$v')}</t></is></c>',
        );
      }
    }
    b.write('</row>');
  }

  row(1, s.header, bold: true);
  for (final (i, r) in s.rows.indexed) {
    row(i + 2, r);
  }
  b.write('</sheetData></worksheet>');
  return b.toString();
}

/// Days since 1899-12-30 (Excel's day 0 in the 1900 system), local time.
int excelSerial(DateTime d) => DateTime.utc(
  d.year,
  d.month,
  d.day,
).difference(DateTime.utc(1899, 12, 30)).inDays;

/// 0 → A, 25 → Z, 26 → AA.
String _col(int i) {
  var n = i + 1;
  var s = '';
  while (n > 0) {
    final m = (n - 1) % 26;
    s = String.fromCharCode(65 + m) + s;
    n = (n - 1) ~/ 26;
  }
  return s;
}

/// Excel sheet names: ≤ 31 chars, none of : \ / ? * [ ].
String _sheetName(String n) {
  final clean = n.replaceAll(RegExp(r'[:\\/?*\[\]]'), ' ').trim();
  return clean.length > 31 ? clean.substring(0, 31) : clean;
}

String _esc(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    // Control characters other than tab / newline are invalid in XML.
    .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '');
