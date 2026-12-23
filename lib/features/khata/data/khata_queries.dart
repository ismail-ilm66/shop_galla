import 'package:drift/drift.dart';

import '../../../core/domain/party_kind.dart';
import '../../../data/db/app_database.dart';

enum PartySort { recent, highest, name, oldestDue }

enum PartyFilter { all, due, advance, settled }

typedef PartyQuery = ({
  PartyKind kind,
  String search,
  PartySort sort,
  PartyFilter filter,
  int limit,
});

/// A party with its latest entry, for list rows.
class PartyRow {
  const PartyRow(this.party, this.lastKind, this.lastAmount, this.lastDate);

  final Party party;
  final EntryKind? lastKind;
  final int? lastAmount;
  final DateTime? lastDate;
}

class KhataTotals {
  const KhataTotals({
    this.toGet = 0,
    this.toGive = 0,
    this.customersOwing = 0,
    this.suppliersOwed = 0,
    this.customerCount = 0,
    this.supplierCount = 0,
  });

  /// Sum of customer balances > 0.
  final int toGet;

  /// Sum of supplier balances > 0.
  final int toGive;
  final int customersOwing;
  final int suppliersOwed;
  final int customerCount;
  final int supplierCount;
}

/// Customer dues split by age, oldest unpaid credit first (FIFO): a payment
/// clears the oldest udhaar first, so what is left is the newest.
class DuesByAge {
  const DuesByAge(this.upTo30, this.days31to60, this.over60);

  final int upTo30;
  final int days31to60;
  final int over60;

  int get total => upTo30 + days31to60 + over60;
  int get over30 => days31to60 + over60;
}

class KhataQueries {
  KhataQueries(this.db);

  final AppDatabase db;

  Stream<List<PartyRow>> watchParties(int businessId, PartyQuery q) {
    final where = StringBuffer(
      'p.business_id = ? AND p.kind = ? AND p.deleted_at IS NULL',
    );
    final vars = <Variable<Object>>[
      Variable.withInt(businessId),
      Variable.withInt(q.kind.index),
    ];
    final s = q.search.trim();
    if (s.isNotEmpty) {
      final digits = s.replaceAll(RegExp(r'\D'), '');
      where.write(' AND (p.name LIKE ? ESCAPE \'\\\'');
      vars.add(Variable.withString('%${_escape(s)}%'));
      if (digits.length >= 3) {
        // Match "0301…" against "+92301…" by the digits after the first 0.
        where.write(' OR p.phone LIKE ?');
        vars.add(
          Variable.withString('%${digits.replaceFirst(RegExp('^0+'), '')}%'),
        );
      }
      where.write(')');
    }
    switch (q.filter) {
      case PartyFilter.all:
        break;
      case PartyFilter.due:
        where.write(' AND p.balance > 0');
      case PartyFilter.advance:
        where.write(' AND p.balance < 0');
      case PartyFilter.settled:
        where.write(' AND p.balance = 0');
    }
    final order = switch (q.sort) {
      PartySort.recent =>
        'COALESCE(p.last_entry_at, p.created_at) DESC, p.id DESC',
      PartySort.highest => 'p.balance DESC, p.id DESC',
      PartySort.name => 'p.name COLLATE NOCASE ASC',
      PartySort.oldestDue =>
        'p.due_date IS NULL, p.due_date ASC, p.balance DESC',
    };
    return db
        .customSelect(
          'SELECT p.*, le.kind AS l_kind, le.amount AS l_amount, '
          'le.date AS l_date FROM parties p '
          'LEFT JOIN entries le ON le.id = (SELECT e.id FROM entries e '
          'WHERE e.party_id = p.id AND e.deleted_at IS NULL '
          'ORDER BY e.date DESC, e.id DESC LIMIT 1) '
          'WHERE $where ORDER BY $order LIMIT ${q.limit}',
          variables: vars,
          readsFrom: {db.parties, db.entries},
        )
        .watch()
        .map(
          (rows) => [
            for (final r in rows)
              PartyRow(
                db.parties.map(r.data),
                switch (r.readNullable<String>('l_kind')) {
                  null => null,
                  final k => EntryKind.values.byName(k),
                },
                r.readNullable<int>('l_amount'),
                r.readNullable<DateTime>('l_date'),
              ),
          ],
        );
  }

  Stream<KhataTotals> watchTotals(int businessId) => db
      .customSelect(
        'SELECT '
        'COALESCE(SUM(CASE WHEN kind = 0 AND balance > 0 THEN balance END), 0) AS get, '
        'COALESCE(SUM(CASE WHEN kind = 1 AND balance > 0 THEN balance END), 0) AS give, '
        'COUNT(CASE WHEN kind = 0 AND balance > 0 THEN 1 END) AS n_get, '
        'COUNT(CASE WHEN kind = 1 AND balance > 0 THEN 1 END) AS n_give, '
        'COUNT(CASE WHEN kind = 0 THEN 1 END) AS n_c, '
        'COUNT(CASE WHEN kind = 1 THEN 1 END) AS n_s '
        'FROM parties WHERE business_id = ? AND deleted_at IS NULL',
        variables: [Variable.withInt(businessId)],
        readsFrom: {db.parties},
      )
      .watchSingle()
      .map(
        (r) => KhataTotals(
          toGet: r.read<int>('get'),
          toGive: r.read<int>('give'),
          customersOwing: r.read<int>('n_get'),
          suppliersOwed: r.read<int>('n_give'),
          customerCount: r.read<int>('n_c'),
          supplierCount: r.read<int>('n_s'),
        ),
      );

  /// FIFO dues aging for customers ([kind] = customer) or suppliers.
  Stream<DuesByAge> watchDuesByAge(
    int businessId,
    DateTime now, {
    PartyKind kind = PartyKind.customer,
  }) {
    final d30 = now.subtract(const Duration(days: 30));
    final d60 = now.subtract(const Duration(days: 60));
    final raise = kind.isCustomer ? "'gave'" : "'bought'";
    return db
        .customSelect(
          'WITH u AS (SELECT e.date AS date, '
          'MAX(0, MIN(e.amount, p.balance - (e.cum - e.amount))) AS unpaid '
          'FROM (SELECT party_id, amount, date, SUM(amount) OVER '
          '(PARTITION BY party_id ORDER BY date DESC, id DESC) AS cum '
          'FROM entries WHERE deleted_at IS NULL AND amount > 0 '
          "AND kind IN ($raise, 'opening')) e "
          'JOIN parties p ON p.id = e.party_id '
          'WHERE p.business_id = ? AND p.kind = ? AND p.balance > 0 '
          'AND p.deleted_at IS NULL) '
          'SELECT COALESCE(SUM(CASE WHEN date >= ? THEN unpaid END), 0) AS a, '
          'COALESCE(SUM(CASE WHEN date < ? AND date >= ? THEN unpaid END), 0) AS b, '
          'COALESCE(SUM(CASE WHEN date < ? THEN unpaid END), 0) AS c FROM u',
          variables: [
            Variable.withInt(businessId),
            Variable.withInt(kind.index),
            Variable.withDateTime(d30),
            Variable.withDateTime(d30),
            Variable.withDateTime(d60),
            Variable.withDateTime(d60),
          ],
          readsFrom: {db.parties, db.entries},
        )
        .watchSingle()
        .map(
          (r) =>
              DuesByAge(r.read<int>('a'), r.read<int>('b'), r.read<int>('c')),
        );
  }

  static String _escape(String s) =>
      s.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');
}
