import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Rounded-square initials avatar ("IB"), colour picked from the name.
class PartyAvatar extends StatelessWidget {
  const PartyAvatar({
    super.key,
    required this.name,
    this.size = 42,
    this.ring = false,
    this.borderColor,
  });

  final String name;
  final double size;

  /// Selected state (indigo ring), used by the recent-party picker.
  final bool ring;

  /// White tile with a 2 px border in this colour (ledger header band).
  final Color? borderColor;

  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    String first(String s) => String.fromCharCode(s.runes.first).toUpperCase();
    if (parts.length == 1) return first(parts.first);
    return first(parts.first) + first(parts[1]);
  }

  static (Color, Color) colorsFor(String name) {
    var h = 0;
    for (final c in name.toLowerCase().codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    return AppColors.avatarPalette[h % AppColors.avatarPalette.length];
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = colorsFor(name);
    final radius = BorderRadius.circular(size / 3);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: borderColor == null ? bg : Colors.white,
        borderRadius: radius,
        border: borderColor == null
            ? null
            : Border.all(color: borderColor!, width: 2),
        boxShadow: ring
            ? const [
                BoxShadow(color: Colors.white, spreadRadius: 3),
                BoxShadow(color: AppColors.indigo, spreadRadius: 5),
              ]
            : null,
      ),
      child: Text(
        initials(name),
        maxLines: 1,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.36,
          height: 1,
        ),
      ),
    );
  }
}
