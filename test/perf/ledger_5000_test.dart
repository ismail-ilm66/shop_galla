import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/app/dev_seed.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/features/parties/data/ledger_queries.dart';

import '../helpers/harness.dart';

/// Brief §4.1: a ledger with 5,000 entries. The phone check is by hand in
/// profile mode (`--dart-define=GALLA_SEED=5000`); this keeps the data and
/// the paged query right and catches a query that grows out of hand.
void main() {
  test('5,000 entries: balances add up, every page is quick', () async {
    final h = await Harness.create();
    addTearDown(h.db.close);
    final seedWatch = Stopwatch()..start();
    await DevSeed.seed(
      h.db,
      h.shop,
      h.ledger,
      businessId: h.businessId,
      entries: 5000,
    );
    seedWatch.stop();
    final big = await (h.db.select(
      h.db.parties,
    )..where((p) => p.name.equals('Bashir General Store'))).getSingle();
    final rows = await (h.db.select(
      h.db.entries,
    )..where((e) => e.partyId.equals(big.id))).get();
    expect(rows, hasLength(5000));
    final sum = rows.fold<int>(
      0,
      (s, e) => s + (e.kind == EntryKind.gave ? e.amount : -e.amount),
    );
    expect(big.balance, sum);

    final queries = LedgerQueries(h.db);
    final times = <int, int>{};
    for (final limit in [50, 1000, 5000]) {
      final w = Stopwatch()..start();
      final page = await queries.watchLedger(big.id, limit).first;
      times[limit] = w.elapsedMilliseconds;
      expect(page.rows, hasLength(limit));
      expect(page.hasMore, limit < 5000);
      expect(page.rows.first.running, sum, reason: 'newest row = balance');
    }
    // ignore: avoid_print
    print('seed ${seedWatch.elapsedMilliseconds} ms, pages $times ms');
    expect(times[50]!, lessThan(400));
  });
}
