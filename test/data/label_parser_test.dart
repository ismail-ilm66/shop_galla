import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/features/scan/data/bill_parser.dart';
import 'package:shop_galla/features/scan/data/label_parser.dart';

/// The Sunrise canola label from the ScanProduct design.
List<OcrLine> sunrise() {
  var y = 100.0;
  OcrLine line(String t, double h, {double x = 60}) {
    final l = OcrLine(t, x, y, x + t.length * h * 0.55, y + h);
    y += h + 10;
    return l;
  }

  return [
    line('SUNRISE', 40),
    line('Canola Cooking Oil', 26),
    line('3 Litre', 44),
    line('Retail Price Rs. 2,150', 21),
    line('Mfg: 11/2026 Exp: 08/2027 Batch: C3L-0912', 19),
    line('8 964000 123457', 19),
  ];
}

void main() {
  test('Sunrise canola 3 L', () {
    final l = parseLabel(sunrise());
    expect(l.name, 'Sunrise Canola Cooking Oil 3L');
    expect(l.size, '3 Litre');
    expect(l.sizeShort, '3L');
    expect(l.price, 215000);
    expect(l.expiry, DateTime(2027, 8));
  });

  test('MRP, grams, named expiry month', () {
    final l = parseLabel(const [
      OcrLine('TAPAL DANEDAR', 0, 0, 300, 50),
      OcrLine('Black Tea 950g', 0, 60, 280, 95),
      OcrLine('MRP 1,450.00', 0, 110, 150, 130),
      OcrLine('EXP. JAN 2028', 0, 140, 150, 160),
    ]);
    expect(l.name, 'Tapal Danedar Black Tea 950g');
    expect(l.price, 145000);
    expect(l.expiry, DateTime(2028));
  });

  test('size values compare across spellings', () {
    expect(sizeValue('3 Litre'), (3000.0, true));
    expect(sizeValue('3 LTR BOTTLE CANOLA'), (3000.0, true));
    expect(sizeValue('Sugar 1.5kg'), (1500.0, false));
    expect(sizeValue('Canola'), isNull);
  });

  test('nothing readable', () {
    expect(parseLabel(const []).isEmpty, isTrue);
    expect(parseLabel(const [OcrLine('12/26', 0, 0, 40, 10)]).isEmpty, isTrue);
  });
}
