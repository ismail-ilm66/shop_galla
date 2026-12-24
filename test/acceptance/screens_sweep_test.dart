import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/app/prefs.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/entry_draft.dart';
import 'package:shop_galla/data/repositories/product_repository.dart';
import 'package:shop_galla/data/repositories/settings_repository.dart';
import 'package:shop_galla/features/khata/presentation/khata_screen.dart';
import 'package:shop_galla/features/onboarding/presentation/steps/customer_step.dart';
import 'package:shop_galla/features/security/application/app_lock.dart';
import 'package:shop_galla/features/security/data/device_auth.dart';
import 'package:shop_galla/features/security/data/pin_hasher.dart';
import 'package:shop_galla/shared/widgets/buttons.dart';

import '../features/app_lock_test.dart' show FakeDeviceAuth;

import '../helpers/harness.dart';

/// Brief §14 safeguards, on a small phone (360 × 640) at the largest
/// system font: every screen that opens from a path, in English, Urdu
/// (RTL), Hindi and Bangla, with long names and big amounts, must lay out
/// without overflow or errors; and Back from each one returns to where it
/// was opened, never leaving the app.
Future<List<String>> seed(WidgetTester tester, Harness h) => h.run(
  tester,
  () async {
    final when = DateTime(2026, 12, 20, 18, 30);
    final customer = await h.shop.addParty(
      businessId: h.businessId,
      kind: PartyKind.customer,
      name: 'Muhammad Abdul Rehman Qureshi Traders & Sons',
      phone: '+923001234567',
      creditLimit: 9999999900,
      openingBalance: 123456789,
      openingDate: DateTime(2026, 1, 1),
    );
    final supplier = await h.shop.addParty(
      businessId: h.businessId,
      kind: PartyKind.supplier,
      name: 'Ayan Marketing Wholesale Distributors (Gawalmandi)',
      phone: '+923345004004',
    );
    final gave = await h.ledger.addEntry(
      EntryDraft(
        businessId: h.businessId,
        partyId: customer,
        kind: EntryKind.gave,
        amount: 987654321,
        date: when,
        note: 'Cheeni 50 kg, atta 2 bori, ghee 16 litre, chawal basmati 25 kg',
        dueDate: DateTime(2026, 12, 31),
      ),
    );
    await h.ledger.addEntry(
      EntryDraft(
        businessId: h.businessId,
        partyId: supplier,
        kind: EntryKind.bought,
        amount: 3678200,
        date: when,
        billNo: '26139',
      ),
    );
    final gone = await h.ledger.addEntry(
      EntryDraft(
        businessId: h.businessId,
        partyId: customer,
        kind: EntryKind.got,
        amount: 50000,
        date: when,
      ),
    );
    await h.ledger.deleteEntry(gone);
    final bank = await h.shop.addAccount(
      businessId: h.businessId,
      type: AccountType.bank,
      name: 'Meezan Bank Business Current Account',
      bankName: 'Meezan Bank',
      last4: '4821',
      openingBalance: 4500000000,
    );
    final product = await ProductRepository(h.db).add(
      h.businessId,
      const ProductDraft(
        name: 'Sunrise Canola Cooking Oil Pouch Family Pack',
        size: '4.5 L',
        unitPrice: 298275,
        stock: 3000,
        lowStockAt: 5000,
      ),
    );
    return [
      Routes.reminders,
      Routes.profit,
      Routes.billsToComplete,
      Routes.bill(partyId: customer),
      Routes.products,
      Routes.lowStockProducts,
      Routes.newProduct,
      Routes.product(product),
      Routes.voiceSettings,
      Routes.businessProfile,
      Routes.paymentQr,
      Routes.languageSettings,
      Routes.appLockSettings,
      Routes.backupSettings,
      Routes.importData,
      Routes.party(customer),
      Routes.party(supplier),
      Routes.addParty(PartyKind.customer),
      Routes.addParty(PartyKind.supplier),
      Routes.quickEntry(PartyKind.customer),
      Routes.editParty(customer),
      Routes.addEntry(customer, EntryKind.gave),
      Routes.addEntry(supplier, EntryKind.paid),
      Routes.editEntry(gave),
      Routes.entryHistory(gave),
      Routes.statement(customer),
      Routes.paymentReminder(customer),
      Routes.trash,
      Routes.accounts,
      Routes.addAccount,
      Routes.account(bank),
      Routes.moveMoney(),
      Routes.cashEntry(EntryKind.cashIn),
      Routes.cashEntry(EntryKind.expense),
    ];
  },
);

