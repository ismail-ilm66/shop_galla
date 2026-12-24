import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/entry_draft.dart';
import 'package:shop_galla/data/repositories/product_repository.dart';

import '../helpers/harness.dart';

void main() {
  test(
    'stock follows bills: sale, edit, delete, restore, undo, purchase',
    () async {
      final h = await Harness.create();
      final b = h.businessId;
      final repo = ProductRepository(h.db);
      final atta = await repo.add(
        b,
        const ProductDraft(name: 'Atta 10kg', unitPrice: 118000, stock: 15000),
      );
      final daal = await repo.add(
        b,
        const ProductDraft(name: 'Daal', unit: 'kg', unitPrice: 30000),
      );
      final c = await h.shop.addParty(
        businessId: b,
        kind: PartyKind.customer,
        name: 'Imran',
      );
      final s = await h.shop.addParty(
        businessId: b,
        kind: PartyKind.supplier,
        name: 'Ayan',
      );
      Future<Product> one(int id) => (h.db.select(
        h.db.products,
      )..where((p) => p.id.equals(id))).getSingle();
      ItemDraft line(int product, int qty, int price) => ItemDraft(
        name: 'x',
        productId: product,
        qty: qty,
        unitPrice: price,
        total: (price * qty / 1000).round(),
        lineSource: LineSource.list,
      );
      EntryDraft sale(List<ItemDraft> items, {DateTime? date}) => EntryDraft(
        businessId: b,
        partyId: c,
        kind: EntryKind.gave,
        amount: items.fold(0, (t, i) => t + i.total),
        date: date ?? DateTime(2026, 12, 20),
        items: items,
      );

      final e = await h.ledger.addEntry(
        sale([line(atta, 2000, 120000), line(daal, 500, 31000)]),
      );
      var a = await one(atta);
      var d = await one(daal);
      expect(a.stock, 13000);
      expect(d.stock, isNull, reason: 'stock not tracked stays untracked');
      expect(
        (a.soldCount, a.unitPrice, a.lastSoldAt),
        (1, 120000, DateTime(2026, 12, 20)),
      );
      expect((d.soldCount, d.unitPrice), (1, 31000));

      // Edit: 2 → 5 bags.
      await h.ledger.updateEntry(e, sale([line(atta, 5000, 120000)]));
      expect((await one(atta)).stock, 10000);

      final gone = await h.ledger.deleteEntry(e);
      expect((await one(atta)).stock, 15000);
      await h.ledger.restoreEntries(gone);
      expect((await one(atta)).stock, 10000);

      // Cash sale, then Undo right away.
      final cash = (await h.shop.cashAccount(b)).id;
      final cs = await h.ledger.addEntry(
        EntryDraft(
          businessId: b,
          kind: EntryKind.cashIn,
          isSale: true,
          accountId: cash,
          amount: 118000,
          date: DateTime(2026, 12, 21),
          items: [line(atta, 1000, 118000)],
        ),
      );
      expect((await one(atta)).stock, 9000);
      await h.ledger.discardNew(cs);
      expect((await one(atta)).stock, 10000);

      // Buying from the supplier adds stock and sets the buy price.
      await h.ledger.addEntry(
        EntryDraft(
          businessId: b,
          partyId: s,
          kind: EntryKind.bought,
          amount: 1100000,
          date: DateTime(2026, 12, 22),
          items: [line(atta, 10000, 110000)],
        ),
      );
      a = await one(atta);
      expect((a.stock, a.buyPrice, a.soldCount), (20000, 110000, 2));
      d = await one(daal);
      expect(d.lastSoldAt, DateTime(2026, 12, 20));
      await h.db.close();
    },
  );
}
