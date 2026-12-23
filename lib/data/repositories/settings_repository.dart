
import '../db/app_database.dart';

/// Key / value settings stored in the database (travel with backups).
class SettingsRepository {
  SettingsRepository(this.db);

  final AppDatabase db;

  Future<String?> get(String key) async => (await (db.select(
    db.settings,
  )..where((s) => s.key.equals(key))).getSingleOrNull())?.value;

  Stream<String?> watch(String key) => (db.select(
    db.settings,
  )..where((s) => s.key.equals(key))).watchSingleOrNull().map((s) => s?.value);

  Future<Map<String, String>> all() async => {
    for (final s in await db.select(db.settings).get()) s.key: s.value,
  };

  Stream<Map<String, String>> watchAll() => db
      .select(db.settings)
      .watch()
      .map((rows) => {for (final s in rows) s.key: s.value});

  Future<void> set(String key, String? value) async {
    if (value == null) {
      await (db.delete(db.settings)..where((s) => s.key.equals(key))).go();
      return;
    }
    await db
        .into(db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(key: key, value: value),
        );
  }
}
