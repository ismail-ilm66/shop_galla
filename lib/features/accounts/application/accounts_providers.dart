import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../data/db/app_database.dart';
import '../data/account_queries.dart';

/// Open (not archived) accounts of the current business: cash first.
final accountsProvider = StreamProvider.autoDispose<List<Account>>((ref) {
  final db = ref.watch(databaseProvider);
  final businessId = ref.watch(businessIdProvider);
  return (db.select(db.accounts)
        ..where((a) => a.businessId.equals(businessId) & a.archivedAt.isNull())
        ..orderBy([
          (a) => OrderingTerm.asc(a.sortOrder),
          (a) => OrderingTerm.asc(a.type),
          (a) => OrderingTerm.asc(a.id),
        ]))
      .watch();
});

final accountQueriesProvider = Provider<AccountQueries>(
  (ref) => AccountQueries(ref.watch(databaseProvider)),
);

/// One account, live.
final accountProvider = StreamProvider.autoDispose.family<Account?, int>((
  ref,
  id,
) {
  final db = ref.watch(databaseProvider);
  return (db.select(
    db.accounts,
  )..where((a) => a.id.equals(id))).watchSingleOrNull();
});

typedef StatementArgs = ({int accountId, int limit});

final accountStatementProvider = StreamProvider.autoDispose
    .family<AccountPage, StatementArgs>(
      (ref, a) => ref
          .watch(accountQueriesProvider)
          .watchStatement(a.accountId, a.limit),
    );

final accountMonthProvider = StreamProvider.autoDispose
    .family<({int moneyIn, int moneyOut}), int>((ref, id) {
      final now = DateTime.now();
      return ref
          .watch(accountQueriesProvider)
          .watchInOut(id, DateTime(now.year, now.month));
    });

/// Today's money moves across all accounts.
final todaysMovesProvider = StreamProvider.autoDispose<List<AccountLine>>((
  ref,
) {
  final now = DateTime.now();
  return ref
      .watch(accountQueriesProvider)
      .watchMoves(
        ref.watch(businessIdProvider),
        DateTime(now.year, now.month, now.day),
      );
});
