import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../core/domain/party_kind.dart';
import 'enums.dart';
import 'tables.dart';

export 'enums.dart';

part 'app_database.g.dart';

/// The Galla database (SQLite via Drift). Every screen reads it through
/// `.watch()` streams, so any write updates every screen (brief rule 3).
@DriftDatabase(
  tables: [
    Businesses,
    Parties,
    Accounts,
    ExpenseCategories,
    Entries,
    EntryItems,
    EntryHistory,
    Products,
    ProductAliases,
    Reminders,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  static const fileName = 'galla';

  /// The on-device database, shared across isolates so background jobs
  /// (backup, reminders) never write at the same time as the app.
  factory AppDatabase.open() => AppDatabase(
    driftDatabase(
      name: fileName,
      native: const DriftNativeOptions(shareAcrossIsolates: true),
    ),
  );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Every table, children before parents (delete in this order, insert
  /// in reverse).
  List<TableInfo<Table, Object?>> get childrenFirst => [
    entryItems,
    entryHistory,
    productAliases,
    reminders,
    entries,
    products,
    parties,
    accounts,
    expenseCategories,
    businesses,
    settings,
  ];

  /// Settings → Delete all data: every row, children before parents.
  Future<void> wipeAll() => transaction(() async {
    for (final t in childrenFirst) {
      await delete(t).go();
    }
  });

  /// `PRAGMA integrity_check` result; true when the file is healthy.
  Future<bool> checkIntegrity() async {
    final rows = await customSelect('PRAGMA integrity_check').get();
    return rows.length == 1 && rows.first.data.values.first == 'ok';
  }
}
