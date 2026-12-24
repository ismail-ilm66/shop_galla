import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/product_repository.dart';
import 'package:shop_galla/features/voice/application/voice_bill.dart';
import 'package:shop_galla/features/voice/domain/voice_bill_parser.dart';

import '../helpers/harness.dart';

void main() {
  test('a spoken bill learns its products; the next bill knows them', () async {
    final h = await Harness.create();
    final products = ProductRepository(h.db);
    Future<List<BillVoiceLine>> hear(String text) async => voiceBillLines(
      text,
      products: await products.watchAll(h.businessId).first,
      aliases: await products.watchAliases(h.businessId).first,
    );

    // A shop with no products yet: every name is new.
    final first = await hear('Daal aadha kilo 150, cheeni ek kilo 160');
    expect(
      [for (final l in first) (l.name, l.qty, l.unit, l.price, l.isNew)],
      [('Daal', 500, 'kg', 15000, true), ('Cheeni', 1000, 'kg', 16000, true)],
    );
    expect(first.any((l) => l.amber), isFalse);
    final cash = await h.shop.cashAccount(h.businessId);
    final id = await saveVoiceBill(
      db: h.db,
      ledger: h.ledger,
      products: products,
      businessId: h.businessId,
      lines: first,
      heard: 'Daal aadha kilo 150, cheeni ek kilo 160',
      cashAccountId: cash.id,
    );
    final e = await (h.db.select(
      h.db.entries,
    )..where((x) => x.id.equals(id))).getSingle();
    expect(
      (e.kind, e.isSale, e.amount, e.source, e.voiceText),
      (
        EntryKind.cashIn,
        true,
        31000,
        EntrySource.voice,
        'Daal aadha kilo 150, cheeni ek kilo 160',
      ),
    );
    final made = await products.watchAll(h.businessId).first;
    expect(
      [
        for (final p in made..sort((a, b) => a.name.compareTo(b.name)))
          (p.name, p.unit, p.unitPrice, p.source, p.soldCount),
      ],
      [
        ('Cheeni', 'kg', 16000, ProductSource.voice, 1),
        ('Daal', 'kg', 30000, ProductSource.voice, 1),
      ],
    );
    final items = await h.db.select(h.db.entryItems).get();
    expect(items.every((i) => i.lineSource == LineSource.voice), isTrue);

    // Next time: the same products, another spelling, and a missing price
    // is filled from the last one.
    final next = await hear('chini do kilo, daal paav 75');
    expect(next[0].product?.name, 'Cheeni');
    expect((next[0].issue, next[0].lastPrice), (LineIssue.noPrice, 32000));
    expect(
      (next[1].product?.name, next[1].qty, next[1].unit),
      ('Daal', 250, 'kg'),
    );
    expect(next[1].amber, isFalse);

    // Saved as udhaar once the amber line has its price.
    final party = await h.shop.addParty(
      businessId: h.businessId,
      kind: PartyKind.customer,
      name: 'Imran Butt',
    );
    next[0]
      ..price = next[0].lastPrice
      ..issue = LineIssue.none;
    final p = await (h.db.select(
      h.db.parties,
    )..where((x) => x.id.equals(party))).getSingle();
    await saveVoiceBill(
      db: h.db,
      ledger: h.ledger,
      products: products,
      businessId: h.businessId,
      lines: next,
      heard: 'chini do kilo, daal paav 75',
      party: p,
    );
    final after = await (h.db.select(
      h.db.parties,
    )..where((x) => x.id.equals(party))).getSingle();
    expect(after.balance, 39500);

    // A word picked for a product in Fix this line is remembered; a sound-
    // alike spelling ("chini") already matches, so it is not.
    final surf = await hear('surf ek 120');
    surf.single
      ..product = made.firstWhere((p) => p.name == 'Daal')
      ..name = 'Daal'
      ..unit = 'kg';
    await saveVoiceBill(
      db: h.db,
      ledger: h.ledger,
      products: products,
      businessId: h.businessId,
      lines: surf,
      heard: 'surf ek 120',
      cashAccountId: cash.id,
    );
    final aliases = await products.watchAliases(h.businessId).first;
    expect(aliases.values.expand((a) => a).map((a) => a.aliasText), ['surf']);
    await h.db.close();
  });
}
