import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/app/galla_app.dart';
import 'package:shop_galla/app/prefs.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/entry_draft.dart';
import 'package:shop_galla/features/security/application/app_lock.dart';
import 'package:shop_galla/features/security/data/device_auth.dart';
import 'package:shop_galla/features/security/data/pin_hasher.dart';

import '../helpers/harness.dart';

/// No fingerprint unless [kind] is given; [ok] answers every prompt.
class FakeDeviceAuth implements DeviceAuth {
  FakeDeviceAuth({this.kind, this.ok = true});

  final BiometricKind? kind;
  bool ok;
  final asked = <bool>[];

  @override
  Future<BiometricKind?> biometrics() async => kind;

  @override
  Future<bool> authenticate(
    String reason, {
    required bool biometricOnly,
  }) async {
    asked.add(biometricOnly);
    return ok;
  }
}

const _rounds = 500;

/// Starts the app; with [pin], App lock is already on (a cold start).
Future<Harness> start(
  WidgetTester tester, {
  String? pin,
  FakeDeviceAuth? device,
  bool party = false,
}) async {
  AppLock.rounds = _rounds;
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final h = await Harness.pumpNew(tester);
  await h.run(tester, () async {
    final extra = <String, String>{
      if (pin != null)
        PrefKeys.lockPin: await PinHasher.hash(pin, rounds: _rounds),
      if (device?.kind != null) PrefKeys.lockBiometric: 'true',
    };
    h.prefs.addAll(extra);
    for (final e in extra.entries) {
      await h.db
          .into(h.db.settings)
          .insert(SettingsCompanion.insert(key: e.key, value: e.value));
    }
    if (party) {
      final id = await h.shop.addParty(
        businessId: h.businessId,
        kind: PartyKind.customer,
        name: 'Imran Butt',
      );
      await h.ledger.addEntry(
        EntryDraft(
          businessId: h.businessId,
          partyId: id,
          kind: EntryKind.gave,
          amount: 50000,
          note: 'Atta 10kg',
          date: DateTime(2026, 12, 20, 18, 42),
        ),
      );
    }
  });
  h.overrides.add(
    deviceAuthProvider.overrideWithValue(device ?? FakeDeviceAuth()),
  );
  await h.start(tester);
  return h;
}

ProviderContainer container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(GallaApp)));

/// Types [pin] on the visible pad; the last digit runs the real hash check.
Future<void> enterPin(WidgetTester tester, String pin) async {
  for (var i = 0; i < pin.length - 1; i++) {
    await tester.tap(find.byKey(ValueKey('pin${pin[i]}')).last);
    await tester.pump();
  }
  await Harness.tapAndSettle(
    tester,
    find.byKey(ValueKey('pin${pin[pin.length - 1]}')).last,
  );
  // Until the pad has cleared (checked) or gone (unlocked / closed).
  bool filled() => find
      .descendant(
        of: find.byKey(const Key('pinDots')),
        matching: find.byType(Container),
      )
      .evaluate()
      .any(
        (e) =>
            ((e.widget as Container).decoration! as BoxDecoration).color !=
            Colors.transparent,
      );
  for (var i = 0; i < 60 && filled(); i++) {
    await Harness.settle(tester, rounds: 1);
    await tester.pump(const Duration(milliseconds: 100));
  }
  await Harness.settle(tester);
  await tester.pumpAndSettle();
}

Future<void> push(WidgetTester tester, String route) async {
  final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
  unawaited(router.push(route));
  await tester.pumpAndSettle();
}

