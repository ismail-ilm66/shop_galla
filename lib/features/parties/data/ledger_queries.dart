import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart';
import '../../../data/db/effects.dart';

/// One ledger row: the entry, its running party balance after it, the
/// account it went through and the first item names.
class LedgerRow {
  const LedgerRow({
    required this.entry,
    required this.running,
    this.accountName,
    this.items,
  });

  final Entry entry;

  /// Party balance right after this entry (oldest → newest).
  final int running;
  final String? accountName;

  /// "Atta 10kg, cooking oil" (first few item names) or null.
  final String? items;
}

typedef LedgerPage = ({List<LedgerRow> rows, bool hasMore});

class LedgerQueries {
  LedgerQueries(this.db);

  final AppDatabase db;

  /// Newest first, [limit] rows; the running balance comes from a window
  /// function over all live entries of the party, so paging never breaks
  /// it.
  Stream<LedgerPage> watchLedger(int partyId, int limit) => db
      .customSelect(
        'SELECT * FROM (SELECT e.*, a.name AS acc_name, '
        '(SELECT group_concat(name, \', \') FROM (SELECT i.name FROM '
        'entry_items i WHERE i.entry_id = e.id ORDER BY i.id LIMIT 4)) '
        'AS item_names, '
        // kind / amount are only in `entries`, so the shared CASE is safe.
        'SUM(${Effects.partySql}) '
        'OVER (ORDER BY e.date ASC, e.id ASC ROWS UNBOUNDED PRECEDING) '
        'AS running FROM entries e LEFT JOIN accounts a ON a.id = e.account_id '
        'WHERE e.party_id = ? AND e.deleted_at IS NULL) '
        'ORDER BY date DESC, id DESC LIMIT ?',
        variables: [Variable.withInt(partyId), Variable.withInt(limit + 1)],
        readsFrom: {db.entries, db.accounts, db.entryItems},
      )
      .watch()
      .map((rows) {
        final out = [
          for (final r in rows.take(limit))
            LedgerRow(
              entry: db.entries.map(r.data),
              running: r.read<int>('running'),
              accountName: r.readNullable<String>('acc_name'),
              items: r.readNullable<String>('item_names'),
            ),
        ];
        return (rows: out, hasMore: rows.length > limit);
      });

  /// Sum of entries of [kind] for the party since [from].
  Stream<int> watchSumSince(int partyId, EntryKind kind, DateTime from) => db
      .customSelect(
        'SELECT COALESCE(SUM(amount), 0) AS s FROM entries '
        'WHERE party_id = ? AND kind = ? AND deleted_at IS NULL AND date >= ?',
        variables: [
          Variable.withInt(partyId),
          Variable.withString(kind.name),
          Variable.withDateTime(from),
        ],
        readsFrom: {db.entries},
      )
      .watchSingle()
      .map((r) => r.read<int>('s'));
}
