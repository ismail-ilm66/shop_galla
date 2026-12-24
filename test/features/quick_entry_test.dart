import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/features/entries/presentation/quick_entry_screen.dart';
import 'package:shop_galla/features/entries/presentation/success_screen.dart';
import 'package:shop_galla/features/khata/presentation/khata_screen.dart';
import 'package:shop_galla/shared/widgets/calc_keypad.dart';

import '../helpers/harness.dart';

Future<void> keys(WidgetTester tester, String seq) async {
  for (final k in seq.split(' ')) {
    await tester.tap(
      find.descendant(of: find.byType(CalcKeypad), matching: find.text(k)),
    );
    await tester.pump();
  }
}

Future<(Harness, int)> openQuick(WidgetTester tester, {String? phone}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final h = await Harness.pumpNew(tester);
  final id = await h.run(
    tester,
    () => h.shop.addParty(
      businessId: h.businessId,
      kind: PartyKind.customer,
      name: 'Imran Butt',
      phone: phone,
      openingBalance: 225000,
    ),
  );
  await h.start(tester);
  await tester.tap(find.byKey(const Key('quickEntryButton')));
  await tester.pumpAndSettle();
  expect(find.byType(QuickEntryScreen), findsOneWidget);
  return (h, id);
}

Future<List<Entry>> entries(WidgetTester tester, Harness h) => h.run(
  tester,
  () => (h.db.select(
    h.db.entries,
  )..where((e) => e.kind.isNotValue('opening'))).get(),
);

void main() {
  testWidgets('3 taps: amount, name, You gave → success → Home updates', (
    tester,
  ) async {
    final (h, id) = await openQuick(tester, phone: '+923014455812');
    await keys(tester, '1 2 00');
    await tester.tap(find.byKey(ValueKey('quickParty$id')));
    await tester.pump();
    expect(find.text('to Imran Butt'), findsOneWidget);
    expect(find.text('Rs 1,200 · udhaar'), findsOneWidget);
    await Harness.tapAndSettle(tester, find.byKey(const Key('quickOutButton')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(SuccessScreen), findsOneWidget);
    expect(find.text('Udhaar saved'), findsOneWidget);
    expect(find.text("Rs 1,200 written in Imran Butt's khata"), findsOneWidget);
    expect(find.byKey(const Key('sendSlipButton')), findsOneWidget);

    // Back = Done: straight to Home, the form does not come back.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(QuickEntryScreen), findsNothing);
    expect(find.byType(KhataScreen), findsOneWidget);
    expect(find.text('Rs 3,450'), findsWidgets);
    final saved = await entries(tester, h);
    expect(saved.single.source, EntrySource.quick);
    expect(saved.single.amount, 120000);
    await tester.pump(const Duration(seconds: 6));
    await h.dispose(tester);
  });

  testWidgets('success closes by itself; Undo removes the entry', (
    tester,
  ) async {
    final (h, id) = await openQuick(tester);
    await keys(tester, '5 00');
    await tester.tap(find.byKey(ValueKey('quickParty$id')));
    await Harness.tapAndSettle(tester, find.byKey(const Key('quickInButton')));
    expect(find.text('Payment received!'), findsOneWidget);
    expect(find.text('Added to'), findsOneWidget);
    expect(find.byKey(const Key('sendSlipButton')), findsNothing);
    await tester.pump(SuccessScreen.autoClose);
    await tester.pumpAndSettle();
    expect(find.byType(SuccessScreen), findsNothing);
    expect(find.text('✓ Rs 500 saved'), findsOneWidget);
    // A plain tap: the snackbar's own animations must stay on the test clock.
    await tester.tap(find.text('Undo'));
    await Harness.settle(tester);
    expect(await entries(tester, h), isEmpty);
    final cash = await h.run(tester, () => h.shop.cashAccount(h.businessId));
    expect(cash.balance, 0);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Entry removed'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await h.dispose(tester);
  });

  testWidgets('the Undo snackbar goes away by itself', (tester) async {
    final (h, id) = await openQuick(tester);
    await keys(tester, '5 00');
    await tester.tap(find.byKey(ValueKey('quickParty$id')));
    await Harness.tapAndSettle(tester, find.byKey(const Key('quickInButton')));
    await tester.pump(SuccessScreen.autoClose);
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
    expect(
      find.byKey(const Key('quickEntryButton')).hitTestable(),
      findsOneWidget,
    );
    await h.dispose(tester);
  });

  testWidgets('second quick entry within 10 s gets a toast, not the screen', (
    tester,
  ) async {
    final (h, id) = await openQuick(tester);
    await keys(tester, '1 00');
    await tester.tap(find.byKey(ValueKey('quickParty$id')));
    await Harness.tapAndSettle(tester, find.byKey(const Key('quickOutButton')));
    expect(find.byType(SuccessScreen), findsOneWidget);
    await tester.tap(find.byKey(const Key('addAnotherButton')));
    await tester.pumpAndSettle();
    expect(find.byType(QuickEntryScreen), findsOneWidget);
    await keys(tester, '2 00');
    await tester.tap(find.byKey(ValueKey('quickParty$id')));
    await Harness.tapAndSettle(tester, find.byKey(const Key('quickOutButton')));
    expect(find.byType(SuccessScreen), findsNothing);
    expect(find.byType(QuickEntryScreen), findsOneWidget);
    expect(find.text('✓ Rs 200 saved'), findsOneWidget);
    expect(await entries(tester, h), hasLength(2));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await h.dispose(tester);
  });

  testWidgets('needs an amount and a name', (tester) async {
    final (h, _) = await openQuick(tester);
    await tester.tap(find.byKey(const Key('quickOutButton')));
    await tester.pump();
    expect(find.text('Enter an amount'), findsOneWidget);
    await keys(tester, '5');
    await Harness.tapAndSettle(tester, find.byKey(const Key('quickOutButton')));
    expect(find.text('Tap a name first'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await h.dispose(tester);
  });
}
