import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/entry_draft.dart';
import 'package:shop_galla/data/repositories/product_repository.dart';
import 'package:shop_galla/features/products/application/product_providers.dart';

import '../helpers/harness.dart';

void main() {
  test('products: add, aliases, barcode, low stock, search', () async {
    final h = await Harness.create();
    final repo = ProductRepository(h.db);
    final b = h.businessId;
    final tea = await repo.add(
      b,
      const ProductDraft(
        name: '  Tea 950g ',
        category: 'Sugar & tea',
        unitPrice: 135000,
        buyPrice: 125000,
        stock: 1000,
        barcode: '8964000123457',
      ),
    );
    final atta = await repo.add(
      b,
      const ProductDraft(
        name: 'Atta 10kg',
        stock: 15000,
        lowStockAt: 20000,
        size: ' ',
      ),
    );
    await repo.add(b, const ProductDraft(name: 'Basmati rice 5kg'));

    final all = await repo.watchAll(b).first;
    expect(all.map((p) => p.name), [
      'Atta 10kg',
      'Basmati rice 5kg',
      'Tea 950g',
    ]);
    expect(all.first.size, isNull);
    expect(all.map((p) => p.lowStock), [true, false, true]);

    expect((await repo.byBarcode(b, '8964000123457'))?.id, tea);
    expect(await repo.byBarcode(b, '8964000123457', exceptId: tea), isNull);

    await repo.addAlias(tea, 'چائے');
    await repo.addAlias(tea, 'chai');
    await repo.addAlias(tea, 'CHAI');
    await repo.addAlias(tea, 'tea 950g');
    final aliases = await repo.watchAliases(b).first;
    expect(aliases[tea]!.map((a) => (a.aliasText, a.script)), [
      ('چائے', AliasScript.urdu),
      ('chai', AliasScript.roman),
    ]);
    expect(searchProducts(all, aliases, ' CHAI ').map((p) => p.id), [tea]);
    expect(searchProducts(all, aliases, '8964').map((p) => p.id), [tea]);
    expect(searchProducts(all, aliases, 'kg').map((p) => p.id), [
      atta,
      all[1].id,
    ]);

    await repo.delete(atta);
    expect((await repo.watchAll(b).first).map((p) => p.name), [
      'Basmati rice 5kg',
      'Tea 950g',
    ]);
    await h.db.close();
  });

  test('merge: names, bill lines, stock, latest price move over', () async {
    final h = await Harness.create();
    final repo = ProductRepository(h.db);
    final b = h.businessId;
    final cheeni = await repo.add(
      b,
      const ProductDraft(
        name: 'Cheeni',
        unit: 'kg',
        unitPrice: 15000,
        stock: 4000,
      ),
    );
    final chini = await repo.add(
      b,
      const ProductDraft(
        name: 'chini',
        unit: 'kg',
        unitPrice: 16000,
        buyPrice: 14000,
        stock: 2500,
        barcode: '123',
      ),
    );
    await repo.addAlias(chini, 'چینی');
    await repo.addAlias(chini, 'cheeni');
    final db = h.db;
    await (db.update(db.products)..where((p) => p.id.equals(cheeni))).write(
      ProductsCompanion(
        soldCount: const Value(3),
        lastSoldAt: Value(DateTime(2026, 12, 1)),
      ),
    );
    await (db.update(db.products)..where((p) => p.id.equals(chini))).write(
      ProductsCompanion(
        soldCount: const Value(2),
        lastSoldAt: Value(DateTime(2026, 12, 20)),
      ),
    );
    final c = await h.shop.addParty(
      businessId: b,
      kind: PartyKind.customer,
      name: 'Imran',
    );
    final e = await h.ledger.addEntry(
      EntryDraft(
        businessId: b,
        partyId: c,
        kind: EntryKind.gave,
        amount: 16000,
        date: DateTime(2026, 12, 20),
        items: [ItemDraft(name: 'chini', productId: chini, total: 16000)],
      ),
    );

    await repo.merge(keep: cheeni, other: chini);

    final left = await repo.watchAll(b).first;
    expect(left.map((p) => p.name), ['Cheeni']);
    final k = left.single;
    // 4 kg + (2.5 kg − the 1 kg sold on the bill).
    expect(k.stock, 5500);
    expect(k.unitPrice, 16000);
    expect(k.buyPrice, 14000);
    expect(k.barcode, '123');
    // 3 + (2 + the bill).
    expect(k.soldCount, 6);
    expect(k.lastSoldAt, DateTime(2026, 12, 20));
    final aliases = await repo.watchAliases(b).first;
    expect(aliases[cheeni]!.map((a) => a.aliasText).toSet(), {'چینی', 'chini'});
    final item = await (db.select(
      db.entryItems,
    )..where((i) => i.entryId.equals(e))).getSingle();
    expect(item.productId, cheeni);
    await h.db.close();
  });
}
