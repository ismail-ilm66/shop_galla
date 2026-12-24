import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart';

/// Shop expenses of one month: the total and the total per category.
class ExpenseMonth {
  const ExpenseMonth({required this.total, required this.byCategory});

  final int total;

  /// Category id → spent; `null` key for expenses without a category.
  final Map<int?, int> byCategory;
}

class ExpenseQueries {
  ExpenseQueries(this.db);

  final AppDatabase db;

  /// Expenses in the month of [month] (live).
  Stream<ExpenseMonth> watchMonth(int businessId, DateTime month) {
    final from = DateTime(month.year, month.month);
    final to = DateTime(month.year, month.month + 1);
    return db
        .customSelect(
          'SELECT category_id AS c, SUM(amount) AS t FROM entries '
          "WHERE business_id = ? AND kind = 'expense' AND deleted_at IS NULL "
          'AND date >= ? AND date < ? GROUP BY category_id',
          variables: [
            Variable.withInt(businessId),
            Variable.withDateTime(from),
            Variable.withDateTime(to),
          ],
          readsFrom: {db.entries},
        )
        .watch()
        .map((rows) {
          final by = <int?, int>{
            for (final r in rows) r.readNullable<int>('c'): r.read<int>('t'),
          };
          return ExpenseMonth(
            total: by.values.fold(0, (s, v) => s + v),
            byCategory: by,
          );
        });
  }

  /// The month's expense entries of one category (newest first).
  Stream<List<Entry>> watchCategoryEntries(
    int businessId,
    int? categoryId,
    DateTime month,
  ) {
    final from = DateTime(month.year, month.month);
    final to = DateTime(month.year, month.month + 1);
    return (db.select(db.entries)
          ..where(
            (e) =>
                e.businessId.equals(businessId) &
                e.kind.equalsValue(EntryKind.expense) &
                e.deletedAt.isNull() &
                e.date.isBiggerOrEqualValue(from) &
                e.date.isSmallerThanValue(to) &
                (categoryId == null
                    ? e.categoryId.isNull()
                    : e.categoryId.equals(categoryId)),
          )
          ..orderBy([
            (e) => OrderingTerm.desc(e.date),
            (e) => OrderingTerm.desc(e.id),
          ]))
        .watch();
  }
}
