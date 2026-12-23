import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/features/khata/presentation/khata_screen.dart';

import '../helpers/harness.dart';

void main() {
  testWidgets('onboarding: steps, back, skip, first customer', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final h = await Harness.pumpNew(tester, onboarded: false);
    await h.start(tester);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Choose your language'), findsOneWidget);

    // Back on step 2 returns to Welcome, not out of the app.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Get started'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('About your shop'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Ali General Store');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Keep your khata safe'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Add your first customer'), findsOneWidget);

    await tester.tap(find.text('Type a name'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Imran Butt');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.byType(KhataScreen), findsOneWidget);

    final biz = await h.run(tester, () => h.db.select(h.db.businesses).get());
    expect(biz.single.name, 'Ali General Store');
    final parties = await h.run(tester, () => h.db.select(h.db.parties).get());
    expect(parties.single.name, 'Imran Butt');
    final cash = await h.run(tester, () => h.db.select(h.db.accounts).get());
    expect(cash, hasLength(1));
    await h.dispose(tester);
  });
}
