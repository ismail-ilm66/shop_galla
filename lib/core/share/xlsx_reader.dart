import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

/// The first sheet of an .xlsx as rows of text (numbers as written in the
/// file, e.g. "1200.5"). Empty cells are "". Pure Dart, for an isolate.
/// Throws [FormatException] when it isn't an Excel file.
List<List<String>> readXlsxRows(List<int> bytes) {
  final Archive zip;
  try {
    zip = ZipDecoder().decodeBytes(bytes);
  } on Object {
    throw const FormatException('not an xlsx');
  }
  String? text(String name) {
    final f = zip.findFile(name);
    return f == null ? null : String.fromCharCodes(f.content);
  }

  final shared = <String>[];
  if (_utf8(zip, 'xl/sharedStrings.xml') case final s?) {
    for (final si in XmlDocument.parse(s).findAllElements('si')) {
      shared.add(si.findAllElements('t').map((t) => t.innerText).join());
    }
  }
  final sheetPath = _firstSheet(zip) ?? 'xl/worksheets/sheet1.xml';
  final sheet = _utf8(zip, sheetPath) ?? text(sheetPath);
  if (sheet == null) throw const FormatException('no sheet');

  final rows = <List<String>>[];
  for (final row in XmlDocument.parse(sheet).findAllElements('row')) {
    final cells = <int, String>{};
    var next = 0;
    for (final c in row.findElements('c')) {
      final ref = c.getAttribute('r');
      final col = ref == null ? next : _column(ref);
      next = col + 1;
      final type = c.getAttribute('t');
      final v = c.getElement('v')?.innerText;
      cells[col] = switch (type) {
        's' => shared.elementAtOrNull(int.tryParse(v ?? '') ?? -1) ?? '',
        'inlineStr' => c.findAllElements('t').map((t) => t.innerText).join(),
        _ => v ?? '',
      };
    }
    if (cells.isEmpty) {
      rows.add(const []);
      continue;
    }
    final width = cells.keys.reduce((a, b) => a > b ? a : b) + 1;
    rows.add([for (var i = 0; i < width; i++) (cells[i] ?? '').trim()]);
  }
  return rows;
}

String? _utf8(Archive zip, String name) {
  final f = zip.findFile(name);
  if (f == null) return null;
  return const Utf8Decoder().convert(f.content);
}

/// The first sheet in workbook order, through the workbook's rels.
String? _firstSheet(Archive zip) {
  final book = _utf8(zip, 'xl/workbook.xml');
  final rels = _utf8(zip, 'xl/_rels/workbook.xml.rels');
  if (book == null || rels == null) return null;
  final first = XmlDocument.parse(book).findAllElements('sheet').firstOrNull;
  final id = first?.attributes
      .where((a) => a.name.local == 'id')
      .firstOrNull
      ?.value;
  if (id == null) return null;
  for (final r in XmlDocument.parse(rels).findAllElements('Relationship')) {
    if (r.getAttribute('Id') == id) {
      final target = r.getAttribute('Target') ?? '';
      return target.startsWith('/') ? target.substring(1) : 'xl/$target';
    }
  }
  return null;
}

/// "C12" → 2.
int _column(String ref) {
  var n = 0;
  for (final ch in ref.codeUnits) {
    if (ch < 65 || ch > 90) break;
    n = n * 26 + (ch - 64);
  }
  return n - 1;
}
