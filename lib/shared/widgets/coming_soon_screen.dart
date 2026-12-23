import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';

/// Placeholder for routes whose screen lands in a later milestone.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Text(
          context.l10n.comingSoon,
          style: const TextStyle(color: AppColors.muted, fontSize: 16),
        ),
      ),
    );
  }
}