void main() {
  test('PINs are stored hashed and checked', () async {
    final stored = await PinHasher.hash('1234', rounds: _rounds);
    expect(stored, isNot(contains('1234')));
    expect(stored.split(':'), hasLength(3));
    expect(await PinHasher.verify('1234', stored), isTrue);
    expect(await PinHasher.verify('4321', stored), isFalse);
    // Same PIN, new salt.
    expect(await PinHasher.hash('1234', rounds: _rounds), isNot(stored));
  });

  testWidgets('More: turn on, lock after time away, wrong then right PIN', (
    tester,
  ) async {
    final h = await start(tester);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lockScreen')), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('moreLockSwitch')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('moreLockSwitch')));
    await tester.pumpAndSettle();
    expect(find.text('Set a 4-digit PIN'), findsOneWidget);
    await enterPin(tester, '1234');
    expect(find.text('Enter the PIN again'), findsOneWidget);
    // A different second PIN starts again.
    await enterPin(tester, '1235');
    expect(find.text("The PINs don't match. Start again."), findsOneWidget);
    expect(find.text('Set a 4-digit PIN'), findsOneWidget);
    await enterPin(tester, '1234');
    await enterPin(tester, '1234');
    expect(find.text('App lock is on'), findsOneWidget);
    final stored = (await h.run(
      tester,
      () => h.db.select(h.db.settings).get(),
    )).firstWhere((r) => r.key == PrefKeys.lockPin).value;
    expect(stored, isNot(contains('1234')));
    final c = container(tester);
    expect(c.read(appLockProvider).enabled, isTrue);
    expect(c.read(appLockProvider).locked, isFalse);

    // Away for 10 s: still open (locks after 30 s by default).
    final lock = c.read(appLockProvider.notifier);
    final t = DateTime(2026, 12, 24, 10);
    lock
      ..backgrounded(t)
      ..foregrounded(t.add(const Duration(seconds: 10)));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lockScreen')), findsNothing);

    lock
      ..backgrounded(t)
      ..foregrounded(t.add(const Duration(minutes: 1)));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lockScreen')), findsOneWidget);
    expect(find.text('Ali General Store'), findsWidgets);
    expect(find.text('Enter your 4-digit PIN'), findsOneWidget);
    // No fingerprint on this phone: no fingerprint key.
    expect(find.byKey(const Key('pinBiometric')), findsNothing);

    await enterPin(tester, '0000');
    expect(find.text('Wrong PIN. Try again.'), findsOneWidget);
    expect(find.byKey(const Key('lockScreen')), findsOneWidget);
    await enterPin(tester, '1234');
    expect(find.byKey(const Key('lockScreen')), findsNothing);
    // Lands back where it was.
    expect(find.byKey(const Key('moreLockSwitch')), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await h.dispose(tester);
  });

  testWidgets('cold start is locked; five wrong PINs pause entry', (
    tester,
  ) async {
    final h = await start(tester, pin: '2580');
    expect(find.byKey(const Key('lockScreen')), findsOneWidget);
    for (var i = 0; i < AppLock.freeTries; i++) {
      await enterPin(tester, '1111');
    }
    expect(find.textContaining('Too many tries'), findsOneWidget);
    // The right PIN does nothing while paused.
    await enterPin(tester, '2580');
    expect(find.byKey(const Key('lockScreen')), findsOneWidget);
    final c = container(tester);
    expect(c.read(appLockProvider).failures, AppLock.freeTries);
    expect(c.read(appLockProvider).pausedUntil, isNotNull);
    await tester.pumpWidget(const SizedBox());
    await h.dispose(tester);
  });

  testWidgets('fingerprint unlocks; Forgot PIN uses the phone lock', (
    tester,
  ) async {
    final device = FakeDeviceAuth(kind: BiometricKind.fingerprint);
    final h = await start(tester, pin: '2580', device: device);
    await Harness.settle(tester);
    // Offered straight away, and it worked.
    expect(device.asked, [true]);
    expect(find.byKey(const Key('lockScreen')), findsNothing);

    final c = container(tester);
    final lock = c.read(appLockProvider.notifier);
    final t = DateTime(2026, 12, 24, 10);
    device.ok = false;
    lock
      ..backgrounded(t)
      ..foregrounded(t.add(const Duration(minutes: 5)));
    await Harness.settle(tester);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lockScreen')), findsOneWidget);
    expect(find.byKey(const Key('pinBiometric')), findsOneWidget);

    device.ok = true;
    await Harness.tapAndSettle(tester, find.byKey(const Key('lockForgot')));
    await tester.pumpAndSettle();
    expect(device.asked.last, isFalse); // the phone's own screen lock
    expect(find.byKey(const Key('lockScreen')), findsNothing);
    expect(c.read(appLockProvider).enabled, isFalse);
    final rows = await h.run(tester, () => h.db.select(h.db.settings).get());
    expect(rows.where((r) => r.key == PrefKeys.lockPin), isEmpty);
    await tester.pump(const Duration(seconds: 5));
    await h.dispose(tester);
  });

  testWidgets('delete asks for the PIN; settings turn it off with the PIN', (
    tester,
  ) async {
    final h = await start(tester, pin: '2580', party: true);
    await enterPin(tester, '2580');
    expect(find.byKey(const Key('lockScreen')), findsNothing);

    final party = (await h.run(
      tester,
      () => h.db.select(h.db.parties).getSingle(),
    ));
    await push(tester, Routes.party(party.id));
    await tester.tap(find.text('Atta 10kg'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('deleteEntryAction')));
    await tester.pumpAndSettle();
    expect(
      find.text('Your PIN is needed to delete (App lock is on).'),
      findsOneWidget,
    );
    await Harness.tapAndSettle(
      tester,
      find.byKey(const Key('confirmDeleteEntry')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Enter your PIN to continue'), findsOneWidget);
    await enterPin(tester, '9999');
    expect(find.byKey(const Key('pinCheckMessage')), findsOneWidget);
    var entries = await h.run(tester, () => h.db.select(h.db.entries).get());
    expect(entries.where((e) => e.deletedAt == null), hasLength(1));
    await enterPin(tester, '2580');
    entries = await h.run(tester, () => h.db.select(h.db.entries).get());
    expect(entries.where((e) => e.deletedAt == null), isEmpty);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    await push(tester, Routes.appLockSettings);
    expect(find.byKey(const Key('lockFingerprint')), findsOneWidget);
    await tester.tap(find.byKey(const Key('lockAfter_0')));
    await Harness.settle(tester);
    expect(container(tester).read(appLockProvider).lockAfter, Duration.zero);
    await tester.tap(find.byKey(const Key('lockSwitch')));
    await tester.pumpAndSettle();
    await enterPin(tester, '2580');
    expect(container(tester).read(appLockProvider).enabled, isFalse);
    expect(find.byKey(const Key('lockFingerprint')), findsNothing);
    await h.dispose(tester);
  });
}
