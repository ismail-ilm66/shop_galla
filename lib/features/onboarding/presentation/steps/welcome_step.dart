import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../backup/presentation/restore_flow.dart';

class WelcomeStep extends ConsumerWidget {
  const WelcomeStep({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    Widget feature(IconData icon, String title, String sub) => Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.saffron),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  sub,
                  style: const TextStyle(
                    color: AppColors.splashTagline,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.indigo,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  children: [
                    const SizedBox(height: 48),
                    Center(
                      child: Image.asset(
                        'assets/brand/splash_logo_1024.png',
                        width: 110,
                        height: 110,
                        cacheWidth: 330,
                      ),
                    ),
                    Text(
                      l10n.appName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: AppFonts.display,
                        fontFamilyFallback: AppFonts.fallback,
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.welcomeHeadline,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFDDE1F2),
                        fontSize: 17,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 40),
                    feature(
                      Icons.touch_app_rounded,
                      l10n.welcomeFeature1,
                      l10n.welcomeFeature1Sub,
                    ),
                    feature(
                      Icons.chat_rounded,
                      l10n.welcomeFeature2,
                      l10n.welcomeFeature2Sub,
                    ),
                    feature(
                      Icons.wifi_off_rounded,
                      l10n.welcomeFeature3,
                      l10n.welcomeFeature3Sub,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: BigButton(
                            label: l10n.getStarted,
                            icon: Icons.arrow_forward_rounded,
                            iconAfter: true,
                            color: AppColors.saffron,
                            foreground: AppColors.onSaffron,
                            height: 58,
                            onPressed: onStart,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.splashTagline,
                        minimumSize: const Size.fromHeight(44),
                      ),
                      key: const Key('welcomeRestore'),
                      onPressed: () => startRestore(context, ref),
                      child: Text(l10n.haveBackupRestore),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
