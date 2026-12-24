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
