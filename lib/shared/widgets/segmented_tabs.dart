import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Two or three-way switch on a beige track (Customers · 24 | Suppliers · 6,
/// CUSTOMER | SUPPLIER, This week | Month | Custom).
class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.selectedColor = Colors.white,
    this.selectedTextColor = AppColors.ink,
    this.icons,
    this.height = 38,
    this.uppercase = false,
  });

  final List<String> labels;
  final List<IconData>? icons;
  final int selected;
  final ValueChanged<int> onChanged;
  final Color selectedColor;
  final Color selectedTextColor;
  final double height;
  final bool uppercase;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.segmentTrack,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(child: _segment(i)),
          ],
        ],
      ),
    );
  }

  Widget _segment(int i) {
    final on = i == selected;
    final color = on ? selectedTextColor : AppColors.muted;
    return Semantics(
      selected: on,
      button: true,
      child: Material(
        color: on ? selectedColor : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        elevation: on && selectedColor == Colors.white ? 0.5 : 0,
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: () => onChanged(i),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icons != null) ...[
                  Icon(icons![i], size: 16, color: color),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  // Long labels ("Mobile wallet") shrink a little before
                  // they would be cut.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      labels[i],
                      maxLines: 1,
                      style: TextStyle(
                        color: color,
                        fontSize: 14,
                        fontWeight: on ? FontWeight.w700 : FontWeight.w600,
                        letterSpacing: uppercase ? 0.8 : 0,
                      ),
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
