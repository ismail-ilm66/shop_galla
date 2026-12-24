import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import '../core/photos/photo_store.dart';
import '../data/db/app_database.dart';
import '../data/repositories/settings_repository.dart';
import '../features/backup/application/backup_controller.dart';
import '../features/backup/data/backup_service.dart';
import '../features/backup/data/google_drive_store.dart';

/// Android background work: the nightly Drive backup (brief §11: 9 PM,
/// any network).
abstract final class BackgroundJobs {
  static const backup = 'galla.backup';

  static Future<void> register({DateTime? now}) async {
    if (!Platform.isAndroid) return;
    await Workmanager().initialize(backgroundDispatcher);
    final at = now ?? DateTime.now();
    var nine = DateTime(at.year, at.month, at.day, 21);
    if (!nine.isAfter(at)) nine = nine.add(const Duration(days: 1));
    // Kept once registered, so the first run's 9 PM start stays.
    await Workmanager().registerPeriodicTask(
      backup,
      backup,
      frequency: const Duration(days: 1),
      initialDelay: nine.difference(at),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  }
}

/// Background isolate entry point: the same classes the app uses, built
/// by hand.
@pragma('vm:entry-point')
void backgroundDispatcher() {
  Workmanager().executeTask((task, input) async {
    WidgetsFlutterBinding.ensureInitialized();
    final db = AppDatabase.open();
    try {
      if (task == BackgroundJobs.backup) {
        await autoBackupIfDue(
          GoogleDriveStore(),
          BackupService(db, PhotoStore()),
          SettingsRepository(db),
        );
      }
      return true;
    } on Object catch (e) {
      debugPrint('Galla: background job $task failed: $e');
      return false;
    } finally {
      await db.close();
    }
  });
}
