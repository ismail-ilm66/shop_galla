import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/toast.dart';
import '../application/backup_controller.dart';
import '../domain/backup.dart';

/// "Today, 9:14 PM".
String backupWhen(AppLocalizations l10n, DateTime at) => l10n.dayAtTime(
  relativeDay(l10n, at.toLocal()),
  timeOfDay(l10n, at.toLocal()),
);

/// "2.1 MB".
String backupSize(int bytes) => bytes >= 1024 * 1024
    ? '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB'
    : '${(bytes / 1024).ceil()} KB';

/// Connects when needed; false (with a message) when it can't.
Future<bool> ensureDriveConnected(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  if (!ref.read(cloudBackupStoreProvider).available) {
    showToast(
      context,
      l10n.backupNotSetUp,
      duration: const Duration(seconds: 4),
    );
    return false;
  }
  if (ref.read(backupStatusProvider).connected) return true;
  try {
    await ref.read(backupActionsProvider).connect();
    return true;
  } on Object {
    if (context.mounted) showToast(context, l10n.connectFailed);
    return false;
  }
}

/// Restore from backup (Backup screen, Welcome): pick a backup, confirm,
/// restore with progress, then start the app afresh.
Future<void> startRestore(BuildContext context, WidgetRef ref) async {
  if (!await ensureDriveConnected(context, ref) || !context.mounted) return;
  final backup = await showModalBottomSheet<CloudBackup>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const _ChooseBackupSheet(),
  );
  if (backup == null || !context.mounted) return;
  final l10n = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    useRootNavigator: true,
    builder: (context) => AlertDialog(
      title: Text(l10n.restoreConfirmTitle),
      content: Text(
        l10n.restoreConfirmBody(backupWhen(l10n, backup.createdAt)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('restoreConfirm'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.restoreAction),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;

  final phase = ValueNotifier(RestorePhase.downloading);
  final navigator = Navigator.of(context, rootNavigator: true);
  final restart = ref.read(appRestartProvider);
  final actions = ref.read(backupActionsProvider);
  final messenger = ScaffoldMessenger.of(context);
  final texts = {
    RestorePhase.downloading: l10n.restoreDownloading,
    RestorePhase.checking: l10n.restoreChecking,
    RestorePhase.restoring: l10n.restoreRestoring,
  };
  // Held as a route: the restore may end before its first frame, and one
  // that completes onboarding sends the router Home, which can remove it.
  final progress = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const SizedBox.square(
              dimension: 28,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: phase,
                builder: (_, p, _) =>
                    Text(texts[p]!, key: const Key('restorePhase')),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  unawaited(navigator.push(progress));
  String? failure;
  try {
    await actions.restore(backup, onPhase: (p) => phase.value = p);
  } on BackupFailure catch (e) {
    failure = switch (e.kind) {
      BackupFailureKind.newerApp => l10n.restoreFailedNewer,
      _ => l10n.restoreFailedDamaged,
    };
  } on Object {
    failure = l10n.restoreFailedNetwork;
  }
  if (progress.isActive) navigator.removeRoute(progress);
  if (failure != null) {
    if (!navigator.mounted) return;
    await showDialog<void>(
      context: navigator.context,
      builder: (context) => AlertDialog(
        title: Text(l10n.restoreFailedTitle),
        content: Text('$failure\n\n${l10n.restoreFailedSafe}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.gotIt),
          ),
        ],
      ),
    );
    return;
  }
  messenger.showSnackBar(SnackBar(content: Text(l10n.restoreDone)));
  await restart();
}

class _ChooseBackupSheet extends ConsumerWidget {
  const _ChooseBackupSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final list = ref.watch(cloudBackupsProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l10n.chooseBackup,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            switch (list) {
              AsyncData(:final value) when value.isEmpty => Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  l10n.noBackupsYet,
                  style: const TextStyle(color: AppColors.muted),
                ),
              ),
              AsyncData(:final value) => Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final (i, b) in value.indexed)
                      ListTile(
                        key: ValueKey('backupPick$i'),
                        leading: const Icon(Icons.cloud_done_outlined),
                        title: Text(backupWhen(l10n, b.createdAt)),
                        subtitle: Text(_detail(l10n, b)),
                        onTap: () => Navigator.pop(context, b),
                      ),
                  ],
                ),
              ),
              AsyncError() => Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  l10n.backupsLoadFailed,
                  style: const TextStyle(color: AppColors.red),
                ),
              ),
              _ => const Padding(
                padding: EdgeInsets.all(28),
                child: Center(child: CircularProgressIndicator()),
              ),
            },
          ],
        ),
      ),
    );
  }
}

String _detail(AppLocalizations l10n, CloudBackup b) => b.entries == null
    ? backupSize(b.size)
    : l10n.backupEntriesSize('${b.entries}', backupSize(b.size));
