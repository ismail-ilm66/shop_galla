import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';

/// An amount in Space Grotesk with tabular figures and a smaller currency
/// symbol ("Rs 3,450"). Always laid out left-to-right, also in RTL locales.
class AmountText extends StatelessWidget {
  const AmountText({
    super.key,
    required this.symbol,
    required this.number,
    this.sign = '',
    this.size = 16,
    this.symbolSize,
    this.color = AppColors.ink,
    this.symbolColor,
    this.weight = FontWeight.w700,
    this.textAlign,
  });

  final String symbol;
  final String number;

  /// '', '+' or '−'.
  final String sign;
  final double size;
  final double? symbolSize;
  final Color color;
  final Color? symbolColor;
  final FontWeight weight;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: AppFonts.display,
      fontFamilyFallback: AppFonts.fallback,
      fontFeatures: AppFonts.tabular,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.15,
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text.rich(
        TextSpan(
          children: [
            if (sign.isNotEmpty) TextSpan(text: sign),
            if (symbol.isNotEmpty)
              TextSpan(
                text: '$symbol ',
                style: TextStyle(
                  fontSize: symbolSize ?? (size * 0.66),
                  fontWeight: FontWeight.w600,
                  color: symbolColor,
                ),
              ),
            TextSpan(text: number),
          ],
        ),
        style: style,
        textAlign: textAlign,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.fade,
      ),
    );
  }
}
