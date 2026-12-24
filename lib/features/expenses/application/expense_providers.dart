import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../data/db/app_database.dart';
import '../data/expense_queries.dart';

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

final expenseQueriesProvider = Provider<ExpenseQueries>(
  (ref) => ExpenseQueries(ref.watch(databaseProvider)),
);

/// Expenses of the month containing the given date.
final expenseMonthProvider = StreamProvider.autoDispose
    .family<ExpenseMonth, DateTime>(
      (ref, month) => ref
          .watch(expenseQueriesProvider)
          .watchMonth(ref.watch(businessIdProvider), month),
    );

typedef CategoryMonth = ({int? categoryId, DateTime month});

final categoryEntriesProvider = StreamProvider.autoDispose
    .family<List<Entry>, CategoryMonth>(
      (ref, a) => ref
          .watch(expenseQueriesProvider)
          .watchCategoryEntries(
            ref.watch(businessIdProvider),
            a.categoryId,
            a.month,
          ),
    );

/// Open bills, soonest first.
final billsProvider = StreamProvider.autoDispose<List<Reminder>>(
  (ref) => ref
      .watch(reminderRepositoryProvider)
      .watchBills(ref.watch(businessIdProvider)),
);
