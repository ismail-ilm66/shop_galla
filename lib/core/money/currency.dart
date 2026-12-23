import 'package:meta/meta.dart';

/// A display currency. Galla stores every amount as integer minor units
/// with a fixed scale of 2 (paisa), whatever the currency.
@immutable
class Currency {
  const Currency(this.code, this.symbol, {this.lakhGrouping = false});

  final String code;
  final String symbol;

  /// Rupee/taka currencies group as 1,05,110 (brief §11).
  final bool lakhGrouping;

  static const pkr = Currency('PKR', 'Rs', lakhGrouping: true);
  static const inr = Currency('INR', '₹', lakhGrouping: true);
  static const bdt = Currency('BDT', '৳', lakhGrouping: true);
  static const npr = Currency('NPR', 'Rs', lakhGrouping: true);
  static const lkr = Currency('LKR', 'Rs', lakhGrouping: false);
  static const usd = Currency('USD', r'$');

  static const List<Currency> known = [
    pkr,
    inr,
    bdt,
    npr,
    lkr,
    Currency('AFN', '؋'),
    Currency('AED', 'AED'),
    Currency('SAR', 'SAR'),
    Currency('QAR', 'QAR'),
    Currency('OMR', 'OMR'),
    Currency('KWD', 'KWD'),
    Currency('BHD', 'BHD'),
    usd,
    Currency('GBP', '£'),
    Currency('EUR', '€'),
    Currency('CAD', r'C$'),
    Currency('AUD', r'A$'),
    Currency('MYR', 'RM'),
    Currency('ZAR', 'R'),
    Currency('KES', 'KSh'),
    Currency('NGN', '₦'),
  ];

  static final Map<String, Currency> _byCode = {
    for (final c in known) c.code: c,
  };

  static Currency of(String code) {
    final upper = code.toUpperCase();
    return _byCode[upper] ?? Currency(upper, upper);
  }

  @override
  bool operator ==(Object other) => other is Currency && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => code;
}
