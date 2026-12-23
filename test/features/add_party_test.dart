import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/features/parties/presentation/add_party_screen.dart';

import '../helpers/harness.dart';

void main() {
  testWidgets('add customer with old balance, limit and tag', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final h = await Harness.pumpNew(tester);
    await h.start(tester);
    await tester.tap(find.byTooltip('Add customer'));
    await tester.pumpAndSettle();
    expect(find.byType(AddPartyScreen), findsOneWidget);

    await tester.enterText(find.byKey(const Key('partyName')), 'Hamza Khan');
    await tester.enterText(find.byKey(const Key('partyPhone')), '0312 6690451');
    await tester.enterText(find.byType(TextField).at(2), '2150');
    await tester.pumpAndSettle();
    await tester.tap(find.text('5,000'));
    await tester.pump();
    await tester.ensureVisible(find.text('Late payer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Late payer'));
    await tester.pump();

    // Back with a typed name asks first.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('savePartyButton')));
    await tester.pumpAndSettle();

    final p = (await h.run(
      tester,
      () => h.db.select(h.db.parties).get(),
    )).single;
    expect(p.name, 'Hamza Khan');
    expect(p.phone, '+923126690451');
    expect(p.balance, 215000);
    expect(p.creditLimit, 500000);
    expect(p.tag, PartyTag.latePayer);
    expect(p.kind, PartyKind.customer);
    // Lands on the ledger route.
    final router = GoRouter.of(tester.element(find.byType(Scaffold).last));
    expect(router.state.matchedLocation, '/party/${p.id}');
    await h.dispose(tester);
  });
}
