import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../data/db/app_database.dart';

/// The business's expense categories, in creation order.
final expenseCategoriesProvider =
    StreamProvider.autoDispose<List<ExpenseCategory>>((ref) {
      final db = ref.watch(databaseProvider);
      final id = ref.watch(businessIdProvider);
      return (db.select(db.expenseCategories)
            ..where((c) => c.businessId.equals(id))
            ..orderBy([(c) => OrderingTerm.asc(c.id)]))
          .watch();
    });
