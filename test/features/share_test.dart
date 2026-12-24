import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/core/share/share_service.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/entry_draft.dart';
import 'package:shop_galla/features/share/presentation/share_entry_screen.dart';
import 'package:shop_galla/features/share/presentation/slip_card.dart';

import '../helpers/harness.dart';

/// Records what would leave the app.
class FakeShare extends ShareService {
  final sent = <(String, String, String?, String?)>[];
  final files = <String, Uint8List>{};
  bool whatsappInstalled = true;

  @override
  Future<String> writeFile(String name, Uint8List bytes) async {
    files[name] = bytes;
    return '/tmp/$name';
  }

  @override
  Future<bool> toWhatsApp({
    required String path,
    required String mime,
    String? e164,
    String? text,
  }) async {
    sent.add(('whatsapp', path, e164, text));
    return whatsappInstalled;
  }

  @override
  Future<void> toOtherApps({
    required String path,
    required String mime,
    String? text,
  }) async => sent.add(('other', path, null, text));

  @override
  Future<bool> sms({String? e164, required String text}) async {
    sent.add(('sms', '', e164, text));
    return true;
  }
}

void main() {
  testWidgets(
    'share entry: slip, WhatsApp direct with PNG, PDF, SMS',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final h = await Harness.pumpNew(tester);
      final share = FakeShare();
      h.overrides.add(shareServiceProvider.overrideWithValue(share));
      final entry = await h.run(tester, () async {
        final imran = await h.shop.addParty(
          businessId: h.businessId,
          kind: PartyKind.customer,
          name: 'Imran Butt',
          phone: '+923001234567',
          openingBalance: 225000,
          openingDate: DateTime(2026, 12, 1),
        );
        return h.ledger.addEntry(
          EntryDraft(
            businessId: h.businessId,
            partyId: imran,
            kind: EntryKind.gave,
            amount: 120000,
            note: 'Atta 10kg',
            date: DateTime(2026, 12, 20, 18, 42),
          ),
        );
      });
      await h.start(tester);
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      unawaited(router.push(Routes.shareEntry(entry)));
      await Harness.settle(tester);
      await tester.pumpAndSettle();

      expect(find.byType(ShareEntryScreen), findsOneWidget);
      expect(find.byType(SlipCard), findsOneWidget);
      expect(find.text('UDHAAR ENTRY'), findsOneWidget);
      expect(find.text('Imran Butt'), findsOneWidget);
      expect(find.text('Atta 10kg'), findsOneWidget);
      expect(find.text('Total due now'), findsOneWidget);
      expect(find.text('Rs 3,450'), findsOneWidget);
      expect(find.text('Made with Galla'), findsOneWidget);
      expect(find.text('WhatsApp Imran directly'), findsOneWidget);

      await Harness.tapAndSettle(
        tester,
        find.byKey(const Key('shareWhatsApp')),
      );
      await Harness.settle(tester, rounds: 8);
      expect(share.sent, hasLength(1));
      final (to, path, phone, text) = share.sent.single;
      expect(to, 'whatsapp');
      expect(phone, '+923001234567');
      expect(path, endsWith('.png'));
      expect(text, contains('Ali General Store'));
      final png = share.files.values.single;
      // A real PNG: signature 89 50 4E 47.
      expect(png.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);

      await Harness.tapAndSettle(tester, find.byKey(const Key('sharePdf')));
      await Harness.settle(tester, rounds: 10);
      final pdf = share.files.entries.firstWhere((e) => e.key.endsWith('.pdf'));
      expect(String.fromCharCodes(pdf.value.sublist(0, 5)), '%PDF-');
      expect(share.sent.last.$1, 'other');

      await Harness.tapAndSettle(tester, find.byKey(const Key('shareSms')));
      expect(share.sent.last.$1, 'sms');
      expect(share.sent.last.$4, contains('Rs 1,200'));
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 90)),
  );
}
