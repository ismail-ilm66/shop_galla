import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/product_repository.dart';
import 'package:shop_galla/features/scan/application/save_scanned_bill.dart';
import 'package:shop_galla/features/scan/data/bill_parser.dart';

import '../helpers/harness.dart';
import 'bill_parser_test.dart' show ayan;

void main() {
  test('Ayan #26139: supplier, products, bill, paid now', () async {
    final h = await Harness.create();
    final saver = ScannedBillSaver(
      db: h.db,
      ledger: h.ledger,
      shop: h.shop,
      products: ProductRepository(h.db),
    );
    final bill = parseBill(ayan(), ownShop: 'Sami Fair Price Shop');
    final now = DateTime(2026, 12, 24, 10, 30);
    Future<int> save() async => saver.save(
      businessId: h.businessId,
      supplier: true,
      partyId: matchParty(
        [
          for (final p in await h.db.select(h.db.parties).get())
            if (p.kind == PartyKind.supplier) p,
        ],
        bill.shop,
        '+923345004004',
      )?.id,
      partyName: bill.shop!,
      phone: bill.phone,
      dialCode: '92',
      total: bill.total!,
      paid: bill.paid!,
      items: bill.items,
      billNo: bill.invoiceNo,
      billDate: bill.date,
      payBy: bill.payBy,
      now: now,
      paidNote: 'Paid for the bill',
    );

    final id = await save();
    final party = (await h.db.select(h.db.parties).get()).single;
    expect(
      (party.name, party.phone, party.kind, party.balance),
      ('Ayan Marketing', '+923345004004', PartyKind.supplier, 3328200),
    );
    final entries = await h.db.select(h.db.entries).get();
    final e = entries.firstWhere((x) => x.id == id);
    expect(
      (e.kind, e.amount, e.billNo, e.detailsStatus, e.date),
      (EntryKind.bought, 3678200, '26139', DetailsStatus.complete, now),
      reason: 'a 2023 bill is dated today',
    );
    expect(
      entries.where((x) => x.kind == EntryKind.paid).single.amount,
      350000,
    );
    final products = await h.db.select(h.db.products).get();
    expect(products.map((p) => (p.name, p.buyPrice, p.source, p.stock)), [
      ('4.5 Ltr Bottle Canola', 298275, ProductSource.scan, 4000),
      ('3 Ltr Bottle Canola', 198850, ProductSource.scan, 6000),
      ('5 Ltr Poly Bag Canola', 323010, ProductSource.scan, 4000),
    ]);

    // The same supplier and products the next time: nothing doubled.
    await save();
    expect(await h.db.select(h.db.parties).get(), hasLength(1));
    expect(await h.db.select(h.db.products).get(), hasLength(3));
    expect((await h.db.select(h.db.entryItems).get()).length, 6);
    await h.db.close();
  });
}
