import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/core/share/share_service.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/features/reminders/presentation/payment_reminder_screen.dart';

import '../helpers/fake_share.dart';
import '../helpers/harness.dart';

void main() {
  testWidgets(
    'ledger → Remind → preview, weekly collect, SMS, WhatsApp',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final h = await Harness.pumpNew(tester);
      final share = FakeShare();
      h.overrides.add(shareServiceProvider.overrideWithValue(share));
      final imran = await h.run(tester, () async {
        final id = await h.shop.addParty(
          businessId: h.businessId,
          kind: PartyKind.customer,
          name: 'Imran Butt',
          phone: '+923014455812',
          openingBalance: 345000,
          openingDate: DateTime.now().subtract(const Duration(days: 3)),
        );
        await h.shop.addAccount(
          businessId: h.businessId,
          type: AccountType.wallet,
          name: 'JazzCash',
          showOnSlips: true,
        );
        return id;
      });
      await h.start(tester);
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      unawaited(router.push(Routes.party(imran)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remind'));
      await Harness.settle(tester);
      await tester.pumpAndSettle();

      expect(find.byType(PaymentReminderScreen), findsOneWidget);
      expect(find.text('To Imran Butt · Rs 3,450 due'), findsOneWidget);
      String preview() => tester
          .widgetList<RichText>(
            find.descendant(
              of: find.byKey(const Key('reminderPreview')),
              matching: find.byType(RichText),
            ),
          )
          .map((t) => t.text.toPlainText())
          .join('\n');
      expect(preview(), contains('Assalam o Alaikum Imran bhai,'));
      expect(
        preview(),
        contains('Your balance at Ali General Store is Rs 3,450.'),
      );
      expect(preview(), contains('Pay by JazzCash, or at the shop.'));
      expect(preview(), contains('Statement attached (PDF).'));

      // Weekly "remind me to collect" is stored as a repeating reminder.
      await Harness.tapAndSettle(
        tester,
        find.byKey(const Key('remindCollectSwitch')),
      );
      final rows = await h.run(tester, () => h.db.select(h.db.reminders).get());
      expect(rows, hasLength(1));
      expect(rows.single.type, ReminderType.collect);
      expect(rows.single.repeat, ReminderRepeat.weekly);
      expect(rows.single.partyId, imran);
      expect(rows.single.dueAt.weekday, DateTime.saturday);
      final on = tester.widget<SwitchListTile>(
        find.byKey(const Key('remindCollectSwitch')),
      );
      expect(on.value, isTrue);

      // SMS: the message without the attachment line.
      await Harness.tapAndSettle(tester, find.byKey(const Key('reminderSms')));
      expect(share.sent.last.$1, 'sms');
      expect(share.sent.last.$3, '+923014455812');
      expect(share.sent.last.$4, isNot(contains('Statement attached')));
      expect(share.sent.last.$4, endsWith('Sent with Galla'));

      // WhatsApp with the PDF of the last 30 days.
      await Harness.tapAndSettle(
        tester,
        find.byKey(const Key('reminderWhatsApp')),
      );
      await Harness.settle(tester, rounds: 10);
      expect(share.sent.last.$1, 'whatsapp');
      expect(share.sent.last.$2, endsWith('.pdf'));
      expect(share.sent.last.$4, contains('Statement attached (PDF).'));

      // Without the PDF: text straight into the chat.
      await Harness.tapAndSettle(
        tester,
        find.byKey(const Key('attachPdfSwitch')),
      );
      await Harness.tapAndSettle(
        tester,
        find.byKey(const Key('reminderWhatsApp')),
      );
      expect(share.sent.last.$1, 'whatsappText');
      expect(share.sent.last.$4, isNot(contains('Statement attached')));
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );
}
