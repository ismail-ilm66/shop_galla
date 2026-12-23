import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/buttons.dart';

/// Shared layout for onboarding steps 2–5: progress dots + Skip, title,
/// scrolling body and a bottom Next button.
class OnbScaffold extends StatelessWidget {
  const OnbScaffold({
    super.key,
    required this.step,
    required this.title,
    required this.children,
    this.subtitle,
    this.onSkip,
    this.onNext,
    this.bottom,
  });

  /// 1-based position among the 4 dot steps.
  final int step;
  final String title;
  final String? subtitle;
  final List<Widget> children;
  final VoidCallback? onSkip;
  final VoidCallback? onNext;

  /// Replaces the Next button.
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
              child: Row(
                children: [
                  for (var i = 1; i <= 4; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsetsDirectional.only(end: 5),
                      height: 6,
                      width: i == step ? 28 : 6,
                      decoration: BoxDecoration(
                        color: i <= step
                            ? AppColors.indigo
                            : const Color(0xFFD6D1C6),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  const Spacer(),
                  if (onSkip != null)
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.muted,
                        minimumSize: const Size(48, 44),
                      ),
                      onPressed: onSkip,
                      child: Text(l10n.skip),
                    )
                  else
                    const SizedBox(height: 44),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: Text(
                      title,
                      style: Theme.of(
                        context,
                      ).textTheme.headlineSmall?.copyWith(fontSize: 26),
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                      child: Text(
                        subtitle!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ...children,
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child:
                  bottom ??
                  Row(
                    children: [
                      Expanded(
                        child: BigButton(
                          label: l10n.next,
                          icon: Icons.arrow_forward_rounded,
                          iconAfter: true,
                          color: AppColors.indigo,
                          onPressed: onNext,
                        ),
                      ),
                    ],
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
