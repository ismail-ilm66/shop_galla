import 'package:drift/drift.dart';

import '../db/app_database.dart';

/// Reminders: bills to pay now; collect / pay / to-do reminders join in
/// M5.1. A repeating reminder moves to its next date when done.
class ReminderRepository {
  ReminderRepository(this.db);

  final AppDatabase db;

  Future<int> add({
    required int businessId,
    required ReminderType type,
    required DateTime dueAt,
    String? title,
    int? amount,
    int? partyId,
    ReminderRepeat repeat = ReminderRepeat.none,
  }) => db
      .into(db.reminders)
      .insert(
        RemindersCompanion.insert(
          businessId: businessId,
          type: type,
          dueAt: dueAt,
          title: Value(title),
          amount: Value(amount),
          partyId: Value(partyId),
          repeat: Value(repeat),
        ),
      );

  /// Marks [id] done; a repeating one moves on to its next date instead.
  Future<void> done(int id) => db.transaction(() async {
    final r = await (db.select(
      db.reminders,
    )..where((x) => x.id.equals(id))).getSingle();
    final next = nextDate(r.dueAt, r.repeat);
    await (db.update(db.reminders)..where((x) => x.id.equals(id))).write(
      next == null
          ? RemindersCompanion(doneAt: Value(DateTime.now()))
          : RemindersCompanion(dueAt: Value(next)),
    );
  });

  /// Undo for [done]: puts [before] back as it was.
  Future<void> restore(Reminder before) =>
      (db.update(db.reminders)..where((x) => x.id.equals(before.id))).write(
        RemindersCompanion(
          dueAt: Value(before.dueAt),
          doneAt: Value(before.doneAt),
        ),
      );

  Future<void> remove(int id) =>
      (db.delete(db.reminders)..where((x) => x.id.equals(id))).go();

  /// Open bills of the business, soonest first.
  Stream<List<Reminder>> watchBills(int businessId) =>
      (db.select(db.reminders)
            ..where(
              (r) =>
                  r.businessId.equals(businessId) &
                  r.type.equalsValue(ReminderType.bill) &
                  r.doneAt.isNull(),
            )
            ..orderBy([(r) => OrderingTerm.asc(r.dueAt)]))
          .watch();

  /// The party's open reminder of [type] (at most one is kept).
  Stream<Reminder?> watchPartyReminder(int partyId, ReminderType type) =>
      (db.select(db.reminders)
            ..where(
              (r) =>
                  r.partyId.equals(partyId) &
                  r.type.equalsValue(type) &
                  r.doneAt.isNull(),
            )
            ..limit(1))
          .watchSingleOrNull();

  /// Turns the weekly "remind me to collect" on (replacing any older one)
  /// or off. It ends by itself once the party has paid (M5.1 skips and
  /// closes it when the balance is no longer due).
  Future<void> setCollect({
    required int businessId,
    required int partyId,
    required bool on,
    int? amount,
    DateTime? now,
  }) => db.transaction(() async {
    await (db.delete(db.reminders)..where(
          (r) =>
              r.partyId.equals(partyId) &
              r.type.equalsValue(ReminderType.collect) &
              r.doneAt.isNull(),
        ))
        .go();
    if (!on) return;
    await add(
      businessId: businessId,
      type: ReminderType.collect,
      partyId: partyId,
      amount: amount,
      dueAt: nextSaturday(now ?? DateTime.now()),
      repeat: ReminderRepeat.weekly,
    );
  });

  /// The coming Saturday at 10 AM (next week's when it is already past).
  static DateTime nextSaturday(DateTime now) {
    final days = (DateTime.saturday - now.weekday) % 7;
    var at = DateTime(now.year, now.month, now.day + days, 10);
    if (!at.isAfter(now)) at = DateTime(at.year, at.month, at.day + 7, 10);
    return at;
  }

  /// The date after [from] for [repeat]; null when it does not repeat.
  /// Monthly keeps the day, clamped to the month's last day (Jan 31 →
  /// Feb 28).
  static DateTime? nextDate(DateTime from, ReminderRepeat repeat) {
    switch (repeat) {
      case ReminderRepeat.none:
        return null;
      case ReminderRepeat.daily:
        return DateTime(from.year, from.month, from.day + 1, from.hour);
      case ReminderRepeat.weekly:
        return DateTime(from.year, from.month, from.day + 7, from.hour);
      case ReminderRepeat.monthly:
        final last = DateTime(from.year, from.month + 2, 0).day;
        return DateTime(
          from.year,
          from.month + 1,
          from.day > last ? last : from.day,
          from.hour,
        );
    }
  }
}
