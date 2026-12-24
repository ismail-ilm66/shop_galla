import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../application/app_lock.dart';
import 'pin_flows.dart';

/// More → App lock: on / off, fingerprint, lock after, change PIN.
class LockSettingsScreen extends ConsumerWidget {
  const LockSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lock = ref.watch(appLockProvider);
    final notifier = ref.read(appLockProvider.notifier);
    const head = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.7,
      color: AppColors.muted,
    );

    String after(Duration d) => d == Duration.zero
        ? l10n.lockRightAway
        : d.inMinutes == 0
        ? l10n.lockAfterSeconds(d.inSeconds)
        : l10n.lockAfterMinutes(d.inMinutes);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appLock)),
      body: ListView(
        children: [
          SwitchListTile(
            key: const Key('lockSwitch'),
            secondary: const Icon(Icons.lock_outline_rounded),
            title: Text(l10n.appLock),
            subtitle: Text(l10n.appLockAbout),
            value: lock.enabled,
            onChanged: (on) => toggleAppLock(context, ref, on: on),
          ),
          if (lock.enabled) ...[
            SwitchListTile(
              key: const Key('lockFingerprint'),
              secondary: const Icon(Icons.fingerprint_rounded),
              title: Text(l10n.unlockWithFingerprint),
              subtitle: lock.biometricAvailable
                  ? null
                  : Text(l10n.noFingerprintOnPhone),
              value: lock.biometric,
              onChanged: lock.biometricAvailable
                  ? (on) => notifier.setBiometric(
                      on,
                      reason: l10n.fingerprintReason,
                    )
                  : null,
            ),
            ListTile(
              key: const Key('lockChangePin'),
              leading: const Icon(Icons.password_rounded),
              title: Text(l10n.changePin),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () async {
                if (!await confirmPin(context, title: l10n.enterCurrentPin)) {
                  return;
                }
                if (context.mounted) await setUpPin(context, ref);
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
              child: Text(l10n.lockAfterTitle.toUpperCase(), style: head),
            ),
            RadioGroup<Duration>(
              groupValue: lock.lockAfter,
              onChanged: (d) {
                if (d != null) notifier.setLockAfter(d);
              },
              child: Column(
                children: [
                  for (final d in AppLock.lockAfterChoices)
                    RadioListTile<Duration>(
                      key: ValueKey('lockAfter_${d.inSeconds}'),
                      value: d,
                      title: Text(after(d)),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
