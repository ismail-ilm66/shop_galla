import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/domain/party_kind.dart';
import '../data/db/app_database.dart';
import '../data/repositories/ledger_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/shop_repository.dart';
import 'prefs.dart';

/// Test data for the speed checks (brief §4.1: a ledger with 5,000
/// entries). Only in debug and profile builds, and only when asked:
/// `flutter run --profile --dart-define=GALLA_SEED=5000`. Release builds
/// leave this out entirely.
abstract final class DevSeed {
  static const count = int.fromEnvironment('GALLA_SEED');
  static const _done = 'devSeeded';

  /// Seeds once, then returns the settings as they now are.
  static Future<Map<String, String>> runIfAsked(
    AppDatabase db,
    Map<String, String> prefs,
  ) async {
    if (kReleaseMode || count <= 0 || prefs[_done] != null) return prefs;
    final watch = Stopwatch()..start();
    final settings = SettingsRepository(db);
    final ledger = LedgerRepository(db);
    final shop = ShopRepository(db, ledger);
    var business = int.tryParse(prefs[PrefKeys.businessId] ?? '');
    if (business == null) {
      business = await shop.createBusiness(name: 'Seed Shop');
      await settings.set(PrefKeys.businessId, '$business');
      await settings.set(PrefKeys.country, 'PK');
      await settings.set(PrefKeys.currency, 'PKR');
      await settings.set(PrefKeys.onboarded, 'true');
      await settings.set(PrefKeys.firstUseAt, DateTime.now().toIso8601String());
    }
    await seed(db, shop, ledger, businessId: business, entries: count);
    await settings.set(_done, '$count');
    debugPrint(
      'Galla: seeded $count entries in ${watch.elapsedMilliseconds} ms',
    );
    return settings.all();
  }

  /// One customer with [entries] entries (newest today, oldest about two
  /// years back), plus 150 customers and 30 suppliers with a few each.
  static Future<void> seed(
    AppDatabase db,
    ShopRepository shop,
    LedgerRepository ledger, {
    required int businessId,
    required int entries,
  }) => db.transaction(() async {
    final rnd = Random(7);
    final now = DateTime.now();
    final big = await shop.addParty(
      businessId: businessId,
      kind: PartyKind.customer,
      name: 'Bashir General Store',
      phone: '+923001112233',
    );
    for (var i = 0; i < entries; i++) {
      await ledger.addEntry(
        EntryDraft(
          businessId: businessId,
          partyId: big,
          kind: i % 3 == 2 ? EntryKind.got : EntryKind.gave,
          amount: (rnd.nextInt(400) + 1) * 2500,
          date: now.subtract(Duration(minutes: i * 211)),
          note: i % 7 == 0 ? 'Sugar, atta, oil' : null,
        ),
      );
    }
    for (var p = 0; p < 180; p++) {
      final supplier = p >= 150;
      final id = await shop.addParty(
        businessId: businessId,
        kind: supplier ? PartyKind.supplier : PartyKind.customer,
        name: '${supplier ? 'Supplier' : 'Customer'} ${p + 1}',
        phone: '+92300${(2000000 + p).toString().padLeft(7, '0')}',
      );
      for (var i = 0, n = rnd.nextInt(10) + 1; i < n; i++) {
        await ledger.addEntry(
          EntryDraft(
            businessId: businessId,
            partyId: id,
            kind: i.isEven
                ? (supplier ? EntryKind.bought : EntryKind.gave)
                : (supplier ? EntryKind.paid : EntryKind.got),
            amount: (rnd.nextInt(200) + 1) * 5000,
            date: now.subtract(Duration(hours: rnd.nextInt(24 * 120))),
          ),
        );
      }
    }
  });
}
