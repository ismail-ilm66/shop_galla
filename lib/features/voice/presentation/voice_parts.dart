import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../core/l10n/l10n.dart';

import '../../../core/theme/app_colors.dart';

/// The voice screens' dark look (canvas VoiceEntry / VoiceBill).
const voiceInk = Color(0xFF171A37);
const voiceGlass = Color(0x1FFFFFFF);
const voiceMuted = Color(0xFFB8BDD6);

class VoiceRoundButton extends StatelessWidget {
  const VoiceRoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: voiceGlass,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox.square(
          dimension: 44,
          child: Icon(icon, color: Colors.white),
        ),
      ),
    ),
  );
}

/// Saffron bars that move with the voice while listening.
class VoiceBars extends StatelessWidget {
  const VoiceBars({super.key, required this.level, this.count = 13});

  /// Loudness, 0–1.
  final double level;
  final int count;

  static const _shape = [
    .35, .6, .45, .8, .55, 1.0, .7, .9, .5, .75, .4, .6, .3, //
  ];

  @override
  Widget build(BuildContext context) => SizedBox(
    key: const Key('voiceBars'),
    height: 40,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            margin: const EdgeInsets.symmetric(horizontal: 2),
            width: 4,
            height: 8 + 32 * _shape[i % _shape.length] * (0.25 + 0.75 * level),
            decoration: BoxDecoration(
              color: AppColors.saffron,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    ),
  );
}

/// The saffron mic to speak (again).
class VoiceMicButton extends StatelessWidget {
  const VoiceMicButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.saffron,
    borderRadius: BorderRadius.circular(24),
    child: InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.mic_rounded, color: AppColors.ink),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// "Your voice is turned into text by Google…", once.
Future<void> showVoiceOnlineNotice(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  await ref
      .read(appPrefsProvider.notifier)
      .setFlag(PrefKeys.voiceOnlineNotice, true);
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (d) => AlertDialog(
      icon: const Icon(Icons.cloud_outlined),
      content: Text(
        l10n.voiceOnlineNotice,
        key: const Key('voiceOnlineNotice'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d), child: Text(l10n.gotIt)),
      ],
    ),
  );
}
