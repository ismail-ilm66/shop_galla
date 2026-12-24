import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../data/db/app_database.dart';

/// Bills saved with total + photo, waiting for their items (brief §7.3
/// #14), newest first.
final pendingBillsProvider = StreamProvider<List<Entry>>((ref) {
  final db = ref.watch(databaseProvider);
  final biz = ref.watch(businessIdProvider);
  return (db.select(db.entries)
        ..where(
          (e) =>
              e.businessId.equals(biz) &
              e.detailsStatus.equalsValue(DetailsStatus.pending) &
              e.deletedAt.isNull(),
        )
        ..orderBy([(e) => OrderingTerm.desc(e.date)]))
      .watch();
});

/// One entry, live.
final entryProvider = StreamProvider.autoDispose.family<Entry?, int>((ref, id) {
  final db = ref.watch(databaseProvider);
  return (db.select(
    db.entries,
  )..where((e) => e.id.equals(id))).watchSingleOrNull();
});

/// What the three kinds of handwritten bill save as.
enum HandKind { cashSale, customer, supplier }
