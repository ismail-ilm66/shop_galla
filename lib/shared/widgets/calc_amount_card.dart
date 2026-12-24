import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/money/calculator.dart';
import '../../core/money/money_format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';

/// The big amount with a blinking caret; shows the expression and its
/// result while + − × are in use.
class CalcAmountCard extends StatelessWidget {
  const CalcAmountCard({
    super.key,
    required this.calc,
    required this.color,
    required this.fmt,
    required this.footer,
    this.label,
    this.margin = const EdgeInsets.fromLTRB(16, 18, 16, 0),
  });

  /// Defaults to "Amount".
  final String? label;
  final EdgeInsetsGeometry margin;

  final CalcBuffer calc;
  final Color color;
  final MoneyFormat fmt;

  /// Line under the amount (new balance, cash in hand after).
  final String footer;

  /// Groups the whole part of each number: "12000+300" → "12,000+300".
  String _pretty(String text) => text.replaceAllMapped(
    RegExp(r'(^|[+−×])(\d+)'),
    (m) =>
        '${m[1]}${MoneyFormat.group(m[2]!, lakh: fmt.currency.lakhGrouping)}',
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = calc.evaluate() ?? 0;
    final shown = calc.isEmpty ? '0' : _spaced(_pretty(calc.text));
    final style = TextStyle(
      fontFamily: AppFonts.display,
      fontFamilyFallback: AppFonts.fallback,
      fontFeatures: AppFonts.tabular,
      fontWeight: FontWeight.w700,
      color: calc.isEmpty ? AppColors.muted : AppColors.ink,
    );
    return Container(
      margin: margin,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label ?? l10n.amount,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Directionality(
            textDirection: TextDirection.ltr,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '${fmt.currency.symbol} ',
                    style: style.copyWith(fontSize: 22, color: AppColors.muted),
                  ),
                  Text(
                    shown,
                    key: const Key('amountDisplay'),
                    style: style.copyWith(fontSize: 40),
                  ),
                  _Caret(color: color, tick: calc.text),
                ],
              ),
            ),
          ),
          if (calc.hasOperator)
            Text(
              '= ${fmt.format(value)}',
              style: style.copyWith(fontSize: 16, color: color),
            ),
          if (footer.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              footer,
              style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
            ),
          ],
        ],
      ),
    );
  }

  static String _spaced(String s) =>
      s.replaceAllMapped(RegExp('[+−×]'), (m) => ' ${m[0]} ');
}

/// Blinks for a few seconds after each key, then stays solid (also keeps
/// the screen idle for battery and for tests).
class _Caret extends StatefulWidget {
  const _Caret({required this.color, required this.tick});

  final Color color;

  /// Changes on every key press to restart the blink.
  final String tick;

  @override
  State<_Caret> createState() => _CaretState();
}

class _CaretState extends State<_Caret> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..addStatusListener((_) => setState(() {}));

  void _blink() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _c
      ..value = 0
      ..repeat(count: 5);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _blink();
  }

  @override
  void didUpdateWidget(_Caret old) {
    super.didUpdateWidget(old);
    if (old.tick != widget.tick) _blink();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Opacity(
        opacity: !_c.isAnimating || _c.value < 0.5 ? 1 : 0,
        child: Container(
          width: 2,
          height: 34,
          margin: const EdgeInsets.only(left: 3),
          color: widget.color,
        ),
      ),
    );
  }
}
