import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/product_repository.dart';
import 'package:shop_galla/features/products/application/label_fill.dart';
import 'package:shop_galla/features/reminders/application/reminder_items.dart';
import 'package:shop_galla/features/scan/application/save_scanned_bill.dart';
import 'package:shop_galla/features/scan/data/bill_parser.dart';
import 'package:shop_galla/features/scan/data/label_parser.dart';

import '../helpers/harness.dart';
import 'bill_parser_test.dart' show ayan;
import 'label_parser_test.dart' show sunrise;

/// Saves the Ayan Marketing bill (3 L canola among its lines).
Future<void> saveAyan(Harness h) async {
  final bill = parseBill(ayan(), ownShop: 'Sami Fair Price Shop');
  await ScannedBillSaver(
    db: h.db,
    ledger: h.ledger,
    shop: h.shop,
    products: ProductRepository(h.db),
  ).save(
    businessId: h.businessId,
    supplier: true,
    partyName: bill.shop!,
    phone: bill.phone,
    dialCode: '92',
    total: bill.total!,
    items: bill.items,
    billNo: bill.invoiceNo,
    now: DateTime(2026, 12, 20),
    paidNote: 'Paid',
  );
}

void main() {
  test('the label finds the bill product: same size, a word alike', () async {
    final h = await Harness.create();
    await saveAyan(h);
    final fill = await LabelFill.build(
      h.db,
      h.businessId,
      barcode: '8964000123457',
      label: parseLabel(sunrise()),
    );
    expect(fill.match?.name, '3 Ltr Bottle Canola', reason: 'not 4.5 or 5 L');
    expect(fill.match?.buyPrice, 198850);
    expect(fill.match?.stock, 6000);
    expect((fill.billParty, fill.billNo), ('Ayan Marketing', '26139'));

    final none = await LabelFill.build(
      h.db,
      h.businessId,
      label: const ParsedLabel(name: 'Tapal Tea 950g', size: '950g'),
    );
    expect(none.match, isNull);
    await h.db.close();
  });

  test('category from the label words', () {
    expect(
      guessCategory('sunrise canola cooking oil', [
        'Flour & rice',
        'Oil & ghee',
      ]),
      'Oil & ghee',
    );
    expect(guessCategory('black tea', ['Oil & ghee']), isNull);
  });

  test('expiring within 30 days, soonest first', () {
    Product p(int id, DateTime? e) => Product(
      id: id,
      businessId: 1,
      name: 'P$id',
      unit: 'piece',
      soldCount: 0,
      source: ProductSource.manual,
      createdAt: DateTime(2026),
      expiry: e,
    );
    final now = DateTime(2026, 12, 24);
    expect(
      expiringSoon([
        p(1, DateTime(2027, 1)),
        p(2, DateTime(2027, 3)),
        p(3, DateTime(2026, 11)),
        p(4, null),
      ], now).map((x) => x.id),
      [3, 1],
    );
  });
}
