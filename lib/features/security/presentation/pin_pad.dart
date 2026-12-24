import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../application/app_lock.dart';

/// Four dots and a number pad (canvas AppLock). [onDone] gets the four
/// digits; false clears them with a shake (wrong PIN).
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.onDone,
    this.dark = false,
    this.enabled = true,
    this.onBiometric,
    this.spread = false,
  });

  /// Dots at the top and keys at the bottom of the space given (the lock
  /// screen); wrap in Expanded.
  final bool spread;

  final Future<bool> Function(String pin) onDone;

  /// Light digits on the indigo lock screen.
  final bool dark;
  final bool enabled;

  /// Shows the fingerprint key.
  final VoidCallback? onBiometric;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> with SingleTickerProviderStateMixin {
  String _pin = '';
  bool _busy = false;
  late final _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
  );

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  Future<void> _key(String k) async {
    if (_busy || !widget.enabled) return;
    unawaited(HapticFeedback.selectionClick());
    if (k == '⌫') {
      if (_pin.isNotEmpty) {
        setState(() => _pin = _pin.substring(0, _pin.length - 1));
      }
      return;
    }
    if (_pin.length >= AppLock.pinLength) return;
    setState(() => _pin += k);
    if (_pin.length < AppLock.pinLength) return;
    setState(() => _busy = true);
    final ok = await widget.onDone(_pin);
    if (!mounted) return;
    if (!ok) {
      unawaited(HapticFeedback.heavyImpact());
      await _shake.forward(from: 0);
    }
    if (mounted) {
      setState(() {
        _pin = '';
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = widget.dark;
    final keyColor = dark
        ? Colors.white.withValues(alpha: 0.1)
        : AppColors.card;
    final textColor = dark ? Colors.white : AppColors.ink;
    Widget key(String k, {Widget? child, VoidCallback? onTap, Key? id}) =>
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: Material(
              color: child == null ? keyColor : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                key: id ?? ValueKey('pin$k'),
                borderRadius: BorderRadius.circular(16),
                onTap: onTap ?? () => _key(k),
                child: SizedBox(
                  height: 60,
                  child: Center(
                    child:
                        child ??
                        Text(
                          k,
                          style: TextStyle(
                            fontFamily: AppFonts.display,
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                  ),
                ),
              ),
            ),
          ),
        );

    return Column(
      mainAxisSize: widget.spread ? MainAxisSize.max : MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _shake,
          builder: (context, child) => Transform.translate(
            offset: Offset(12 * (1 - _shake.value) * _wave(_shake.value), 0),
            child: child,
          ),
          child: Row(
            key: const Key('pinDots'),
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < AppLock.pinLength; i++)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 9),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < _pin.length
                        ? AppColors.saffron
                        : Colors.transparent,
                    border: Border.all(
                      color: i < _pin.length
                          ? AppColors.saffron
                          : (dark ? Colors.white70 : AppColors.dashed),
                      width: 2,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (widget.spread) const Spacer() else const SizedBox(height: 36),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final row in const [
                ['1', '2', '3'],
                ['4', '5', '6'],
                ['7', '8', '9'],
              ])
                Row(children: [for (final k in row) key(k)]),
              Row(
                children: [
                  if (widget.onBiometric != null)
                    key(
                      'bio',
                      id: const Key('pinBiometric'),
                      onTap: widget.onBiometric,
                      child: const Icon(
                        Icons.fingerprint_rounded,
                        size: 34,
                        color: AppColors.saffron,
                      ),
                    )
                  else
                    const Expanded(child: SizedBox()),
                  key('0'),
                  key(
                    '⌫',
                    id: const Key('pinBack'),
                    child: Icon(Icons.backspace_outlined, color: textColor),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  static double _wave(double t) {
    // Three quick swings.
    const n = 3;
    final x = (t * n * 2) % 2;
    return x < 1 ? x * 2 - 1 : 3 - x * 2;
  }
}
