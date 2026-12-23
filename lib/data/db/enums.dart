/// Stored enums (brief §8). Names are persisted as text: never rename.
library;

enum EntryKind {
  gave,
  got,
  bought,
  paid,
  cashIn,
  cashOut,
  expense,
  opening,
  transferOut,
  transferIn;

  /// Entries that belong to a customer or supplier khata.
  bool get isPartyKind =>
      this == gave || this == got || this == bought || this == paid;

  /// Red side: the party balance goes up (gave / bought).
  bool get raisesBalance => this == gave || this == bought;
}

enum DetailsStatus { none, pending, complete }

enum EntrySource { quick, voice, scan, manual, import, list }

enum AccountType { cash, bank, wallet, other }

enum PartyTag { none, regular, goodPayer, latePayer }

enum ProductSource { manual, scan, voice }

enum AliasScript { roman, urdu, hindi }

enum LineSource { voice, typed, list, scan }

enum ReminderType { collect, pay, bill, todo }

enum ReminderRepeat { none, daily, weekly, monthly }
