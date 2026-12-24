import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/dates.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/product_repository.dart';
import '../../backup/application/backup_controller.dart';
import '../../products/application/product_providers.dart';

/// One line on the Reminders screen: a reminder row, or a party's
/// collect-by / pay-by date (brief §7.1 #18).
class ReminderItem {
  const ReminderItem({
    required this.type,
    required this.date,
    this.row,
    this.party,
    this.amount,
    this.lowStock = const [],
    this.expiring = const [],
    this.backupDays,
  });

  /// Days without a Drive backup: the "No backup" to-do.
  final int? backupDays;

  bool get isBackup => backupDays != null;

  final ReminderType type;
  final DateTime date;

  /// Set for items from the reminders table.
  final Reminder? row;

  /// The customer / supplier (party dates, and collect / pay rows).
  final Party? party;
  final int? amount;

  /// Products running low: the "Restock" to-do.
  final List<Product> lowStock;

  bool get isLowStock => lowStock.isNotEmpty;

  /// Products expiring within 30 days: the "Check expiry" to-do.
  final List<Product> expiring;

  bool get isExpiring => expiring.isNotEmpty;

  /// A party's promised date rather than a reminder row.
  bool get isPartyDate =>
      row == null && !isLowStock && !isExpiring && !isBackup;
}

/// Open reminder rows with their party (if any).
final _openRowsProvider = StreamProvider.autoDispose<List<(Reminder, Party?)>>((
  ref,
) {
  final db = ref.watch(databaseProvider);
  final biz = ref.watch(businessIdProvider);
  final q =
      db.select(db.reminders).join([
          leftOuterJoin(
            db.parties,
            db.parties.id.equalsExp(db.reminders.partyId),
          ),
        ])
        ..where(
          db.reminders.businessId.equals(biz) & db.reminders.doneAt.isNull(),
        )
        ..orderBy([OrderingTerm.asc(db.reminders.dueAt)]);
  return q.watch().map(
    (rows) => [
      for (final r in rows)
        (r.readTable(db.reminders), r.readTableOrNull(db.parties)),
    ],
  );
});

/// Parties with a collect-by / pay-by date.
final _datedPartiesProvider = StreamProvider.autoDispose<List<Party>>((ref) {
  final db = ref.watch(databaseProvider);
  final biz = ref.watch(businessIdProvider);
  return (db.select(db.parties)..where(
        (p) =>
            p.businessId.equals(biz) &
            p.dueDate.isNotNull() &
            p.deletedAt.isNull(),
      ))
      .watch();
});

/// Everything to remind about, soonest first. Party dates count only
/// while money is due; a collect / pay reminder ends once the party is
/// settled, and gives way to the party's own promised date.
final reminderItemsProvider = Provider.autoDispose<List<ReminderItem>?>((ref) {
  final rows = ref.watch(_openRowsProvider).value;
  final parties = ref.watch(_datedPartiesProvider).value;
  if (rows == null || parties == null) return null;
  final now = DateTime.now();
  final seen = ref.watch(
    appPrefsProvider.select((p) => p.raw[PrefKeys.lowStockSeen]),
  );
  final low = seen == dayKey(now)
      ? const <Product>[]
      : [
          for (final p
              in ref.watch(productsProvider).value ?? const <Product>[])
            if (p.lowStock) p,
        ];
  final expirySeen = ref.watch(
    appPrefsProvider.select((p) => p.raw[PrefKeys.expirySeen]),
  );
  final expiring = expirySeen == dayKey(now)
      ? const <Product>[]
      : expiringSoon(
          ref.watch(productsProvider).value ?? const <Product>[],
          now,
        );
  final backup = ref.watch(backupStatusProvider);
  final backupSeen = ref.watch(
    appPrefsProvider.select((p) => p.raw[PrefKeys.backupSeen]),
  );
  return buildReminderItems(
    rows,
    parties,
    lowStock: low,
    expiring: expiring,
    backupDays: backupSeen != dayKey(now) && backup.overdue(now)
        ? backup.daysWithout(now)
        : null,
    now: now,
  );
});

/// Products whose expiry month starts within 30 days (or has passed),
/// soonest first.
List<Product> expiringSoon(List<Product> products, DateTime now) {
  final until = now.add(const Duration(days: 30));
  return [
    for (final p in products)
      if (p.expiry != null && !p.expiry!.isAfter(until)) p,
  ]..sort((a, b) => a.expiry!.compareTo(b.expiry!));
}

/// "2026-12-24": the day key stored for "done today".
String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

List<ReminderItem> buildReminderItems(
  List<(Reminder, Party?)> rows,
  List<Party> parties, {
  List<Product> lowStock = const [],
  List<Product> expiring = const [],
  int? backupDays,
  DateTime? now,
}) {
  final items = <ReminderItem>[
    if (backupDays != null)
      ReminderItem(
        type: ReminderType.todo,
        date: dayOf(now ?? DateTime.now()),
        backupDays: backupDays,
      ),
    if (lowStock.isNotEmpty)
      ReminderItem(
        type: ReminderType.todo,
        date: dayOf(now ?? DateTime.now()),
        lowStock: lowStock,
      ),
    if (expiring.isNotEmpty)
      ReminderItem(
        type: ReminderType.todo,
        date: dayOf(now ?? DateTime.now()),
        expiring: expiring,
      ),
  ];
  final dated = <int>{};
  for (final p in parties) {
    if (p.balance <= 0) continue;
    dated.add(p.id);
    items.add(
      ReminderItem(
        type: p.kind.isCustomer ? ReminderType.collect : ReminderType.pay,
        date: p.dueDate!,
        party: p,
        amount: p.balance,
      ),
    );
  }
  for (final (r, p) in rows) {
    final forParty =
        r.type == ReminderType.collect || r.type == ReminderType.pay;
    if (forParty) {
      if (p == null || p.deletedAt != null) continue;
      if (p.balance <= 0 || dated.contains(p.id)) continue;
    }
    items.add(
      ReminderItem(
        type: r.type,
        date: r.dueAt,
        row: r,
        party: p,
        amount: forParty ? p!.balance : r.amount,
      ),
    );
  }
  items.sort((a, b) => a.date.compareTo(b.date));
  return items;
}

/// Today (and anything overdue), the next 7 days, later.
enum ReminderSection { today, week, later }

ReminderSection sectionOf(DateTime date, DateTime now) {
  final today = dayOf(now);
  final d = dayOf(date);
  if (!d.isAfter(today)) return ReminderSection.today;
  if (d.isBefore(today.add(const Duration(days: 7)))) {
    return ReminderSection.week;
  }
  return ReminderSection.later;
}
