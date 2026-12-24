import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/core/share/share_service.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/entry_draft.dart';
import 'package:shop_galla/features/statement/presentation/statement_screen.dart';

import '../helpers/fake_share.dart';
import '../helpers/harness.dart';

void main() {
  testWidgets(
    'ledger → Statement → preview, totals, WhatsApp PDF',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final h = await Harness.pumpNew(tester);
      final share = FakeShare();
      h.overrides.add(shareServiceProvider.overrideWithValue(share));
      final now = DateTime.now();
      final imran = await h.run(tester, () async {
        final id = await h.shop.addParty(
          businessId: h.businessId,
          kind: PartyKind.customer,
          name: 'Imran Butt',
          phone: '+923014455812',
          openingBalance: 350000,
          openingDate: DateTime(now.year, now.month - 4),
        );
        for (final (kind, amount, note) in [
          (EntryKind.gave, 140000, 'Rice 5kg, daal'),
          (EntryKind.got, 50000, 'Paid in shop'),
        ]) {
          await h.ledger.addEntry(
            EntryDraft(
              businessId: h.businessId,
              partyId: id,
              kind: kind,
              amount: amount,
              note: note,
              date: DateTime(now.year, now.month, 1, 10),
            ),
          );
        }
        return id;
      });
      await h.start(tester);
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      unawaited(router.push(Routes.party(imran)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Statement'));
      await Harness.settle(tester);
      await tester.pumpAndSettle();

      expect(find.byType(StatementScreen), findsOneWidget);
      expect(find.text('Imran Butt · 2 entries'), findsOneWidget);
      expect(find.text('Rice 5kg, daal'), findsOneWidget);
      expect(find.text('Paid in shop'), findsOneWidget);
      // Opening Rs 3,500 → +1,400 → −500 = Rs 4,400 due.
      expect(find.text('Rs 3,500'), findsOneWidget);
      expect(find.text('1,400 / 500'), findsOneWidget);
      expect(find.text('Rs 4,400'), findsOneWidget);
      expect(find.text('Page 1 of 1 · Made with Galla'), findsOneWidget);

      // Last 3 months still starts after the opening (4 months back).
      await tester.tap(find.text('Last 3 months'));
      await Harness.settle(tester);
      await tester.pumpAndSettle();
      expect(find.text('Imran Butt · 2 entries'), findsOneWidget);

      await Harness.tapAndSettle(
        tester,
        find.byKey(const Key('statementWhatsApp')),
      );
      await Harness.settle(tester, rounds: 10);
      expect(share.sent, hasLength(1));
      final (to, path, phone, text) = share.sent.single;
      expect(to, 'whatsapp');
      expect(phone, '+923014455812');
      expect(path, endsWith('.pdf'));
      expect(text, contains('Rs 4,400'));
      final pdf = share.files.values.single;
      expect(String.fromCharCodes(pdf.sublist(0, 5)), '%PDF-');
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );
}
