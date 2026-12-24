import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/entry_draft.dart';
import 'package:shop_galla/features/reports/data/report_queries.dart';

import '../helpers/harness.dart';

void main() {
  test('ranges: week Mon–Sun by day, month by week, custom picks a unit', () {
    final wed = DateTime(2026, 12, 23, 18);
    final week = ReportRange.week(wed);
    expect(week.from, DateTime(2026, 12, 21));
    expect(week.to, DateTime(2026, 12, 27));
    expect(week.buckets, hasLength(7));

    final month = ReportRange.month(wed);
    expect(month.unit, BucketUnit.week);
    expect(
      month.buckets.map(
        (b) => (b.$1.day, b.$2.subtract(const Duration(days: 1)).day),
      ),
      [(1, 7), (8, 14), (15, 21), (22, 28), (29, 31)],
    );

    expect(
      ReportRange.custom(DateTime(2026, 12, 1), DateTime(2026, 12, 10)).unit,
      BucketUnit.day,
    );
    expect(
      ReportRange.custom(DateTime(2026, 10, 1), DateTime(2026, 12, 10)).unit,
      BucketUnit.week,
    );
    final year = ReportRange.custom(
      DateTime(2026, 1, 15),
      DateTime(2026, 12, 10),
    );
    expect(year.unit, BucketUnit.month);
    expect(year.buckets.first.$1, DateTime(2026, 1, 15));
    expect(year.buckets[1].$1, DateTime(2026, 2));
    expect(year.buckets.last.$2, DateTime(2026, 12, 11));
  });

  test('flow: customers only, per bucket, deleted ignored', () async {
    final h = await Harness.create();
    final c = await h.shop.addParty(
      businessId: h.businessId,
      kind: PartyKind.customer,
      name: 'Imran',
    );
    final s = await h.shop.addParty(
      businessId: h.businessId,
      kind: PartyKind.supplier,
      name: 'Ayan',
    );
    Future<int> add(int party, EntryKind kind, int amount, int day) =>
        h.ledger.addEntry(
          EntryDraft(
            businessId: h.businessId,
            partyId: party,
            kind: kind,
            amount: amount,
            date: DateTime(2026, 12, day, 11),
          ),
        );
    await add(c, EntryKind.gave, 100000, 21);
    await add(c, EntryKind.gave, 50000, 21);
    await add(c, EntryKind.got, 30000, 23);
    await add(s, EntryKind.bought, 999900, 22);
    final gone = await add(c, EntryKind.gave, 777700, 24);
    await h.ledger.deleteEntry(gone);
    await add(c, EntryKind.gave, 12300, 28); // next week

    final f = await ReportQueries(
      h.db,
    ).watchFlow(h.businessId, ReportRange.week(DateTime(2026, 12, 23))).first;
    expect(f.buckets.map((b) => b.gave), [150000, 0, 0, 0, 0, 0, 0]);
    expect(f.buckets.map((b) => b.got), [0, 0, 30000, 0, 0, 0, 0]);
    expect(f.gave, 150000);
    expect(f.got, 30000);
    await h.db.close();
  });
}
