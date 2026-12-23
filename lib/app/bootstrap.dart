import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/l10n.dart';
import '../data/db/app_database.dart';
import '../data/repositories/settings_repository.dart';
import 'galla_app.dart';
import 'prefs.dart';
import 'providers.dart';

/// Opens the database, loads settings and starts the app.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.open();
  final (_, prefs) = await (initL10n(), SettingsRepository(db).all()).wait;
  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialPrefsProvider.overrideWithValue(prefs),
      ],
      child: const GallaApp(),
    ),
  );
}
