import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../data/db/app_database.dart';
import 'reminder_items.dart';

/// Ids: one daily summary per day ahead, one alert per timed reminder.
const _summaryId = 1000;
const _billsId = 2000;

/// Bills saved with total + photo are recalled at 9 PM (brief §7.3 #14).
const billsAlertHour = 21;
const _rowId = 100000;

/// The phone alerts for the next week (brief §11): one summary at the
/// alert time each day that has something due (overdue things keep
/// counting), plus an alert at the time of each bill / to-do reminder
/// unless that is the summary time anyway.
List<PlannedAlert> planAlerts({
  required List<ReminderItem> items,
  required DateTime now,
  required bool alertOn,
  required (int, int) alertTime,
  required AppLocalizations l10n,
  required String Function(int) money,
  int pendingBills = 0,
}) {
  if (!alertOn) return const [];
  final (h, m) = alertTime;
  final today = dayOf(now);
  final alerts = <PlannedAlert>[];
  for (var d = 0; d < 7; d++) {
    final day = DateTime(today.year, today.month, today.day + d);
    final at = DateTime(day.year, day.month, day.day, h, m);
    if (!at.isAfter(now)) continue;
    final due = [
      for (final i in items)
        if (!dayOf(i.date).isAfter(day)) i,
    ];
    final body = summaryLine(due, l10n, money);
    if (body == null) continue;
    alerts.add(
      PlannedAlert(
        id: _summaryId + d,
        at: at,
        title: l10n.notifTodayTitle,
        body: body,
      ),
    );
  }
  if (pendingBills > 0) {
    for (var d = 0; d < 7; d++) {
      final at = DateTime(
        today.year,
        today.month,
        today.day + d,
        billsAlertHour,
      );
      if (!at.isAfter(now)) continue;
      alerts.add(
        PlannedAlert(
          id: _billsId + d,
          at: at,
          title: l10n.billsToComplete,
          body: l10n.notifBillsWaiting(pendingBills),
          payload: 'bills',
        ),
      );
    }
  }
  final until = now.add(const Duration(days: 30));
  for (final i in items) {
    final r = i.row;
    if (r == null) continue;
    if (r.type != ReminderType.bill && r.type != ReminderType.todo) continue;
    if (!r.dueAt.isAfter(now) || r.dueAt.isAfter(until)) continue;
    if (alertOn && r.dueAt.hour == h && r.dueAt.minute == m) continue;
    alerts.add(
      PlannedAlert(
        id: _rowId + r.id,
        at: r.dueAt,
        title: r.title ?? l10n.notifTodayTitle,
        body: r.amount == null
            ? l10n.remindersTitle
            : l10n.dueOn(money(r.amount!)),
      ),
    );
  }
  return alerts;
}

/// "Collect Rs 3,450 from 2 customers · Pay Rs 33,282 to 1 supplier ·
/// 1 bill due · 2 to-dos"; null when nothing is due.
String? summaryLine(
  List<ReminderItem> due,
  AppLocalizations l10n,
  String Function(int) money,
) {
  int sum(ReminderType t) =>
      due.where((i) => i.type == t).fold(0, (s, i) => s + (i.amount ?? 0));
  int count(ReminderType t) => due.where((i) => i.type == t).length;
  final parts = [
    if (count(ReminderType.collect) > 0)
      l10n.notifCollect(
        money(sum(ReminderType.collect)),
        count(ReminderType.collect),
      ),
    if (count(ReminderType.pay) > 0)
      l10n.notifPay(money(sum(ReminderType.pay)), count(ReminderType.pay)),
    if (count(ReminderType.bill) > 0) l10n.notifBills(count(ReminderType.bill)),
    if (count(ReminderType.todo) > 0) l10n.notifTodos(count(ReminderType.todo)),
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}
