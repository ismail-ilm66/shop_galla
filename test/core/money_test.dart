import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/money/calculator.dart';
import 'package:shop_galla/core/money/currency.dart';
import 'package:shop_galla/core/money/money_format.dart';
import 'package:shop_galla/core/region/country.dart';
import 'package:shop_galla/core/region/phone.dart';

CalcBuffer type(String keys) {
  var b = const CalcBuffer();
  for (final k in keys.split(' ')) {
    b = b.press(k);
  }
  return b;
}

void main() {
  group('MoneyFormat', () {
    const pk = MoneyFormat(Currency.pkr);
    const us = MoneyFormat(Currency.usd);
    test('lakh grouping for rupee currencies', () {
      expect(pk.format(10511000), 'Rs 1,05,110');
      expect(pk.format(345000), 'Rs 3,450');
      expect(pk.format(123456700), 'Rs 12,34,567');
      expect(pk.format(99900), 'Rs 999');
      expect(pk.format(0), 'Rs 0');
    });
    test('western grouping elsewhere', () {
      expect(us.format(123456700), r'$ 1,234,567');
    });
    test('fraction only when non-zero; signs', () {
      expect(pk.format(125050), 'Rs 1,250.50');
      expect(pk.format(-100000), '−Rs 1,000');
      expect(pk.format(200000, signed: true), '+Rs 2,000');
    });
    test('compact', () {
      expect(pk.compact(95000), '950');
      expect(pk.compact(620000), '6.2k');
      expect(pk.compact(1075000), '10.75k');
      expect(pk.compact(15000000), '1.5L');
      expect(pk.compact(2300000000), '2.3Cr');
      expect(pk.compact(-380000), '−3.8k');
      expect(us.compact(15000000), '150k');
      expect(us.compact(150000000), '1.5M');
      expect(us.compact(0), '0');
    });
    test('plain', () {
      expect(MoneyFormat.plain(120050), '1200.5');
      expect(MoneyFormat.plain(120000), '1200');
    });
  });

  group('CalcBuffer', () {
    test('digits and evaluate', () {
      expect(type('1 2 0 0').evaluate(), 120000);
      expect(type('1 2 0 0 . 5').evaluate(), 120050);
    });
    test('operators with precedence', () {
      expect(type('1 0 0 0 + 2 0 0').evaluate(), 120000);
      expect(type('1 0 0 0 − 2 0 0').evaluate(), 80000);
      expect(type('1 0 0 + 2 5 0 × 2').evaluate(), 60000);
      expect(type('2 5 0 × 1 . 5').evaluate(), 37500);
    });
    test('equals collapses', () {
      expect(type('1 0 0 + 5 0 =').text, '150');
    });
    test('guards', () {
      expect(type('+').text, '');
      expect(type('5 + −').text, '5−');
      expect(type('0 0 0').text, '0');
      expect(type('0 5').text, '5');
      expect(type('1 . 2 3 4').text, '1.23');
      expect(type('. 5').text, '0.5');
      expect(type('9 ⌫').text, '');
      expect(type('1 2 C').text, '');
    });
  });

  group('Phone', () {
    test('E.164', () {
      expect(Phone.toE164('0301 4455 812', '92'), '+923014455812');
      expect(Phone.toE164('+92 301 4455812', '92'), '+923014455812');
      expect(Phone.toE164('00923014455812', '92'), '+923014455812');
      expect(Phone.toE164('923014455812', '92'), '+923014455812');
      expect(Phone.toE164('۰۳۰۱۴۴۵۵۸۱۲', '92'), '+923014455812');
      expect(Phone.toE164('123', '92'), isNull);
    });
    test('display and WhatsApp digits', () {
      expect(Phone.display('+923014455812', '92'), '0301 4455812');
      expect(Phone.waDigits('+923014455812'), '923014455812');
    });
  });

  test('Country', () {
    expect(Country.of('pk').currency, Currency.pkr);
    expect(Country.of('PK').englishLocaleTag, 'en_PK');
    expect(Country.of('GB').englishLocaleTag, 'en');
    expect(Country.tryOf('ZZ'), isNull);
  });
}
