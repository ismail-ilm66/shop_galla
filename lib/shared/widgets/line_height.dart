import 'package:flutter/material.dart';

/// The height one line of [style] takes on this phone: its font size
/// setting, and the script of the app's language (Nastaliq, Devanagari and
/// Bengali lines are taller than Latin ones). For boxes that must hold text
/// but need a fixed height, such as a sideways list.
double lineHeight(BuildContext context, TextStyle style) {
  final script = switch (Localizations.maybeLocaleOf(context)?.languageCode) {
    'ur' => ' گہے',
    'hi' => ' गाँ',
    'bn' => ' গাঁ',
    _ => '',
  };
  final painter = TextPainter(
    text: TextSpan(
      text: 'Ag$script',
      // The theme's body text, as inside a Scaffold, even when [context]
      // is the screen's own (above its Scaffold).
      style:
          (Theme.of(context).textTheme.bodyMedium ??
                  DefaultTextStyle.of(context).style)
              .merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final height = painter.height;
  painter.dispose();
  return height.ceilToDouble();
}
