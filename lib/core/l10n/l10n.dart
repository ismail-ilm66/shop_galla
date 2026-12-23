import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../region/country.dart';
import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// App languages in R1 (brief §11).
enum AppLanguage {
  en('English', TextDirection.ltr),
  ur('اردو', TextDirection.rtl),
  hi('हिन्दी', TextDirection.ltr),
  bn('বাংলা', TextDirection.ltr);

  const AppLanguage(this.nativeName, this.direction);

  final String nativeName;
  final TextDirection direction;

  bool get isRtl => direction == TextDirection.rtl;

  static AppLanguage fromCode(String? code) => AppLanguage.values.firstWhere(
    (l) => l.name == code,
    orElse: () => AppLanguage.en,
  );

  /// Best guess from the phone's language.
  static AppLanguage fromDevice(Locale device) => fromCode(device.languageCode);

  /// English follows the country: en_PK / en_IN / en_BD use "udhaar / khata",
  /// every other country gets plain "credit / ledger".
  Locale localeFor(Country country) {
    if (this == AppLanguage.en && country.usesLocalWords) {
      return Locale('en', country.iso);
    }
    return Locale(name);
  }
}

/// Loads date symbols for every locale and keeps 0–9 digits in dates, like
/// amounts. Call once per isolate before formatting dates.
Future<void> initL10n() async {
  await initializeDateFormatting();
  for (final locale in AppLocalizations.supportedLocales) {
    DateFormat.useNativeDigitsByDefaultFor(locale.languageCode, false);
  }
}
