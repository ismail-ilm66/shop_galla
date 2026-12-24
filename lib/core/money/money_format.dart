import 'package:meta/meta.dart';

import 'currency.dart';
import 'money.dart';

/// The pieces of a formatted amount, so widgets can style each one.
@immutable
class MoneyParts {
  const MoneyParts(this.sign, this.symbol, this.number);

  /// '', '+' or '−' (U+2212).
  final String sign;
  final String symbol;

  /// Grouped digits: "3,450", "1,05,110" or "1,250.50".
  final String number;

  @override
  String toString() => symbol.isEmpty ? '$sign$number' : '$sign$symbol $number';
}

/// Formats integer paisa for display. Fraction shown only when non-zero.
@immutable
class MoneyFormat {
  const MoneyFormat(this.currency);

  final Currency currency;

  static const String minusSign = '−';

  MoneyParts parts(int minor, {bool signed = false}) {
    final abs = minor.abs();
    final whole = group(
      (abs ~/ Paisa.perUnit).toString(),
      lakh: currency.lakhGrouping,
    );
    final frac = abs % Paisa.perUnit;
    final number = frac == 0
        ? whole
        : '$whole.${frac.toString().padLeft(Paisa.scale, '0')}';
    final sign = minor < 0 ? minusSign : (signed && minor > 0 ? '+' : '');
    return MoneyParts(sign, currency.symbol, number);
  }

  /// "Rs 3,450", "−Rs 1,000", "+Rs 2,000".
  String format(int minor, {bool signed = false}) =>
      parts(minor, signed: signed).toString();

  /// Digits only, grouped ("3,450"), no symbol or sign.
  String number(int minor) => parts(minor.abs()).number;

  /// Short label for charts, no symbol: "950", "6.2k", "10.75k", and above
  /// a lakh "1.5L" / "2.3Cr" (rupees) or "150k" / "1.5M" (others).
  String compact(int minor) {
    final sign = minor < 0 ? minusSign : '';
    final v = minor.abs() / Paisa.perUnit;
    String d(double x) {
      final t = x >= 100 ? x.toStringAsFixed(0) : x.toStringAsFixed(2);
      return t.contains('.')
          ? t.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '')
          : t;
    }

    if (v < 1000) return '$sign${d(v.roundToDouble())}';
    if (currency.lakhGrouping) {
      if (v >= 1e7) return '$sign${d(v / 1e7)}Cr';
      if (v >= 1e5) return '$sign${d(v / 1e5)}L';
      return '$sign${d(v / 1e3)}k';
    }
    if (v >= 1e6) return '$sign${d(v / 1e6)}M';
    return '$sign${d(v / 1e3)}k';
  }

  /// Plain editable number without grouping: 120050 → "1200.5".
  static String plain(int minor) {
    final whole = minor ~/ Paisa.perUnit;
    final frac = (minor % Paisa.perUnit).abs();
    if (frac == 0) return '$whole';
    final f = frac.toString().padLeft(2, '0').replaceFirst(RegExp(r'0$'), '');
    return '$whole.$f';
  }

  /// Western ("1,234,567") or lakh ("12,34,567") digit grouping.
  static String group(String digits, {required bool lakh}) {
    if (digits.length <= 3) return digits;
    if (!lakh) {
      final out = StringBuffer();
      for (var i = 0; i < digits.length; i++) {
        if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
        out.write(digits[i]);
      }
      return out.toString();
    }
    final last3 = digits.substring(digits.length - 3);
    final rest = digits.substring(0, digits.length - 3);
    final out = StringBuffer();
    for (var i = 0; i < rest.length; i++) {
      if (i > 0 && (rest.length - i) % 2 == 0) out.write(',');
      out.write(rest[i]);
    }
    return '$out,$last3';
  }
}
