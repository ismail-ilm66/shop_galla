import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../data/db/app_database.dart';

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
