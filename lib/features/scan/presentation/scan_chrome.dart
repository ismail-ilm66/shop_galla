import 'package:flutter/material.dart';

import '../../../core/camera/camera_pane.dart';
import '../../../core/l10n/l10n.dart';

/// The dark camera screens' colours and parts (canvas ScanBill /
/// ScanProduct).
const scanInk = Color(0xFF0E1022);
const scanGlass = Color(0x1FFFFFFF);
const scanSaffron = Color(0xFFF2A20C);

class ScanRoundButton extends StatelessWidget {
  const ScanRoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.size = 44,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: scanGlass,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(
          dimension: size,
          child: Icon(icon, color: Colors.white),
        ),
      ),
    ),
  );
}

class ScanSegment extends StatelessWidget {
  const ScanSegment({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Flexible(
    child: Material(
      color: selected ? Colors.white : Colors.transparent,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              color: selected
                  ? const Color(0xFF141936)
                  : const Color(0xFFD3D7EA),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Saffron corner marks around the bill.
class ScanCorners extends StatelessWidget {
  const ScanCorners({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _CornerPainter());
}

class _CornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const len = 34.0;
    const r = 14.0;
    final paint = Paint()
      ..color = scanSaffron
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final w = size.width;
    final h = size.height;
    for (final (x, y, dx, dy) in [
      (0.0, 0.0, 1.0, 1.0),
      (w, 0.0, -1.0, 1.0),
      (0.0, h, 1.0, -1.0),
      (w, h, -1.0, -1.0),
    ]) {
      final path = Path()
        ..moveTo(x, y + dy * len)
        ..lineTo(x, y + dy * r)
        ..arcToPoint(
          Offset(x + dx * r, y),
          radius: const Radius.circular(r),
          clockwise: dx * dy > 0,
        )
        ..lineTo(x + dx * len, y);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_CornerPainter oldDelegate) => false;
}

class ScanTrouble extends StatelessWidget {
  const ScanTrouble({super.key, required this.trouble, required this.onRetry});

  final CameraTrouble trouble;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ColoredBox(
      color: const Color(0xFF1B1E33),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.no_photography_outlined,
                color: Color(0xFFD3D7EA),
                size: 40,
              ),
              const SizedBox(height: 12),
              Text(
                trouble == CameraTrouble.denied
                    ? l10n.cameraDenied
                    : l10n.cameraMissing,
                key: const Key('cameraTrouble'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
              if (trouble != CameraTrouble.missing) ...[
                const SizedBox(height: 12),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Color(0x66FFFFFF)),
                  ),
                  onPressed: onRetry,
                  child: Text(l10n.tryAgain),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
