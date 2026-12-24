import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';

/// Settings → Voice (brief §7.13.7): language, mic style, offline voice,
/// price check.
class VoiceSettingsScreen extends ConsumerWidget {
  const VoiceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final prefs = ref.watch(appPrefsProvider);
    final notifier = ref.read(appPrefsProvider.notifier);
    final lang = prefs[PrefKeys.voiceLang] ?? 'auto';
    final mic = prefs[PrefKeys.voiceMic] ?? 'hold';
    const head = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.7,
      color: AppColors.muted,
    );

    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
      child: Text(title.toUpperCase(), style: head),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.voiceSettings)),
      body: ListView(
        children: [
          section(l10n.voiceLanguage),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (code, label) in [
                  ('auto', l10n.langAuto),
                  ('ur', l10n.langUrdu),
                  ('hi', l10n.langHindi),
                  ('en', l10n.langEnglish),
                ])
                  ChoiceChip(
                    key: ValueKey('voiceLang_$code'),
                    label: Text(label),
                    selected: lang == code,
                    onSelected: (_) => notifier.set(PrefKeys.voiceLang, code),
                  ),
              ],
            ),
          ),
          section(l10n.micStyle),
          RadioGroup<String>(
            groupValue: mic,
            onChanged: (v) => notifier.set(PrefKeys.voiceMic, v),
            child: Column(
              children: [
                RadioListTile<String>(
                  key: const Key('voiceMicHold'),
                  value: 'hold',
                  title: Text(l10n.holdToTalk),
                ),
                RadioListTile<String>(
                  key: const Key('voiceMicTap'),
                  value: 'tap',
                  title: Text(l10n.tapStartStop),
                ),
              ],
            ),
          ),
          section(l10n.offlineVoice),
          ListTile(
            leading: const Icon(Icons.download_for_offline_outlined),
            title: Text(l10n.offlineVoice),
            subtitle: Text(l10n.offlineVoiceSub),
          ),
          const Divider(height: 24),
          SwitchListTile(
            key: const Key('voicePriceCheck'),
            title: Text(l10n.priceCheckWarning),
            subtitle: Text(l10n.priceCheckSub),
            value: prefs[PrefKeys.voicePriceCheck] != 'false',
            onChanged: (on) => notifier.setFlag(PrefKeys.voicePriceCheck, on),
          ),
        ],
      ),
    );
  }
}
