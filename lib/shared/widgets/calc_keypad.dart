import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';

/// Keys sent by [CalcKeypad]. Digits are '0'..'9', '00' and '.'.
abstract final class Keys {
  static const back = '⌫';
  static const plus = '+';
  static const minus = '−';
  static const times = '×';
  static const equals = '=';
  static const operators = {plus, minus, times};
}

/// In-app number pad. [calculator] = 4×4 with + − × = (Add entry);
/// otherwise 3×4 with 00 (Quick entry).
class CalcKeypad extends StatelessWidget {
  const CalcKeypad({
    super.key,
    required this.onKey,
    this.calculator = false,
    this.keyHeight = 52,
    this.gap = 8,
  });

  final ValueChanged<String> onKey;
  final bool calculator;
  final double keyHeight;
  final double gap;

  static const _calcLayout = [
    ['1', '2', '3', Keys.plus],
    ['4', '5', '6', Keys.minus],
    ['7', '8', '9', Keys.times],
    ['.', '0', Keys.back, Keys.equals],
  ];
  static const _simpleLayout = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['00', '0', Keys.back],
  ];

  @override
  Widget build(BuildContext context) {
    final rows = calculator ? _calcLayout : _simpleLayout;
    // Digits keep their position in RTL locales, like a phone dial pad.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var r = 0; r < rows.length; r++) ...[
            if (r > 0) SizedBox(height: gap),
            Row(
              children: [
                for (var c = 0; c < rows[r].length; c++) ...[
                  if (c > 0) SizedBox(width: gap),
                  Expanded(child: _key(rows[r][c])),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _key(String k) {
    final isOp = Keys.operators.contains(k) || k == Keys.equals;
    return Semantics(
      button: true,
      label: k == Keys.back ? 'Delete' : k,
      excludeSemantics: true,
      child: Material(
        color: isOp ? AppColors.keypadOperator : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            HapticFeedback.selectionClick();
            onKey(k);
          },
          onLongPress: k == Keys.back ? () => onKey('C') : null,
          child: SizedBox(
            height: keyHeight,
            child: Center(
              child: k == Keys.back
                  ? const Icon(Icons.backspace_outlined, color: AppColors.ink)
                  : Text(
                      k,
                      style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: isOp ? AppColors.indigo : AppColors.ink,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
