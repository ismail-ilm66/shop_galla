import 'enums.dart';

/// How one entry moves balances. Kept in one place so the Dart repository,
/// the SQL running-balance queries and the tests all agree.
abstract final class Effects {
  /// Change to `party.balance`.
  static int party(EntryKind kind, int amount) => switch (kind) {
    EntryKind.gave || EntryKind.bought || EntryKind.opening => amount,
    EntryKind.got || EntryKind.paid => -amount,
    _ => 0,
  };

  /// Change to `account.balance` (only when the entry names an account).
  /// Money in: got, cash in, transfer in, account opening. Everything else
  /// takes money out of the account.
  static int account(EntryKind kind, int amount) => switch (kind) {
    EntryKind.got ||
    EntryKind.cashIn ||
    EntryKind.transferIn ||
    EntryKind.opening => amount,
    _ => -amount,
  };

  /// SQL for [party] over the `entries` columns `kind` and `amount`.
  static const partySql =
      "(CASE kind WHEN 'gave' THEN amount WHEN 'bought' THEN amount "
      "WHEN 'opening' THEN amount WHEN 'got' THEN -amount "
      "WHEN 'paid' THEN -amount ELSE 0 END)";

  /// SQL for [account].
  static const accountSql =
      "(CASE WHEN kind IN ('got','cashIn','transferIn','opening') "
      'THEN amount ELSE -amount END)';
}
