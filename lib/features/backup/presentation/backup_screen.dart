import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/toast.dart';
import '../../settings/application/rate_prompt.dart';
import '../application/backup_controller.dart';
import 'restore_flow.dart';

/// Backup & restore (canvas Backup, brief §7.8 #25).
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;

  static const _green = Color(0xFF1B7F52);
  static const _greenTint = Color(0xFFE4F2EA);

  Future<void> _backUp() async {
    final l10n = context.l10n;
    if (!await ensureDriveConnected(context, ref) || !mounted) return;
    setState(() => _busy = true);
    final first = ref.read(backupStatusProvider).lastAt == null;
    try {
      await ref.read(backupActionsProvider).backUpNow();
      if (mounted) showToast(context, l10n.backupDone);
      // Brief §12: the first backup is a happy moment.
      if (first && mounted) unawaited(maybeAskForReview(ref.read));
    } on Object {
      if (mounted) {
        showToast(
          context,
          l10n.backupFailed,
          duration: const Duration(seconds: 4),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = ref.watch(backupStatusProvider);
    final available = ref.watch(cloudBackupStoreProvider).available;
    final prefs = ref.read(appPrefsProvider.notifier);
    final now = DateTime.now();
    const head = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.7,
      color: AppColors.muted,
    );
    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(title, style: head),
    );

    final last = status.lastAt;
    final overdue = status.overdue(now);
    final headline = last == null
        ? l10n.notBackedUpYet
        : overdue
        ? l10n.noBackupForDays(status.daysWithout(now)!)
        : l10n.backedUpAt(
            // "Backed up today, 9:14 PM": a day word reads mid-sentence.
            l10n.localeName.startsWith('en') && now.difference(last).inDays < 7
                ? backupWhen(l10n, last).toLowerCaseFirst()
                : backupWhen(l10n, last),
          );

    final Widget card;
    if (!available) {
      card = AppCard(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            const Icon(Icons.cloud_off_rounded, color: AppColors.muted),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                l10n.backupNotSetUp,
                key: const Key('backupUnavailable'),
              ),
            ),
          ],
        ),
      );
    } else if (!status.connected) {
      card = AppCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.driveBackup,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.backupOwnDrive,
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              key: const Key('backupConnect'),
              onPressed: _busy ? null : _backUp,
              icon: const Icon(Icons.account_circle_rounded),
              label: Text(l10n.connectGoogle),
            ),
          ],
        ),
      );
    } else {
      final tone = overdue ? AppColors.amber : _green;
      card = AppCard(
        color: overdue ? AppColors.amberTint : _greenTint,
        borderColor: overdue ? AppColors.amberTint : const Color(0xFFC9E5D5),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: tone,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    overdue
                        ? Icons.cloud_off_rounded
                        : Icons.cloud_done_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        headline,
                        key: const Key('backupHeadline'),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: tone,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.googleDriveAccount(status.account!),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.ink),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              key: const Key('backupNow'),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: tone,
                minimumSize: const Size.fromHeight(50),
                side: BorderSide(color: tone.withValues(alpha: 0.3)),
              ),
              onPressed: _busy ? null : _backUp,
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync_rounded),
              label: Text(_busy ? l10n.backingUp : l10n.backUpNow),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.backupRestoreTitle),
            Text(
              l10n.backupRestoreSub,
              style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        children: [
          card,
          if (status.connected) ...[
            section(l10n.settingsCaps),
            AppCard(
              child: Column(
                children: [
                  SwitchListTile(
                    key: const Key('backupAuto'),
                    title: Text(l10n.autoBackupNightly),
                    subtitle: Text(l10n.autoBackupNightlySub),
                    value: status.auto,
                    onChanged: (on) => prefs.setFlag(PrefKeys.backupAuto, on),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    key: const Key('backupPhotos'),
                    title: Text(l10n.backupIncludePhotos),
                    subtitle: Text(l10n.backupIncludePhotosSub),
                    value: status.photos,
                    onChanged: (on) => prefs.setFlag(PrefKeys.backupPhotos, on),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    key: const Key('backupWarn'),
                    title: Text(l10n.warnNoBackup),
                    value: status.warn,
                    onChanged: (on) => prefs.setFlag(PrefKeys.backupWarn, on),
                  ),
                ],
              ),
            ),
            section(l10n.recentBackupsCaps),
            const _RecentBackups(),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                key: const Key('backupDisconnect'),
                onPressed: () => ref.read(backupActionsProvider).disconnect(),
                child: Text(l10n.disconnectGoogle),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: OutlinedButton.icon(
            key: const Key('backupRestore'),
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              minimumSize: const Size.fromHeight(54),
            ),
            onPressed: available && !_busy
                ? () => startRestore(context, ref)
                : null,
            icon: const Icon(Icons.download_rounded),
            label: Text(l10n.restoreFromBackup),
          ),
        ),
      ),
    );
  }
}

class _RecentBackups extends ConsumerWidget {
  const _RecentBackups();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final list = ref.watch(cloudBackupsProvider);
    Widget note(String text, {Color color = AppColors.muted}) => Padding(
      padding: const EdgeInsets.all(16),
      child: Text(text, style: TextStyle(color: color)),
    );
    return AppCard(
      child: switch (list) {
        AsyncData(:final value) when value.isEmpty => note(l10n.noBackupsYet),
        AsyncData(:final value) => Column(
          children: [
            for (final (i, b) in value.take(5).indexed) ...[
              if (i > 0) const Divider(height: 1),
              Padding(
                key: ValueKey('recentBackup$i'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(backupWhen(l10n, b.createdAt))),
                    Text(
                      b.entries == null
                          ? backupSize(b.size)
                          : l10n.backupEntriesSize(
                              '${b.entries}',
                              backupSize(b.size),
                            ),
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        AsyncError() => note(l10n.backupsLoadFailed, color: AppColors.red),
        _ => const Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ),
        ),
      },
    );
  }
}

extension on String {
  String toLowerCaseFirst() =>
      isEmpty ? this : this[0].toLowerCase() + substring(1);
}
