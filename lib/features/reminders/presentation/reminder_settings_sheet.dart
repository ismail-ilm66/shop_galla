import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/buttons.dart';

/// Daily phone alert: on / off and its time (9:00 AM by default).
Future<void> showReminderSettings(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (context) => const _ReminderSettingsSheet(),
    );

class _ReminderSettingsSheet extends ConsumerWidget {
  const _ReminderSettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final prefs = ref.watch(appPrefsProvider);
    final notifier = ref.read(appPrefsProvider.notifier);
    final (h, m) = prefs.alertTime;

    Future<void> pickTime() async {
      final t = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: h, minute: m),
      );
      if (t == null) return;
      await notifier.set(
        PrefKeys.alertTime,
        '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}',
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.reminderSettings,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              key: const Key('dailyAlertSwitch'),
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.dailyAlert,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(l10n.dailyAlertSub),
              value: prefs.alertOn,
              onChanged: (v) => notifier.setFlag(PrefKeys.alertOn, v),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              enabled: prefs.alertOn,
              title: Text(
                l10n.alertTime,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: PillButton(
                key: const Key('alertTimeButton'),
                icon: Icons.schedule_rounded,
                label: timeOfDay(l10n, DateTime(2000, 1, 1, h, m)),
                onPressed: prefs.alertOn ? pickTime : null,
              ),
            ),
            const SizedBox(height: 4),
            const Divider(color: AppColors.separator),
          ],
        ),
      ),
    );
  }
}
