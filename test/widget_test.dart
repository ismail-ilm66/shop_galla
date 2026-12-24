import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/features/khata/presentation/khata_screen.dart';
import 'package:shop_galla/features/splash/splash_screen.dart';

import 'helpers/harness.dart';

void main() {
  testWidgets('splash shows SWTNOA, then onboarding on first launch', (
    tester,
  ) async {
    final h = await Harness.pumpNew(tester, onboarded: false);
    await tester.pumpWidget(h.app());
    await tester.pump();
    expect(find.text('SWTNOA'), findsOneWidget);
    expect(find.byType(SplashScreen), findsOneWidget);
    // Centred on screen (a shrink-wrapped column once sat at the left).
    final screenMid =
        tester.view.physicalSize.width / tester.view.devicePixelRatio / 2;
    expect(tester.getCenter(find.text('SWTNOA')).dx, closeTo(screenMid, 1));
    expect(tester.getCenter(find.text('Shop Galla')).dx, closeTo(screenMid, 1));
    await tester.pump(SplashScreen.duration);
    await tester.pumpAndSettle();
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(KhataScreen), findsNothing);
    await h.dispose(tester);
  });

  testWidgets('back: other tab → Khata; Khata asks before exit', (
    tester,
  ) async {
    final h = await Harness.pumpNew(tester);
    await h.start(tester);
    expect(find.byType(KhataScreen), findsOneWidget);
    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    expect(find.byType(KhataScreen), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(KhataScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Press back again to exit'), findsOneWidget);
    await h.dispose(tester);
  });
}
