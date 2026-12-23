import '../../../data/db/app_database.dart';
import '../../../data/db/effects.dart';

/// Pure rules shared by Add entry, Quick entry and Voice entry.
abstract final class EntryRules {
  /// Payments (got / paid) move money through an account ("Paid via").
  static bool usesAccount(EntryKind k) =>
      k == EntryKind.got || k == EntryKind.paid;

  /// Entries that raise what is owed can carry a due date.
  static bool raisesBalance(EntryKind k) => Effects.party(k, 1) > 0;

  /// Over the customer's credit limit after adding [amount] of [kind]
  /// (brief §9 Limits). Only udhaar to customers is checked.
  static bool overLimit(Party p, EntryKind kind, int amount) {
    final limit = p.creditLimit;
    if (limit == null || !p.kind.isCustomer || !raisesBalance(kind)) {
      return false;
    }
    return p.balance + Effects.party(kind, amount) > limit;
  }

  /// The most that can be given without crossing the limit (0 if none).
  static int roomUnderLimit(Party p) {
    final limit = p.creditLimit;
    if (limit == null) return 0;
    final room = limit - p.balance;
    return room > 0 ? room : 0;
  }
}
