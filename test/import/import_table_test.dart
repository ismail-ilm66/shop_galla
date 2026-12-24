import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/core/share/xlsx.dart';
import 'package:shop_galla/core/share/xlsx_reader.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/features/import_data/application/import_table.dart';
import 'package:shop_galla/features/import_data/application/importer.dart';

import '../helpers/harness.dart';

void main() {
  test('CSV: quotes, commas inside, semicolons, BOM, CRLF', () {
    expect(parseCsv('\uFEFFName,Phone\r\n"Butt, Imran",0300 1234567\r\n'), [
      ['Name', 'Phone'],
      ['Butt, Imran', '0300 1234567'],
    ]);
    expect(parseCsv('Naam;Baqaya\nSana;1.200,50'), [
      ['Naam', 'Baqaya'],
      ['Sana', '1.200,50'],
    ]);
    expect(parseCsv('a\t"say ""hi"""\n'), [
      ['a', 'say "hi"'],
    ]);
  });

  test('amounts in any form', () {
    expect(parseImportAmount('Rs 1,200.50'), 120050);
    expect(parseImportAmount('₹ 3,45,000'), 34500000);
    expect(parseImportAmount('-500'), -50000);
    expect(parseImportAmount('(500)'), -50000);
    expect(parseImportAmount('500-'), -50000);
    expect(parseImportAmount('۱۲۰۰'), 120000);
    expect(parseImportAmount('१२००'), 120000);
    expect(parseImportAmount(''), 0);
    expect(parseImportAmount('abc'), 0);
  });

  test('columns found by header in any order and language', () {
    final t = parseImportTable([
      ['Phone', 'Type', 'Customer Name', 'Balance'],
      ['03001234567', 'Supplier', 'Ayan Marketing', '12,000'],
      ['', '', 'Imran Butt', '2,250'],
      ['0300', 'customer', '', '5'],
      ['', '', '', ''],
    ]);
    expect(t.skipped, 1);
    expect(t.rows.map((r) => r.name), ['Ayan Marketing', 'Imran Butt']);
    expect(t.rows[0].kind, PartyKind.supplier);
    expect(t.rows[0].kindGiven, isTrue);
    expect(t.rows[0].balance, 1200000);
    expect(t.rows[1].kind, PartyKind.customer);
    expect(t.rows[1].kindGiven, isFalse);
    expect(t.rows[1].phone, isNull);

    final urdu = parseImportTable([
      ['نام', 'فون', 'بقایا'],
      ['عمران', '0300 1234567', '۲۵۰۰'],
    ], defaultKind: PartyKind.supplier);
    expect(urdu.rows.single.name, 'عمران');
    expect(urdu.rows.single.balance, 250000);
    expect(urdu.rows.single.kind, PartyKind.supplier);

    // No header: Name, Phone, Balance, Type.
    final bare = parseImportTable([
      ['Sana Bakery', '0321 7654321', '800'],
    ]);
    expect(bare.rows.single.phone, '0321 7654321');
    expect(bare.rows.single.balance, 80000);
  });

  test('an Excel file made by Galla (or Excel) reads back', () {
    final bytes = buildXlsx([
      const XlsxSheet(
        'Customers',
        ['Name', 'Phone', 'Balance'],
        [
          ['Imran Butt', '03001234567', 2250],
          ['Sana Bakery', null, 1200.5],
        ],
      ),
    ]);
    final rows = readXlsxRows(bytes);
    expect(rows.first, ['Name', 'Phone', 'Balance']);
    final t = parseImportTable(rows);
    expect(t.rows.map((r) => r.name), ['Imran Butt', 'Sana Bakery']);
    expect(t.rows[0].balance, 225000);
    expect(t.rows[1].balance, 120050);
    expect(
      () => readXlsxRows(utf8.encode('Name,Phone')),
      throwsFormatException,
    );
  });

  test('duplicates are skipped; the rest added with opening entries', () async {
    final h = await Harness.create();
    addTearDown(h.db.close);
    await h.shop.addParty(
      businessId: h.businessId,
      kind: PartyKind.customer,
      name: 'Imran Butt',
      phone: '+923001234567',
    );
    final rows = parseImportTable([
      ['Name', 'Phone', 'Balance'],
      ['Imran B', '0300 1234567', '100'], // same phone
      ['imran butt', '', '100'], // same name, no phone
      ['Sana Bakery', '0321 7654321', '800'],
      ['Sana Bakery 2', '0321 7654321', '1'], // repeated phone in the file
      ['Ayan', '', '-50'],
    ]).rows;
    markDuplicates(rows, await h.db.select(h.db.parties).get(), '92');
    expect(rows.map((r) => r.duplicate), [true, true, false, true, false]);
    final added = await importRows(
      h.db,
      h.shop,
      businessId: h.businessId,
      rows: rows,
      dial: '92',
    );
    expect(added, 2);
    final parties = await h.db.select(h.db.parties).get();
    final sana = parties.firstWhere((p) => p.name == 'Sana Bakery');
    expect(sana.phone, '+923217654321');
    expect(sana.balance, 80000);
    final ayan = parties.firstWhere((p) => p.name == 'Ayan');
    expect(ayan.balance, -5000);
    final entries = await h.db.select(h.db.entries).get();
    expect(entries.map((e) => e.source).toSet(), {EntrySource.import});
  });
}
