import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/features/scan/data/bill_parser.dart';

/// Ayan Marketing invoice #26139 (brief §9.1) as the recognizer returns it:
/// lines with boxes, table cells apart, the paid amount and balance written
/// by hand under the total, the buyer's stamp at the bottom.
List<OcrLine> ayan() {
  var y = 40.0;
  OcrLine at(String t, double x, double h, {double? w, double dy = 0}) =>
      OcrLine(t, x, y + dy, x + (w ?? t.length * h * 0.55), y + dy + h);
  final lines = <OcrLine>[];
  void row(List<OcrLine> cells, double gap) {
    lines.addAll(cells);
    y += gap;
  }

  row([at('AYAN MARKETING', 120, 46)], 60);
  row([at('GAWALMANDI Contact @ 0334-5004004', 90, 20)], 30);
  row([at('Sales Invoice', 230, 24)], 36);
  row([
    at('Invoice # 26139', 40, 20),
    at('Supply On 08-Mar-2023', 380, 20),
  ], 30);
  row([at('Sale To: SAMI FAIR PRICE (ABD STREET)', 40, 20)], 30);
  row([at('Remarks: Credit Till: 08-Mar-2023', 40, 20)], 40);
  row([
    at('Product Description', 40, 20),
    at('Qty', 400, 20),
    at('Net Value', 520, 20),
  ], 30);
  row([
    at('4.5 LTR BOTTLE CANOLA', 40, 20),
    at('4', 410, 20, dy: 2),
    at('11931.0', 530, 20, dy: -1),
  ], 30);
  row([
    at('3 LTR B0TTLE CANOLA', 40, 20),
    at('6', 410, 20),
    at('11931.0', 530, 20, dy: 1),
  ], 30);
  row([
    at('5 LTR POLY BAG CANOLA', 40, 20, dy: 1),
    at('4', 410, 20),
    at('12920.4', 530, 20),
  ], 36);
  row([at('Items: 3', 40, 20), at('14', 410, 20), at('36782', 530, 20)], 34);
  row([at('Net Inv. Amount', 300, 22), at('36,782', 520, 22)], 50);
  row([at('3500', 500, 34)], 50);
  row([at('33282', 490, 34)], 60);
  row([at('SAMI FAIRE PRICE SHOP', 200, 26)], 40);
  return lines;
}

void main() {
  test('Ayan Marketing #26139', () {
    final b = parseBill(ayan(), ownShop: 'Sami Fair Price Shop');
    expect(b.shop, 'Ayan Marketing');
    expect(b.phone, '0334-5004004');
    expect(b.invoiceNo, '26139');
    expect(b.date, DateTime(2023, 3, 8));
    expect(b.payBy, DateTime(2023, 3, 8));
    expect(b.buyer, 'Sami Fair Price');
    expect(b.total, 3678200);
    expect(b.paid, 350000, reason: 'handwritten 3500 + 33282 = total');
    expect(b.items.map((i) => (i.name, i.qty, i.amount)), [
      ('4.5 Ltr Bottle Canola', 4000, 1193100),
      ('3 Ltr Bottle Canola', 6000, 1193100),
      ('5 Ltr Poly Bag Canola', 4000, 1292040),
    ]);
    expect(b.items.first.rate, 298275);
    expect(b.itemsMatch, isTrue);
    expect(b.confident, isTrue);
  });

  test('the buyer is never the seller; merged rows; plain total', () {
    var y = 0.0;
    OcrLine line(String t, double h) {
      final l = OcrLine(t, 20, y, 20 + t.length * h * 0.5, y + h);
      y += h + 12;
      return l;
    }

    final b = parseBill([
      line('SAMI FAIR PRICE SHOP', 50),
      line('Bill No: A-77   12/11/2026', 18),
      line('Item  Qty  Amount', 18),
      line('Sugar 10kg 2 3,000', 18),
      line('Tea 950g 1 1250', 18),
      line('Total 4,250', 22),
    ], ownShop: 'Sami Fair Price Shop');
    expect(b.shop, isNull, reason: 'our own name heads the slip');
    expect(b.invoiceNo, 'A-77');
    expect(b.date, DateTime(2026, 11, 12));
    expect(b.total, 425000);
    expect(b.items.map((i) => (i.name, i.qty, i.amount)), [
      ('Sugar 10kg', 2000, 300000),
      ('Tea 950g', 1000, 125000),
    ]);
    expect(b.itemsMatch, isTrue);
    expect(b.paid, isNull);
  });

  test('Item / Qty / Rate / Amount; O read for 0; qty stuck to the name', () {
    var y = 0.0;
    final lines = <OcrLine>[];
    void row(List<(String, double)> cells, [double h = 20]) {
      for (final (t, x) in cells) {
        lines.add(OcrLine(t, x, y, x + t.length * h * 0.5, y + h));
      }
      y += h + 14;
    }

    row([('AYAN MARKETING', 40)], 40);
    row([('Bill No: 26139', 40), ('Date: 12/12/2026', 300)]);
    row([('Item', 40), ('Qty', 250), ('Rate', 340), ('Amount', 440)]);
    row([('Sugar 5Okg', 40), ('2', 300), ('7200', 370), ('14400', 480)]);
    row([('Cooking Oil 5L', 40), ('3', 320), ('2650', 380), ('7950', 500)]);
    // The recognizer joined the Qty cell to the name.
    row([('Rice Basmati 1Okg 1', 40), ('3100', 400), ('3100', 520)]);
    row([('TOTAL', 40), ('25450', 460)], 26);

    final b = parseBill(lines);
    expect(b.items.map((i) => (i.name, i.qty, i.amount, i.rate)), [
      ('Sugar 50kg', 2000, 1440000, 720000),
      ('Cooking Oil 5L', 3000, 795000, 265000),
      ('Rice Basmati 10kg', 1000, 310000, 310000),
    ]);
    expect(b.total, 2545000);
    expect(b.itemsMatch, isTrue);
  });

  test('nothing readable is not confident', () {
    expect(parseBill(const []).confident, isFalse);
    final b = parseBill(const [
      OcrLine('scribbles', 0, 0, 100, 30),
      OcrLine('7450', 0, 40, 60, 70),
    ]);
    expect(b.confident, isFalse);
    expect(b.itemsMatch, isFalse);
  });
}
