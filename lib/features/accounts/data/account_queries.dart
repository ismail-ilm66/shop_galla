import 'package:drift/drift.dart';

import '../../../core/domain/party_kind.dart';
import '../../../data/db/app_database.dart';

/// [Effects.accountSql] over `e.` columns (joins below have their own
/// `kind`). Kept equal to it by the account statement test.
const _accountEffect =
    "(CASE WHEN e.kind IN ('got','cashIn','transferIn','opening') "
    'THEN e.amount ELSE -e.amount END)';

/// One line of an account statement or of "Today's moves".
class AccountLine {
  const AccountLine({
    required this.entry,
    required this.delta,
    this.running,
    this.accountName,
    this.partyName,
    this.partyKind,
    this.categoryName,
    this.otherAccount,
    this.fee,
  });

  final Entry entry;

  /// Signed change to this account.
  final int delta;

  /// Account balance right after this line (statements only).
  final int? running;
  final String? accountName;
  final String? partyName;
  final PartyKind? partyKind;
  final String? categoryName;

  /// The other side of a transfer.
  final String? otherAccount;

  /// Bank fee paid with this transfer, if any.
  final int? fee;
}

typedef AccountPage = ({List<AccountLine> lines, bool hasMore});

class AccountQueries {
  AccountQueries(this.db);

  final AppDatabase db;

  static const _select =
      'SELECT e.*, $_accountEffect AS delta, a.name AS a_name, '
      'p.name AS p_name, p.kind AS p_kind, c.name AS c_name, '
      '(SELECT oa.name FROM entries t JOIN accounts oa ON oa.id = t.account_id '
      'WHERE t.transfer_id = e.transfer_id AND t.id != e.id '
      "AND t.kind IN ('transferIn','transferOut') LIMIT 1) AS other_acc, "
      '(SELECT t.amount FROM entries t WHERE t.transfer_id = e.transfer_id '
      "AND t.kind = 'expense' AND t.deleted_at IS NULL LIMIT 1) AS fee";

  static const _joins =
      'FROM entries e JOIN accounts a ON a.id = e.account_id '
      'LEFT JOIN parties p ON p.id = e.party_id '
      'LEFT JOIN expense_categories c ON c.id = e.category_id';

  AccountLine _line(QueryRow r, {bool running = false}) => AccountLine(
    entry: db.entries.map(r.data),
    delta: r.read<int>('delta'),
    running: running ? r.read<int>('running') : null,
    accountName: r.readNullable<String>('a_name'),
    partyName: r.readNullable<String>('p_name'),
    partyKind: switch (r.readNullable<int>('p_kind')) {
      null => null,
      final k => PartyKind.values[k],
    },
    categoryName: r.readNullable<String>('c_name'),
    otherAccount: r.readNullable<String>('other_acc'),
    fee: r.readNullable<int>('fee'),
  );

  /// Newest first with the running balance (window over all live entries
  /// of the account, so paging keeps it right).
  Stream<AccountPage> watchStatement(int accountId, int limit) => db
      .customSelect(
        'SELECT * FROM ($_select, SUM($_accountEffect) OVER '
        '(ORDER BY e.date ASC, e.id ASC ROWS UNBOUNDED PRECEDING) AS running '
        '$_joins WHERE e.account_id = ? AND e.deleted_at IS NULL) '
        'ORDER BY date DESC, id DESC LIMIT ?',
        variables: [Variable.withInt(accountId), Variable.withInt(limit + 1)],
        readsFrom: {db.entries, db.accounts, db.parties, db.expenseCategories},
      )
      .watch()
      .map(
        (rows) => (
          lines: [for (final r in rows.take(limit)) _line(r, running: true)],
          hasMore: rows.length > limit,
        ),
      );

  /// Money in and out of one account since [from], openings left out.
  Stream<({int moneyIn, int moneyOut})> watchInOut(
    int accountId,
    DateTime from,
  ) => db
      .customSelect(
        'SELECT COALESCE(SUM(CASE WHEN d > 0 THEN d END), 0) AS i, '
        'COALESCE(SUM(CASE WHEN d < 0 THEN -d END), 0) AS o FROM '
        '(SELECT $_accountEffect AS d FROM entries e WHERE e.account_id = ? '
        "AND e.deleted_at IS NULL AND e.kind != 'opening' AND e.date >= ?)",
        variables: [Variable.withInt(accountId), Variable.withDateTime(from)],
        readsFrom: {db.entries},
      )
      .watchSingle()
      .map((r) => (moneyIn: r.read<int>('i'), moneyOut: r.read<int>('o')));

  /// Every money move of the business since [from], newest first. A
  /// transfer shows once (its "out" side); its fee rides along.
  Stream<List<AccountLine>> watchMoves(int businessId, DateTime from) => db
      .customSelect(
        '$_select $_joins WHERE e.business_id = ? AND e.deleted_at IS NULL '
        "AND e.date >= ? AND e.kind NOT IN ('opening', 'transferIn') "
        "AND NOT (e.kind = 'expense' AND e.transfer_id IS NOT NULL) "
        'ORDER BY e.date DESC, e.id DESC LIMIT 100',
        variables: [Variable.withInt(businessId), Variable.withDateTime(from)],
        readsFrom: {db.entries, db.accounts, db.parties, db.expenseCategories},
      )
      .watch()
      .map((rows) => [for (final r in rows) _line(r)]);
}
