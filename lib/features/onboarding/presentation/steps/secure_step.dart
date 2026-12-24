import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../backup/application/backup_controller.dart';
import '../../../backup/presentation/restore_flow.dart';
import '../../../security/application/app_lock.dart';
import '../../../security/presentation/pin_flows.dart';
import 'onb_scaffold.dart';

/// Step 4: optional app lock and Google Drive backup.
class SecureStep extends ConsumerWidget {
  const SecureStep({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final account = ref.watch(backupStatusProvider.select((s) => s.account));
    Widget header(
      IconData icon,
      String title,
      String sub, {
      Widget? trailing,
    }) => Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFEEF0FA),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: AppColors.indigo),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                sub,
                style: const TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
    return OnbScaffold(
      step: 3,
      title: l10n.keepLedgerSafe,
      subtitle: l10n.bothOptional,
      onSkip: onNext,
      onNext: onNext,
      children: [
        const SizedBox(height: 20),
        AppCard(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(16),
          child: header(
            Icons.lock_rounded,
            l10n.appLock,
            l10n.appLockSub,
            trailing: Switch(
              key: const Key('onbLockSwitch'),
              value: ref.watch(appLockProvider.select((s) => s.enabled)),
              onChanged: (on) => toggleAppLock(context, ref, on: on),
            ),
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header(
                Icons.cloud_upload_rounded,
                l10n.driveBackup,
                l10n.driveBackupSub,
              ),
              const SizedBox(height: 14),
              if (account case final email?)
                Row(
                  key: const Key('onbDriveConnected'),
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.green,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.connectedAs(email),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                )
              else
                OutlinedButton.icon(
                  key: const Key('onbConnectGoogle'),
                  onPressed: () => ensureDriveConnected(context, ref),
                  icon: const Icon(Icons.account_circle_rounded),
                  label: Text(l10n.connectGoogle),
                ),
              const SizedBox(height: 8),
              Text(
                l10n.backupOwnDrive,
                style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
