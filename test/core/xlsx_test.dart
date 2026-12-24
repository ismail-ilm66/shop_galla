import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/share/xlsx.dart';

void main() {
  test('xlsx: parts, header, numbers, escaped text, column letters', () {
    final bytes = buildXlsx([
      XlsxSheet(
        'Dues: Dec',
        ['Name', 'Balance'],
        [
          ['Imran & Sons <PK>', 3450.5],
          ['سنا بیکری', null, DateTime(2026, 12, 23, 18)],
          [for (var i = 0; i < 28; i++) i],
        ],
        widths: [24, 12],
      ),
    ]);
    final zip = ZipDecoder().decodeBytes(bytes);
    String part(String name) => utf8.decode(zip.findFile(name)!.readBytes()!);
    expect(
      zip.files.map((f) => f.name),
      containsAll([
        '[Content_Types].xml',
        '_rels/.rels',
        'xl/workbook.xml',
        'xl/_rels/workbook.xml.rels',
        'xl/styles.xml',
        'xl/worksheets/sheet1.xml',
      ]),
    );
    expect(part('xl/workbook.xml'), contains('name="Dues  Dec"'));
    final sheet = part('xl/worksheets/sheet1.xml');
    expect(sheet, contains('<c r="A1" t="inlineStr" s="1">'));
    expect(sheet, contains('Imran &amp; Sons &lt;PK&gt;'));
    expect(sheet, contains('<c r="B2" s="2"><v>3450.5</v></c>'));
    expect(sheet, contains('سنا بیکری'));
    expect(sheet, isNot(contains('r="B3"')));
    // 2026-12-23 is Excel day 46379, shown as yyyy-mm-dd.
    expect(sheet, contains('<c r="C3" s="3"><v>46379</v></c>'));
    expect(part('xl/styles.xml'), contains('formatCode="yyyy-mm-dd"'));
    expect(sheet, contains('r="AB4"'));
  });
}
