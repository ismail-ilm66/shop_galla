import 'package:flutter/material.dart';

import '../../core/domain/party_kind.dart';
import '../../core/theme/app_colors.dart';

extension PartyKindStyle on PartyKind {
  Color get band =>
      isCustomer ? AppColors.customerBand : AppColors.supplierBand;
  Color get line =>
      isCustomer ? AppColors.customerLine : AppColors.supplierLine;
  IconData get icon =>
      isCustomer ? Icons.person_rounded : Icons.local_shipping_rounded;
}

/// The small CUSTOMER / SUPPLIER label pill.
class KindChip extends StatelessWidget {
  const KindChip({super.key, required this.kind, required this.label});

  final PartyKind kind;

  /// Localised, already upper-case.
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: kind.line,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(kind.icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

/// Header band used on every customer / supplier screen (brief §9 colours):
/// tinted band with a 3 px bottom line.
class PartyBand extends StatelessWidget {
  const PartyBand({
    super.key,
    required this.kind,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(8, 8, 12, 12),
  });

  final PartyKind kind;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kind.band,
        border: Border(bottom: BorderSide(color: kind.line, width: 3)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
