import 'package:meta/meta.dart';

import '../money/currency.dart';

/// What the shop's country decides (brief §11): currency, the English
/// variant, phone prefix, and date / number formats.
@immutable
class Country {
  const Country(this.iso, this.name, this.currencyCode, this.dialCode);

  /// ISO 3166-1 alpha-2, upper case ("PK").
  final String iso;
  final String name;
  final String currencyCode;

  /// Without '+': "92".
  final String dialCode;

  Currency get currency => Currency.of(currencyCode);

  /// Pakistan, India, Bangladesh use "udhaar / khata" words in English.
  bool get usesLocalWords => const {'PK', 'IN', 'BD'}.contains(iso);

  /// Locale for English strings: en_PK / en_IN / en_BD or plain en.
  String get englishLocaleTag => usesLocalWords ? 'en_$iso' : 'en';

  /// Locale for intl date formats (dd MMM vs MMM dd).
  String get dateLocale => switch (iso) {
    'US' => 'en_US',
    'PK' || 'IN' || 'BD' || 'NP' || 'LK' => 'en_IN',
    _ => 'en_GB',
  };

  static const pakistan = Country('PK', 'Pakistan', 'PKR', '92');

  static const List<Country> all = [
    pakistan,
    Country('IN', 'India', 'INR', '91'),
    Country('BD', 'Bangladesh', 'BDT', '880'),
    Country('NP', 'Nepal', 'NPR', '977'),
    Country('LK', 'Sri Lanka', 'LKR', '94'),
    Country('AF', 'Afghanistan', 'AFN', '93'),
    Country('AE', 'United Arab Emirates', 'AED', '971'),
    Country('SA', 'Saudi Arabia', 'SAR', '966'),
    Country('QA', 'Qatar', 'QAR', '974'),
    Country('OM', 'Oman', 'OMR', '968'),
    Country('KW', 'Kuwait', 'KWD', '965'),
    Country('BH', 'Bahrain', 'BHD', '973'),
    Country('GB', 'United Kingdom', 'GBP', '44'),
    Country('US', 'United States', 'USD', '1'),
    Country('CA', 'Canada', 'CAD', '1'),
    Country('AU', 'Australia', 'AUD', '61'),
    Country('MY', 'Malaysia', 'MYR', '60'),
    Country('ZA', 'South Africa', 'ZAR', '27'),
    Country('KE', 'Kenya', 'KES', '254'),
    Country('NG', 'Nigeria', 'NGN', '234'),
    Country('DE', 'Germany', 'EUR', '49'),
    Country('FR', 'France', 'EUR', '33'),
    Country('IT', 'Italy', 'EUR', '39'),
    Country('ES', 'Spain', 'EUR', '34'),
    Country('NL', 'Netherlands', 'EUR', '31'),
  ];

  static final Map<String, Country> _byIso = {for (final c in all) c.iso: c};

  static Country? tryOf(String? iso) =>
      iso == null ? null : _byIso[iso.trim().toUpperCase()];

  static Country of(String iso) => tryOf(iso) ?? pakistan;

  @override
  bool operator ==(Object other) => other is Country && other.iso == iso;

  @override
  int get hashCode => iso.hashCode;
}
