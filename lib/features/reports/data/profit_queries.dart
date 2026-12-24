import 'package:drift/drift.dart';

import '../../../core/domain/party_kind.dart';
import '../../../data/db/app_database.dart';
import 'report_queries.dart';

/// Profit for one item (product, or typed name) over the period.
class ItemProfit {
  const ItemProfit(this.name, this.qty, this.profit);

  final String name;

  /// Thousandths (2.5 kg = 2500).
  final int qty;
  final int profit;

  /// Profit per 1 unit, paisa.
  int get each => qty == 0 ? 0 : (profit * 1000 / qty).round();
}

class ProfitWeek {
  const ProfitWeek(this.start, this.end, this.profit);
  final DateTime start;
  final DateTime end;
  final int profit;
}

/// Brief §9 Profit: sales − cost of goods sold − shop expenses.
class ProfitReport {
  const ProfitReport({
    required this.sales,
    required this.cogs,
    required this.expenses,
    required this.noCost,
    required this.weeks,
    required this.items,
  });

  /// Udhaar given to customers + cash sales.
  final int sales;

  /// Buy price × qty of the items sold.
  final int cogs;
  final int expenses;

  /// Sales with no item cost (no items, or items without a buy price):
  /// counted as sales with nothing taken off for cost.
  final int noCost;
  final List<ProfitWeek> weeks;

  /// Most profitable first.
  final List<ItemProfit> items;

  int get gross => sales - cogs;
  int get net => gross - expenses;
}

class ProfitQueries {
  ProfitQueries(this.db);

  final AppDatabase db;

  /// [range] is usually a month (one bar per week).
  Stream<ProfitReport> watch(int businessId, ReportRange range) {
    final buckets = range.buckets;
    final end = buckets.last.$2;
    return db
        .customSelect(
          'SELECT e.id AS id, e.date AS date, e.kind AS kind, '
          'e.amount AS amount, i.id AS item_id, i.name AS item, '
          'i.product_id AS product_id, pr.name AS product, i.qty AS qty, '
          'i.total AS total, COALESCE(i.unit_cost, pr.buy_price) AS cost '
          'FROM entries e '
          'LEFT JOIN parties p ON p.id = e.party_id '
          "LEFT JOIN entry_items i ON i.entry_id = e.id AND e.kind != 'expense' "
          'LEFT JOIN products pr ON pr.id = i.product_id '
          'WHERE e.business_id = ? AND e.deleted_at IS NULL '
          'AND e.date >= ? AND e.date < ? AND ('
          "(e.kind = 'gave' AND p.kind = ?) "
          "OR (e.kind = 'cashIn' AND e.is_sale = 1) "
          "OR e.kind = 'expense') "
          'ORDER BY e.id',
          variables: [
            Variable.withInt(businessId),
            Variable.withDateTime(range.from),
            Variable.withDateTime(end),
            Variable.withInt(PartyKind.customer.index),
          ],
          readsFrom: {db.entries, db.parties, db.entryItems, db.products},
        )
        .watch()
        .map((rows) => _build(rows, buckets));
  }

  static ProfitReport _build(
    List<QueryRow> rows,
    List<(DateTime, DateTime)> buckets,
  ) {
    var sales = 0, cogs = 0, expenses = 0, noCost = 0;
    final week = List.filled(buckets.length, 0);
    final items = <String, ({String name, int qty, int profit})>{};
    int bucketOf(DateTime d) =>
        buckets.indexWhere((b) => !d.isBefore(b.$1) && d.isBefore(b.$2));

    // Rows come grouped by entry (one per item, or one with no item).
    final byEntry = <int, List<QueryRow>>{};
    for (final r in rows) {
      byEntry.putIfAbsent(r.read<int>('id'), () => []).add(r);
    }
    for (final lines in byEntry.values) {
      final first = lines.first;
      final amount = first.read<int>('amount');
      final w = bucketOf(first.read<DateTime>('date'));
      if (first.read<String>('kind') == 'expense') {
        expenses += amount;
        if (w >= 0) week[w] -= amount;
        continue;
      }
      sales += amount;
      var cost = 0;
      final hasItems = first.readNullable<int>('item_id') != null;
      if (!hasItems) {
        noCost += amount;
      } else {
        for (final l in lines) {
          final qty = l.read<int>('qty');
          final unitCost = l.readNullable<int>('cost');
          final total = l.read<int>('total');
          if (unitCost == null) {
            noCost += total;
            continue;
          }
          final c = (unitCost * qty / 1000).round();
          cost += c;
          final pid = l.readNullable<int>('product_id');
          final name =
              l.readNullable<String>('product') ?? l.read<String>('item');
          final key = pid != null ? 'p$pid' : 'n${name.trim().toLowerCase()}';
          final was = items[key];
          items[key] = (
            name: was?.name ?? name,
            qty: (was?.qty ?? 0) + qty,
            profit: (was?.profit ?? 0) + total - c,
          );
        }
      }
      cogs += cost;
      if (w >= 0) week[w] += amount - cost;
    }
    final top =
        [
          for (final i in items.values)
            if (i.profit > 0) ItemProfit(i.name, i.qty, i.profit),
        ]..sort((a, b) {
          final c = b.profit.compareTo(a.profit);
          return c != 0 ? c : a.name.compareTo(b.name);
        });
    return ProfitReport(
      sales: sales,
      cogs: cogs,
      expenses: expenses,
      noCost: noCost,
      weeks: [
        for (final (i, b) in buckets.indexed) ProfitWeek(b.$1, b.$2, week[i]),
      ],
      items: top.take(5).toList(),
    );
  }
}
