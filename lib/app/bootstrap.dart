import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/l10n.dart';
import '../core/photos/photo_store.dart';
import '../data/db/app_database.dart';
import '../data/repositories/ledger_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../features/backup/application/backup_controller.dart';
import '../features/backup/data/backup_service.dart';
import '../features/backup/data/google_drive_store.dart';
import 'background_jobs.dart';
import 'galla_app.dart';
import 'prefs.dart';
import 'providers.dart';
import 'telemetry.dart';

/// Opens the database, loads settings and starts the app.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.open();
  final (_, prefs, _) = await (
    initL10n(),
    SettingsRepository(db).all(),
    Telemetry.init(),
  ).wait;
  // When "7 days of use" starts, for the rate prompt (brief §12).
  if (prefs[PrefKeys.firstOpenAt] == null) {
    final now = '${DateTime.now().millisecondsSinceEpoch}';
    prefs[PrefKeys.firstOpenAt] = now;
    unawaited(SettingsRepository(db).set(PrefKeys.firstOpenAt, now));
  }
  // Trash older than 30 days goes for good (brief §9); off the start path.
  unawaited(LedgerRepository(db).purgeTrash());
  runApp(AppRoot(db: db, prefs: prefs));
  unawaited(_afterStart(db));
}

/// Background work that must not slow the first frame.
Future<void> _afterStart(AppDatabase db) async {
  try {
    await BackgroundJobs.register();
  } on Object catch (e) {
    debugPrint('Galla: background jobs not registered: $e');
  }
  // Catches up when the nightly job couldn't run (phone off, no network).
  await Future<void>.delayed(const Duration(seconds: 20));
  await autoBackupIfDue(
    GoogleDriveStore(),
    BackupService(db, PhotoStore()),
    SettingsRepository(db),
  );
}

/// Holds the ProviderScope; [restart] rebuilds it from the database (after
/// a restore, brief §5: rebuild all providers).
class AppRoot extends StatefulWidget {
  const AppRoot({super.key, required this.db, required this.prefs});

  final AppDatabase db;
  final Map<String, String> prefs;

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  late Map<String, String> _prefs = widget.prefs;
  Key _key = UniqueKey();

  Future<void> _restart() async {
    final prefs = await SettingsRepository(widget.db).all();
    if (!mounted) return;
    setState(() {
      _prefs = prefs;
      _key = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) => ProviderScope(
    key: _key,
    overrides: [
      databaseProvider.overrideWithValue(widget.db),
      initialPrefsProvider.overrideWithValue(_prefs),
      appRestartProvider.overrideWithValue(_restart),
    ],
    child: const GallaApp(),
  );
}
