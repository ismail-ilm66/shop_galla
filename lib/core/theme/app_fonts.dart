import 'dart:ui';

/// Bundled font families (pubspec.yaml). Brief rule 2: never download fonts.
abstract final class AppFonts {
  static const body = 'Inter';
  static const display = 'SpaceGrotesk';

  /// Every script in R1 has a bundled glyph source, so no empty boxes.
  /// Noto Sans Arabic (Naskh) comes before Nastaliq: it keeps line heights
  /// close to Latin text, so nothing gets cut at large font sizes.
  static const fallback = <String>[
    'NotoSansArabic',
    'NotoNastaliqUrdu',
    'NotoSansDevanagari',
    'NotoSansBengali',
  ];

  static const tabular = <FontFeature>[FontFeature.tabularFigures()];

  /// Brief §5.1: limit text scaling.
  static const maxTextScale = 1.3;
}
