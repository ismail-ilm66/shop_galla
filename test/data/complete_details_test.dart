import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/entry_draft.dart';
import 'package:shop_galla/data/repositories/product_repository.dart';

import '../helpers/harness.dart';

void main() {
  test('details on a pending bill never change its total', () async {
    final h = await Harness.create();
    final b = h.businessId;
    final repo = ProductRepository(h.db);
    final ghee = await repo.add(
      b,
      const ProductDraft(name: 'Ghee 1kg pouch', unitPrice: 560, stock: 2000),
    );
    final usman = await h.shop.addParty(
      businessId: b,
      kind: PartyKind.supplier,
      name: 'Usman Traders',
    );
    final id = await h.ledger.addEntry(
      EntryDraft(
        businessId: b,
        partyId: usman,
        kind: EntryKind.bought,
        amount: 745000,
        date: DateTime(2026, 12, 22),
        photoPath: 'photos/a.jpg',
        thumbPath: 'photos/thumbs/a.jpg',
        detailsStatus: DetailsStatus.pending,
        source: EntrySource.scan,
      ),
    );
    Future<Entry> entry() =>
        (h.db.select(h.db.entries)..where((e) => e.id.equals(id))).getSingle();
    Future<Product> product() => (h.db.select(
      h.db.products,
    )..where((p) => p.id.equals(ghee))).getSingle();
    Future<int> balance() async => (await (h.db.select(
      h.db.parties,
    )..where((p) => p.id.equals(usman))).getSingle()).balance;
    ItemDraft line(int qty, int price) => ItemDraft(
      name: 'Ghee 1kg pouch',
      productId: ghee,
      qty: qty,
      unitPrice: price,
      unitCost: price,
      total: price * qty ~/ 1000,
      lineSource: LineSource.list,
    );

    // "Later" with 2 so far: still pending, stock in, price not learned.
    await h.ledger.completeDetails(id, [line(2000, 52000)], done: false);
    var e = await entry();
    expect((e.amount, e.detailsStatus), (745000, DetailsStatus.pending));
    expect((await product()).stock, 4000);
    expect((await product()).buyPrice, isNull);

    // Done with 6: total and balance stay, stock follows, buy price learned.
    await h.ledger.completeDetails(id, [line(6000, 52000)]);
    e = await entry();
    expect((e.amount, e.detailsStatus), (745000, DetailsStatus.complete));
    expect(await balance(), 745000);
    final p = await product();
    expect((p.stock, p.buyPrice), (8000, 52000));
    final items = await h.db.select(h.db.entryItems).get();
    expect(items.map((i) => (i.qty, i.total)), [(6000, 312000)]);

    // Deleting the bill takes its stock back out.
    await h.ledger.deleteEntry(id);
    expect((await product()).stock, 2000);
    expect(await balance(), 0);
    await h.db.close();
  });
}