Future<void> frames(WidgetTester tester) async {
  await Harness.settle(tester, rounds: 3);
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> smallPhone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(720, 1280);
  tester.view.devicePixelRatio = 2;
  // The phone's largest font; Galla clamps text at 1.3×.
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// The app's own fonts (and Material icons) instead of the test font,
/// whose square glyphs are about twice as wide as Inter's.
Future<void> loadFonts() async {
  final families = <String, List<String>>{
    'Inter': ['Regular', 'Medium', 'SemiBold', 'Bold'],
    'SpaceGrotesk': ['Medium', 'SemiBold', 'Bold'],
    'NotoSansArabic': ['Regular', 'Bold'],
    'NotoNastaliqUrdu': ['Regular', 'Bold'],
    'NotoSansDevanagari': ['Regular', 'Bold'],
    'NotoSansBengali': ['Regular', 'Bold'],
  };
  for (final MapEntry(key: family, value: weights) in families.entries) {
    final loader = FontLoader(family);
    for (final w in weights) {
      loader.addFont(rootBundle.load('assets/fonts/$family-$w.ttf'));
    }
    await loader.load();
  }
  final icons = File(
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/'
    'material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) {
    final bytes = icons.readAsBytesSync();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

void main() {
  setUpAll(loadFonts);

  for (final lang in ['en', 'ur', 'hi', 'bn']) {
    testWidgets('$lang: every screen, small phone, largest font', (
      tester,
    ) async {
      await smallPhone(tester);
      final h = await Harness.pumpNew(tester);
      h.prefs[PrefKeys.language] = lang;
      await h.run(
        tester,
        () => SettingsRepository(h.db).set(PrefKeys.language, lang),
      );
      final routes = await seed(tester, h);
      final problems = <String>[];
      var at = 'home';
      final original = FlutterError.onError;
      FlutterError.onError = (d) {
        problems.add('$at: ${d.exceptionAsString().split('\n').first}');
        // SWEEP_DUMP=1 flutter test test/acceptance: the full reports.
        if (Platform.environment['SWEEP_DUMP'] != null) {
          FlutterError.dumpErrorToConsole(d, forceReport: true);
        }
      };
      try {
        await h.start(tester);
        await frames(tester);
        final router = GoRouter.of(tester.element(find.byType(KhataScreen)));
        for (final tab in [Routes.cashBook, Routes.reports, Routes.more]) {
          at = tab;
          router.go(tab);
          await frames(tester);
          await scrollAll(tester);
        }
        router.go(Routes.khata);
        await frames(tester);
        for (final r in routes) {
          at = r;
          unawaited(router.push(r));
          await frames(tester);
          await scrollAll(tester);
          router.pop();
          await frames(tester);
        }
      } finally {
        FlutterError.onError = original;
      }
      expect(problems, isEmpty, reason: problems.join('\n'));
      final home = tester.element(find.byType(KhataScreen));
      expect(Localizations.localeOf(home).languageCode, lang);
      expect(
        Directionality.of(home),
        lang == 'ur' ? TextDirection.rtl : TextDirection.ltr,
      );
      await h.dispose(tester);
    });
  }

  for (final lang in ['en', 'ur', 'hi', 'bn']) {
    testWidgets('$lang: onboarding and the lock screen, largest font', (
      tester,
    ) async {
      await smallPhone(tester);
      final problems = <String>[];
      var at = 'welcome';
      final original = FlutterError.onError;
      FlutterError.onError = (d) =>
          problems.add('$at: ${d.exceptionAsString().split('\n').first}');
      try {
        final h = await Harness.pumpNew(tester, onboarded: false);
        h.prefs[PrefKeys.language] = lang;
        await h.run(
          tester,
          () => SettingsRepository(h.db).set(PrefKeys.language, lang),
        );
        await h.start(tester);
        for (final step in ['language', 'shop', 'secure', 'customer']) {
          await scrollAll(tester);
          await tester.tap(find.byType(BigButton).last);
          await frames(tester);
          at = step;
        }
        expect(find.byType(CustomerStep), findsOneWidget);
        await scrollAll(tester);
        await h.dispose(tester);

        at = 'lock';
        AppLock.rounds = 1000;
        final l = await Harness.pumpNew(tester);
        await l.run(tester, () async {
          final pin = await PinHasher.hash('2580', rounds: 1000);
          for (final MapEntry(:key, :value) in {
            PrefKeys.language: lang,
            PrefKeys.lockPin: pin,
            PrefKeys.lockBiometric: 'true',
          }.entries) {
            l.prefs[key] = value;
            await SettingsRepository(l.db).set(key, value);
          }
        });
        l.overrides.add(
          deviceAuthProvider.overrideWithValue(
            FakeDeviceAuth(kind: BiometricKind.fingerprint, ok: false),
          ),
        );
        await l.start(tester);
        await frames(tester);
        expect(find.byKey(const Key('lockScreen')), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        await l.dispose(tester);
      } finally {
        FlutterError.onError = original;
      }
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  }

  testWidgets('Back from every inner screen returns; never leaves the app', (
    tester,
  ) async {
    await smallPhone(tester);
    final exits = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') exits.add('pop');
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final h = await Harness.pumpNew(tester);
    final routes = await seed(tester, h);
    await h.start(tester);
    final router = GoRouter.of(tester.element(find.byType(KhataScreen)));
    final stuck = <String>[];
    for (final r in routes) {
      unawaited(router.push(r));
      await frames(tester);
      await tester.binding.handlePopRoute();
      await frames(tester);
      // A dialog on Back (e.g. a form that started filled) is fine to
      // close; the screen must still go with one more Back.
      if (find.byType(KhataScreen).hitTestable().evaluate().isEmpty) {
        await tester.binding.handlePopRoute();
        await frames(tester);
      }
      if (find.byType(KhataScreen).hitTestable().evaluate().isEmpty) {
        stuck.add('$r → ${router.state.uri}');
        router.go(Routes.khata);
        await frames(tester);
      }
    }
    expect(stuck, isEmpty, reason: stuck.join('\n'));
    expect(exits, isEmpty);
    await h.dispose(tester);
  });
}

/// Scrolls the main list to its end, so rows built late are laid out too.
Future<void> scrollAll(WidgetTester tester) async {
  final lists = find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );
  if (lists.evaluate().isEmpty) return;
  final position = tester.state<ScrollableState>(lists.first).position;
  for (var i = 0; i < 6 && position.pixels < position.maxScrollExtent; i++) {
    position.jumpTo(
      (position.pixels + 600).clamp(0, position.maxScrollExtent).toDouble(),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}
