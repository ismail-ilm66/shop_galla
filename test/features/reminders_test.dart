import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/features/cashbook/presentation/cash_entry_screen.dart';
import 'package:shop_galla/features/reminders/presentation/reminders_screen.dart';

import '../helpers/harness.dart';

void main() {
  testWidgets(
    'reminders: sections, filter, done + undo, add to-do, bill',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final h = await Harness.pumpNew(tester);
      final today = DateTime.now();
      final (imran, bill) = await h.run(tester, () async {
        final imran = await h.shop.addParty(
          businessId: h.businessId,
          kind: PartyKind.customer,
          name: 'Imran Butt',
          openingBalance: 345000,
          openingDate: today.subtract(const Duration(days: 5)),
        );
        await h.shop.updateParty(
          imran,
          PartiesCompanion(
            dueDate: Value(DateTime(today.year, today.month, today.day)),
          ),
        );
        final bill = await h.db
            .into(h.db.reminders)
            .insert(
              RemindersCompanion.insert(
                businessId: h.businessId,
                type: ReminderType.bill,
                title: const Value('Electricity bill'),
                amount: const Value(845000),
                dueAt: DateTime(today.year, today.month, today.day + 3, 9),
              ),
            );
        return (imran, bill);
      });
      await h.start(tester);
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      unawaited(router.push(Routes.reminders));
      await Harness.settle(tester);
      await tester.pumpAndSettle();

      expect(find.byType(RemindersScreen), findsOneWidget);
      expect(find.text('Phone alert at 9:00 AM each day'), findsOneWidget);
      expect(find.text('All 2'), findsOneWidget);
      expect(find.text('Collect from Imran'), findsOneWidget);
      expect(find.text('Promised today'), findsOneWidget);
      expect(find.text('THIS WEEK'), findsOneWidget);
      expect(find.text('Electricity bill'), findsOneWidget);

      // Filter: Bills only.
      await tester.ensureVisible(find.byKey(const ValueKey('reminderFilter3')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('reminderFilter3')));
      await tester.pumpAndSettle();
      expect(find.text('Collect from Imran'), findsNothing);
      expect(find.text('Electricity bill'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('reminderFilter0')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('reminderFilter0')));
      await tester.pumpAndSettle();

      // Done on Imran's promised date clears it; Undo brings it back.
      await Harness.tapAndSettle(
        tester,
        find.byKey(ValueKey('reminderDonep$imran')),
      );
      expect(find.text('Collect from Imran'), findsNothing);
      await tester.pumpAndSettle();
      await Harness.tapAndSettle(tester, find.text('Undo'));
      expect(find.text('Collect from Imran'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Add a to-do for tomorrow.
      await tester.tap(find.byKey(const Key('addReminderButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('To-do').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('reminderTitle')),
        'Order canola oil',
      );
      await tester.tap(find.byKey(const ValueKey('reminderRepeatweekly')));
      await tester.pump();
      await Harness.tapAndSettle(
        tester,
        find.byKey(const Key('saveReminderButton')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Order canola oil'), findsOneWidget);
      // First reminder set: permission asked once; tomorrow's summary
      // now counts the to-do.
      expect(h.notifications.asked, 1);
      expect(
        h.notifications.plans.last.map((a) => a.body),
        contains(contains('1 to-do')),
      );
      expect(find.textContaining('Every week'), findsOneWidget);

      // Done on a bill opens Add expense filled in from it.
      await Harness.tapAndSettle(
        tester,
        find.byKey(ValueKey('reminderDoner$bill')),
      );
      await tester.pumpAndSettle();
      final entry = tester.widget<CashEntryScreen>(
        find.byType(CashEntryScreen),
      );
      expect(entry.billId, bill);
      expect(entry.amount, 845000);
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );
}
