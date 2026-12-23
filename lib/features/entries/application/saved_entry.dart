import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/app_database.dart';

/// What the Success screen shows, read once right after saving so the
/// screen appears at once (brief §7.12).
class SavedEntry {
  const SavedEntry({
    required this.entry,
    required this.againLocation,
    this.party,
    this.account,
    this.undoable = false,
  });

  final Entry entry;

  /// The party after the save (new balance).
  final Party? party;

  /// The account after the save (new balance), for payments.
  final Account? account;

  /// "Add another" goes here (same entry screen, same party type).
  final String againLocation;

  /// Quick entry offers Undo for 5 s.
  final bool undoable;

  /// Green style: payments, cash in and sales. Red: udhaar, purchases,
  /// cash out and expenses.
  bool get moneyIn => switch (entry.kind) {
    EntryKind.gave ||
    EntryKind.bought ||
    EntryKind.cashOut ||
    EntryKind.expense ||
    EntryKind.transferOut => false,
    _ => true,
  };

  /// A payment that cleared the whole balance ("Khata is clear!").
  bool get cleared => moneyIn && party != null && party!.balance == 0;

  static Future<SavedEntry> load(
    AppDatabase db,
    int entryId, {
    required String againLocation,
    bool undoable = false,
  }) async {
    final e = await (db.select(
      db.entries,
    )..where((x) => x.id.equals(entryId))).getSingle();
    final party = e.partyId == null
        ? null
        : await (db.select(
            db.parties,
          )..where((x) => x.id.equals(e.partyId!))).getSingleOrNull();
    final account = e.accountId == null
        ? null
        : await (db.select(
            db.accounts,
          )..where((x) => x.id.equals(e.accountId!))).getSingleOrNull();
    return SavedEntry(
      entry: e,
      party: party,
      account: account,
      againLocation: againLocation,
      undoable: undoable,
    );
  }
}

/// When the last Quick entry was saved: a second one within
/// [fastRepeatWindow] gets a short toast instead of the Success screen.
class LastQuickSave extends Notifier<DateTime?> {
  static const fastRepeatWindow = Duration(seconds: 10);

  @override
  DateTime? build() => null;

  /// Records a save at [now]; returns true when it is a fast repeat.
  bool mark(DateTime now) {
    final last = state;
    state = now;
    return last != null && now.difference(last) < fastRepeatWindow;
  }
}

final lastQuickSaveProvider = NotifierProvider<LastQuickSave, DateTime?>(
  LastQuickSave.new,
);
