import 'dart:ui';

import 'package:flutter/services.dart';

import 'country.dart';

/// Detects the shop's country with no permission (brief §11):
/// SIM country → network country → phone locale → Pakistan.
class CountryDetector {
  const CountryDetector();

  static const _channel = MethodChannel('galla/device');

  Future<Country> detect() async {
    try {
      final m = await _channel.invokeMapMethod<String, String?>('countries');
      for (final iso in [m?['sim'], m?['network']]) {
        final c = Country.tryOf(iso);
        if (c != null) return c;
      }
    } on PlatformException {
      // fall through
    } on MissingPluginException {
      // tests / non-Android
    }
    final locale = PlatformDispatcher.instance.locale.countryCode;
    return Country.tryOf(locale) ?? Country.pakistan;
  }
}
