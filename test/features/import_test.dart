import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/core/platform/contact_picker.dart';
import 'package:shop_galla/features/import_data/application/importer.dart';
import 'package:shop_galla/features/import_data/presentation/import_screen.dart';

import '../helpers/harness.dart';

class FakeContactPicker extends ContactPicker {
  FakeContactPicker(this.queue);

  final List<PickedContact> queue;

  @override
  Future<PickedContact?> pick() async =>
      queue.isEmpty ? null : queue.removeAt(0);
}

Future<void> waitFor(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 60 && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
  }
}

void main() {
  testWidgets('import: contacts and a CSV, duplicates skipped, kind switch', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final h = await Harness.pumpNew(tester);
    await h.run(
      tester,
      () => h.shop.addParty(
        businessId: h.businessId,
        kind: PartyKind.customer,
        name: 'Imran Butt',
        phone: '+923001234567',
      ),
    );
    const csv =
        'Name,Phone,Balance,Type\n'
        'Imran,0300 1234567,100,\n'
        'Sana Bakery,0321 7654321,"1,200",\n'
        'Ayan Marketing,,"12,000",supplier\n'
        ',,5,\n';
    h.overrides
      ..add(
        contactPickerProvider.overrideWithValue(
          FakeContactPicker([(name: 'Bilal Khan', phone: '0333 1112223')]),
        ),
      )
      ..add(
        importFilePickerProvider.overrideWithValue(
          () async => (name: 'khata.csv', bytes: utf8.encode(csv)),
        ),
      );
    await h.start(tester);
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    unawaited(router.push(Routes.importData));
    await tester.pumpAndSettle();
    expect(find.byType(ImportScreen), findsOneWidget);

    await tester.tap(find.byKey(const Key('importPickContact')));
    await Harness.settle(tester);
    expect(find.text('Bilal Khan'), findsOneWidget);
    await tester.tap(find.byKey(const Key('importChooseFile')));
    await waitFor(tester, () => find.text('Sana Bakery').evaluate().isNotEmpty);
    await tester.pumpAndSettle();
    expect(find.text('1 row without a name was skipped'), findsOneWidget);
    expect(find.textContaining('Already in Galla'), findsOneWidget);
    expect(find.text('TO ADD · 3'), findsOneWidget);
    expect(find.text('Add 3'), findsOneWidget);

    // Rows without a type follow the switch; Ayan stays a supplier.
    await tester.tap(find.text('Suppliers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Customers'));
    await tester.pumpAndSettle();

    await Harness.tapAndSettle(tester, find.byKey(const Key('importAdd')));
    await tester.pumpAndSettle();
    expect(find.byType(ImportScreen), findsNothing);
    expect(find.text('3 added to your khata'), findsOneWidget);
    final parties = await h.run(tester, () => h.db.select(h.db.parties).get());
    final byName = {for (final p in parties) p.name: p};
    expect(
      byName.keys,
      containsAll(['Bilal Khan', 'Sana Bakery', 'Ayan Marketing']),
    );
    expect(byName, isNot(contains('Imran')));
    expect(byName['Sana Bakery']!.balance, 120000);
    expect(byName['Sana Bakery']!.kind, PartyKind.customer);
    expect(byName['Ayan Marketing']!.kind, PartyKind.supplier);
    expect(byName['Bilal Khan']!.phone, '+923331112223');
    await tester.pump(const Duration(seconds: 3));
    await h.dispose(tester);
  });

  testWidgets('a file that isn\'t a table says so', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final h = await Harness.pumpNew(tester);
    h.overrides.add(
      importFilePickerProvider.overrideWithValue(
        () async => (name: 'photo.xlsx', bytes: [1, 2, 3]),
      ),
    );
    await h.start(tester);
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    unawaited(router.push(Routes.importData));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('importChooseFile')));
    await waitFor(
      tester,
      () =>
          find.textContaining("Couldn't read this file").evaluate().isNotEmpty,
    );
    expect(find.textContaining("Couldn't read this file"), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await h.dispose(tester);
  });
}
