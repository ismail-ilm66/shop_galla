import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';

/// Large coloured action ("You gave" / "You got" / "Save entry"), optionally
/// with a second line.
class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.label,
    required this.color,
    this.onPressed,
    this.subtitle,
    this.icon,
    this.foreground = Colors.white,
    this.height = 56,
    this.iconAfter = false,
    this.border,
  });

  /// Optional 1 px outline (white "Give anyway" button).
  final Color? border;

  /// Puts [icon] after the label ("Next →").
  final bool iconAfter;
  final String label;
  final String? subtitle;
  final IconData? icon;
  final Color color;
  final Color foreground;
  final double height;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: Material(
        color: enabled ? color : color.withValues(alpha: 0.35),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: border == null ? BorderSide.none : BorderSide(color: border!),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Center(
                heightFactor: 1,
                child: subtitle == null
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (icon != null && !iconAfter) ...[
                            Icon(icon, color: foreground, size: 20),
                            const SizedBox(width: 8),
                          ],
                          Flexible(child: _label()),
                          if (icon != null && iconAfter) ...[
                            const SizedBox(width: 8),
                            Icon(icon, color: foreground, size: 20),
                          ],
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _label(),
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppFonts.display,
                              fontFamilyFallback: AppFonts.fallback,
                              fontFeatures: AppFonts.tabular,
                              color: foreground.withValues(alpha: 0.9),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label() => Text(
    label,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      color: foreground,
      fontSize: 16,
      fontWeight: FontWeight.w700,
    ),
  );
}

/// Rounded "pill" chip button (date, scan bill, due date…).
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.highlighted = false,
    this.selected = false,
    this.height = 36,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool highlighted;

  /// The chosen one of a row of filters: indigo fill, white text.
  final bool selected;
  final double height;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : AppColors.ink;
    return Material(
      color: selected
          ? AppColors.indigo
          : highlighted
          ? AppColors.saffronTint
          : Colors.white,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected
              ? AppColors.indigo
              : highlighted
              ? AppColors.saffron
              : AppColors.fieldBorder,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 17, color: fg),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 44 px rounded-square icon button with a white fill and hairline border.
class SquareIconButton extends StatelessWidget {
  const SquareIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.color = Colors.white,
    this.iconColor = AppColors.ink,
    this.size = 44,
    this.bordered = true,
    this.badge,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color color;
  final Color iconColor;
  final double size;
  final bool bordered;

  /// Small red count bubble (e.g. today's reminders).
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(size / 3.15),
        side: bordered
            ? const BorderSide(color: AppColors.fieldBorder)
            : BorderSide.none,
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(size / 3.15),
        ),
        onTap: onPressed,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, color: iconColor, size: 22),
        ),
      ),
    );
    final b = badge;
    return Tooltip(
      message: tooltip,
      child: b == null || b <= 0
          ? button
          : Stack(
              clipBehavior: Clip.none,
              children: [
                button,
                PositionedDirectional(
                  top: -5,
                  end: -5,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    height: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.red,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.background, width: 2),
                    ),
                    child: Text(
                      b > 99 ? '99+' : '$b',
                      style: const TextStyle(
                        fontFamily: AppFonts.display,
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
