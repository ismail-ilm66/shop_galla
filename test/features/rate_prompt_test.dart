import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/app/prefs.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/entry_draft.dart';
import 'package:shop_galla/features/entries/presentation/success_screen.dart';
import 'package:shop_galla/features/settings/application/rate_prompt.dart';

import '../helpers/harness.dart';
import 'quick_entry_test.dart' show keys;

void main() {
  test('rules: 7 days, 20 entries, once in 60 days', () {
    final now = DateTime(2026, 12, 24);
    bool ask({int days = 10, int entries = 25, int? askedDaysAgo}) =>
        shouldAskForReview(
          firstOpen: now.subtract(Duration(days: days)),
          entries: entries,
          lastAsked: askedDaysAgo == null
              ? null
              : now.subtract(Duration(days: askedDaysAgo)),
          now: now,
        );
    expect(ask(), isTrue);
    expect(ask(days: 6), isFalse);
    expect(ask(entries: 19), isFalse);
    expect(ask(askedDaysAgo: 59), isFalse);
    expect(ask(askedDaysAgo: 60), isTrue);
    expect(
      shouldAskForReview(
        firstOpen: null,
        entries: 99,
        lastAsked: null,
        now: now,
      ),
      isFalse,
    );
  });

  Future<(Harness, int, List<int>)> open(
    WidgetTester tester, {
    required int usedDays,
  }) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final h = await Harness.pumpNew(tester);
    final asked = <int>[];
    final id = await h.run(tester, () async {
      final first = DateTime.now().subtract(Duration(days: usedDays));
      h.prefs[PrefKeys.firstOpenAt] = '${first.millisecondsSinceEpoch}';
      await h.db
          .into(h.db.settings)
          .insert(
            SettingsCompanion.insert(
              key: PrefKeys.firstOpenAt,
              value: '${first.millisecondsSinceEpoch}',
            ),
          );
      final other = await h.shop.addParty(
        businessId: h.businessId,
        kind: PartyKind.customer,
        name: 'Sana Bakery',
      );
      for (var i = 0; i < 20; i++) {
        await h.ledger.addEntry(
          EntryDraft(
            businessId: h.businessId,
            partyId: other,
            kind: EntryKind.gave,
            amount: 10000,
            date: DateTime(2026, 12, 1),
          ),
        );
      }
      return h.shop.addParty(
        businessId: h.businessId,
        kind: PartyKind.customer,
        name: 'Imran Butt',
        openingBalance: 225000,
      );
    });
    h.overrides.add(
      reviewRequesterProvider.overrideWithValue(() async => asked.add(1)),
    );
    await h.start(tester);
    await tester.tap(find.byKey(const Key('quickEntryButton')));
    await tester.pumpAndSettle();
    return (h, id, asked);
  }

  Future<void> clearImran(WidgetTester tester, int id) async {
    await keys(tester, '2 2 5 0');
    await tester.tap(find.byKey(ValueKey('quickParty$id')));
    await Harness.tapAndSettle(tester, find.byKey(const Key('quickInButton')));
    expect(find.byType(SuccessScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await Harness.settle(tester);
  }

  testWidgets('a khata becomes clear: Play review asked once', (tester) async {
    final (h, id, asked) = await open(tester, usedDays: 10);
    await clearImran(tester, id);
    expect(asked, [1]);
    final rows = await h.run(tester, () => h.db.select(h.db.settings).get());
    expect(rows.any((r) => r.key == PrefKeys.reviewAskedAt), isTrue);
    await tester.pump(SuccessScreen.autoClose);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 6));
    await h.dispose(tester);
  });

  testWidgets('not before 7 days of use', (tester) async {
    final (h, id, asked) = await open(tester, usedDays: 3);
    await clearImran(tester, id);
    expect(asked, isEmpty);
    await tester.pump(SuccessScreen.autoClose);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 6));
    await h.dispose(tester);
  });
}
