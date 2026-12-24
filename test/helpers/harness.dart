import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/app/galla_app.dart';
import 'package:shop_galla/app/prefs.dart';
import 'package:shop_galla/app/providers.dart';
import 'package:shop_galla/core/notifications/notification_service.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/ledger_repository.dart';
import 'package:shop_galla/data/repositories/shop_repository.dart';
import 'package:shop_galla/features/splash/splash_screen.dart';

import 'fake_notifications.dart';

/// An in-memory Galla with an optional ready-made shop.
class Harness {
  Harness._(this.db, this.prefs);

  final AppDatabase db;
  final Map<String, String> prefs;
  late final ledger = LedgerRepository(db);
  late final shop = ShopRepository(db, ledger);
  int businessId = 0;

  /// Records phone alerts instead of scheduling them.
  final notifications = FakeNotifications();

  /// Extra provider overrides (fakes for platform services).
  final overrides = <Override>[];

  /// Call inside `tester.runAsync` (real async), or use [pumpNew].
  static Future<Harness> create({bool onboarded = true}) async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final h = Harness._(db, {});
    if (onboarded) {
      h.businessId = await h.shop.createBusiness(name: 'Ali General Store');
      h.prefs.addAll({
        PrefKeys.onboarded: 'true',
        PrefKeys.businessId: '${h.businessId}',
        PrefKeys.country: 'PK',
        PrefKeys.homeTipShown: 'true',
      });
      for (final e in h.prefs.entries) {
        await db
            .into(db.settings)
            .insert(SettingsCompanion.insert(key: e.key, value: e.value));
      }
    }
    return h;
  }

  Widget app() => ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      initialPrefsProvider.overrideWithValue(prefs),
      notificationServiceProvider.overrideWithValue(notifications),
      ...overrides,
    ],
    child: const GallaApp(),
  );

  /// Pumps the app past the splash.
  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(app());
    await tester.pump();
    await tester.pump(SplashScreen.duration);
    await tester.pumpAndSettle();
  }

  static Future<Harness> pumpNew(
    WidgetTester tester, {
    bool onboarded = true,
  }) async => (await tester.runAsync(() => create(onboarded: onboarded)))!;

  /// Runs real database work from a widget test.
  Future<T> run<T>(WidgetTester tester, Future<T> Function() body) async =>
      (await tester.runAsync(body)) as T;

  /// Lets chained real database work (save → read back → navigate) finish:
  /// alternates real-async waits with frames.
  static Future<void> settle(WidgetTester tester, {int rounds = 4}) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
  }

  /// Taps with real async so the handler's database work can run.
  static Future<void> tapAndSettle(WidgetTester tester, Finder f) async {
    await tester.runAsync(() async {
      await tester.tap(f);
      await Future<void>.delayed(const Duration(milliseconds: 60));
    });
    await settle(tester);
  }

  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  }
}
