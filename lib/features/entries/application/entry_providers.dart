import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../core/domain/party_kind.dart';
import '../../../data/db/app_database.dart';

/// One entry, live, also while it is in Trash.
final entryProvider = StreamProvider.autoDispose.family<Entry?, int>((ref, id) {
  final db = ref.watch(databaseProvider);
  return (db.select(
    db.entries,
  )..where((e) => e.id.equals(id))).watchSingleOrNull();
});

/// Every change to an entry, newest first. Never deleted (brief §9).
final entryHistoryProvider = StreamProvider.autoDispose
    .family<List<EntryChange>, int>((ref, id) {
      final db = ref.watch(databaseProvider);
      return (db.select(db.entryHistory)
            ..where((h) => h.entryId.equals(id))
            ..orderBy([
              (h) => OrderingTerm.desc(h.changedAt),
              (h) => OrderingTerm.desc(h.id),
            ]))
          .watch();
    });

final accountByIdProvider = StreamProvider.autoDispose.family<Account?, int>((
  ref,
  id,
) {
  final db = ref.watch(databaseProvider);
  return (db.select(
    db.accounts,
  )..where((a) => a.id.equals(id))).watchSingleOrNull();
});

/// Names of all parties (also deleted ones), for history lines.
final partyNamesProvider = StreamProvider.autoDispose<Map<int, String>>((ref) {
  final db = ref.watch(databaseProvider);
  return db
      .select(db.parties)
      .watch()
      .map((ps) => {for (final p in ps) p.id: p.name});
});

class TrashRow {
  const TrashRow(this.entry, this.partyName, this.partyKind, this.accountName);

  final Entry entry;
  final String? partyName;
  final PartyKind? partyKind;
  final String? accountName;
}

/// Entries in Trash for the current business, most recently deleted first.
final trashProvider = StreamProvider.autoDispose<List<TrashRow>>((ref) {
  final db = ref.watch(databaseProvider);
  final biz = ref.watch(businessIdProvider);
  return db
      .customSelect(
        'SELECT e.*, p.name AS p_name, p.kind AS p_kind, a.name AS a_name '
        'FROM entries e LEFT JOIN parties p ON p.id = e.party_id '
        'LEFT JOIN accounts a ON a.id = e.account_id '
        'WHERE e.business_id = ? AND e.deleted_at IS NOT NULL '
        // One row per transfer group.
        "AND (e.transfer_id IS NULL OR e.kind != 'transferIn') "
        'ORDER BY e.deleted_at DESC, e.id DESC LIMIT 500',
        variables: [Variable.withInt(biz)],
        readsFrom: {db.entries, db.parties, db.accounts},
      )
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            TrashRow(
              db.entries.map(r.data),
              r.readNullable<String>('p_name'),
              switch (r.readNullable<int>('p_kind')) {
                null => null,
                final k => PartyKind.values[k],
              },
              r.readNullable<String>('a_name'),
            ),
        ],
      );
});
