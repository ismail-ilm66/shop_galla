import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/core/l10n/l10n.dart';
import 'package:shop_galla/core/notifications/notification_service.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/features/reminders/application/alert_plan.dart';
import 'package:shop_galla/features/reminders/application/reminder_items.dart';

Party party(int id, String name, PartyKind kind, int balance, DateTime due) =>
    Party(
      id: id,
      businessId: 1,
      kind: kind,
      name: name,
      tag: PartyTag.values.first,
      balance: balance,
      dueDate: due,
      createdAt: DateTime(2026),
    );

Reminder row(
  int id,
  ReminderType type,
  DateTime at, {
  String? title,
  int? amount,
}) => Reminder(
  id: id,
  businessId: 1,
  type: type,
  title: title,
  amount: amount,
  dueAt: at,
  repeat: ReminderRepeat.none,
  createdAt: DateTime(2026),
);

void main() {
  final l10n = lookupAppLocalizations(const Locale('en', 'PK'));
  String money(int v) => 'Rs ${v ~/ 100}';

  test(
    'daily summary per day that has something due; overdue keeps counting',
    () {
      final now = DateTime(2026, 12, 22, 12); // Tue, after 9 AM
      final items = buildReminderItems(
        [
          (
            row(
              1,
              ReminderType.bill,
              DateTime(2026, 12, 24, 9),
              title: 'Electricity',
              amount: 845000,
            ),
            null,
          ),
          (
            row(
              2,
              ReminderType.todo,
              DateTime(2026, 12, 23, 17, 30),
              title: 'Order oil',
            ),
            null,
          ),
        ],
        [
          party(
            1,
            'Imran Butt',
            PartyKind.customer,
            345000,
            DateTime(2026, 12, 21),
          ),
          party(2, 'Ayan', PartyKind.supplier, 3328200, DateTime(2026, 12, 23)),
        ],
      );
      final plan = planAlerts(
        items: items,
        now: now,
        alertOn: true,
        alertTime: (9, 0),
        l10n: l10n,
        money: money,
      );
      final summaries = plan.where((a) => a.id < 100000).toList();
      // Today's 9 AM has passed: summaries Wed..Mon (6 days).
      expect(summaries.first.at, DateTime(2026, 12, 23, 9));
      expect(summaries, hasLength(6));
      expect(
        summaries.first.body,
        'Collect Rs 3450 from 1 customer · Pay Rs 33282 to 1 supplier · 1 to-do',
      );
      expect(
        summaries[1].body,
        'Collect Rs 3450 from 1 customer · Pay Rs 33282 to 1 supplier · '
        '1 bill due · 1 to-do',
      );
      // The 9 AM bill is in the summary; the 5:30 PM to-do gets its own.
      final own = plan.where((a) => a.id >= 100000).toList();
      expect(own, hasLength(1));
      expect(own.single.title, 'Order oil');
      expect(own.single.at, DateTime(2026, 12, 23, 17, 30));
    },
  );

  test('alerts off: nothing is scheduled', () {
    expect(
      planAlerts(
        items: buildReminderItems(const [], [
          party(1, 'Imran', PartyKind.customer, 100, DateTime(2026, 12, 23)),
        ]),
        now: DateTime(2026, 12, 22),
        alertOn: false,
        alertTime: (9, 0),
        l10n: l10n,
        money: money,
      ),
      isEmpty,
    );
  });

  test('settled party is not in the plan', () {
    final items = buildReminderItems(const [], [
      party(1, 'Imran', PartyKind.customer, 0, DateTime(2026, 12, 23)),
    ]);
    expect(items, isEmpty);
  });

  test('bills to complete are recalled at 9 PM while any are waiting', () {
    List<PlannedAlert> plan(DateTime now, int waiting, {bool on = true}) =>
        planAlerts(
          items: const [],
          now: now,
          alertOn: on,
          alertTime: (9, 0),
          l10n: l10n,
          money: money,
          pendingBills: waiting,
        );
    final evening = plan(DateTime(2026, 12, 22, 18), 2);
    expect(evening, hasLength(7));
    expect(evening.first.at, DateTime(2026, 12, 22, 21));
    expect(evening.first.payload, 'bills');
    expect(evening.first.title, 'Bills to complete');
    expect(evening.first.body, '2 bills are waiting for their items');
    // After 9 PM the next one is tomorrow.
    expect(
      plan(DateTime(2026, 12, 22, 21, 30), 1).first.at,
      DateTime(2026, 12, 23, 21),
    );
    expect(plan(DateTime(2026, 12, 22, 18), 0), isEmpty);
    expect(plan(DateTime(2026, 12, 22, 18), 3, on: false), isEmpty);
  });
}
