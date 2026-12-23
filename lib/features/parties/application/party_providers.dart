import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../data/db/app_database.dart';
import '../data/ledger_queries.dart';

/// One live (not deleted) party; null once it is deleted.
final partyProvider = StreamProvider.autoDispose.family<Party?, int>((ref, id) {
  final db = ref.watch(databaseProvider);
  return (db.select(
    db.parties,
  )..where((p) => p.id.equals(id) & p.deletedAt.isNull())).watchSingleOrNull();
});

final ledgerQueriesProvider = Provider<LedgerQueries>(
  (ref) => LedgerQueries(ref.watch(databaseProvider)),
);

typedef LedgerArgs = ({int partyId, int limit});

final ledgerProvider = StreamProvider.autoDispose
    .family<LedgerPage, LedgerArgs>(
      (ref, a) =>
          ref.watch(ledgerQueriesProvider).watchLedger(a.partyId, a.limit),
    );

/// Bought (supplier) or gave (customer) since the 1st of this month.
final monthSumProvider = StreamProvider.autoDispose
    .family<int, ({int partyId, EntryKind kind})>((ref, a) {
      final now = DateTime.now();
      return ref
          .watch(ledgerQueriesProvider)
          .watchSumSince(a.partyId, a.kind, DateTime(now.year, now.month));
    });
