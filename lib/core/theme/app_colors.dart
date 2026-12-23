import 'package:flutter/painting.dart';

/// Galla brand colours (brief §6 + design canvas).
abstract final class AppColors {
  static const indigo = Color(0xFF24306B);
  static const indigoLight = Color(0xFF2E3C82);
  static const indigoDark = Color(0xFF18204A);
  static const ink = Color(0xFF141936);
  static const background = Color(0xFFF6F4EF);
  static const saffron = Color(0xFFF2A20C);
  static const onSaffron = Color(0xFF2A1C00);
  static const saffronTint = Color(0xFFFFF6E3);

  /// Balance goes up: gave / bought / due / to pay.
  static const red = Color(0xFFC9363E);

  /// Balance goes down: got / paid.
  static const green = Color(0xFF16875A);
  static const muted = Color(0xFF5B6175);

  static const card = Color(0xFFFFFFFF);
  static const cardBorder = Color(0xFFECE8DF);
  static const fieldBorder = Color(0xFFE4E0D6);
  static const separator = Color(0xFFF0ECE4);
  static const segmentTrack = Color(0xFFECE8DF);
  static const keypadOperator = Color(0xFFEDE9F7);
  static const dashed = Color(0xFFB9B3A6);
  static const amber = Color(0xFFB4610C);
  static const amberTint = Color(0xFFFFF0D4);

  /// Light tints of the hero card numbers (on indigo).
  static const heroGet = Color(0xFF8EF0C0);
  static const heroGive = Color(0xFFFFB4A8);
  static const splashTagline = Color(0xFFC3C9E6);

  // Party kind bands.
  static const customerBand = Color(0xFFE9ECF8);
  static const customerLine = indigo;
  static const supplierBand = Color(0xFFFFF0D4);
  static const supplierLine = Color(0xFF9A5B00);

  /// Avatar (background, foreground) pairs, picked by name hash.
  static const avatarPalette = <(Color, Color)>[
    (Color(0xFFFDE7D2), Color(0xFFB4610C)),
    (Color(0xFFDDE4FB), Color(0xFF2C3E9C)),
    (Color(0xFFDDF3E8), Color(0xFF16754E)),
    (Color(0xFFF6DDE6), Color(0xFFA2325A)),
    (Color(0xFFECE5D5), Color(0xFF6E5A2A)),
  ];
}
