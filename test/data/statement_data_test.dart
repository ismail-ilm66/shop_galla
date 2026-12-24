import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/entry_draft.dart';
import 'package:shop_galla/features/statement/application/statement_data.dart';

import '../helpers/harness.dart';

void main() {
  test('statement: opening before range, running balance, edits', () async {
    final h = await Harness.create();
    final cash = await h.shop.cashAccount(h.businessId);
    final imran = await h.shop.addParty(
      businessId: h.businessId,
      kind: PartyKind.customer,
      name: 'Imran Butt',
      openingBalance: 350000,
      openingDate: DateTime(2026, 11, 20),
    );
    Future<int> add(
      EntryKind kind,
      int amount,
      DateTime date, {
      String? note,
    }) => h.ledger.addEntry(
      EntryDraft(
        businessId: h.businessId,
        partyId: imran,
        kind: kind,
        amount: amount,
        note: note,
        date: date,
        accountId: kind == EntryKind.got ? cash.id : null,
      ),
    );
    await add(EntryKind.got, 200000, DateTime(2026, 12, 6));
    final rice = await add(
      EntryKind.gave,
      140000,
      DateTime(2026, 12, 11),
      note: 'Rice 5kg, daal',
    );
    await add(EntryKind.gave, 85000, DateTime(2026, 12, 15), note: 'Sugar');
    // Outside the range.
    await add(EntryKind.gave, 5000, DateTime(2026, 12, 23), note: 'Later');
    final e = await (h.db.select(
      h.db.entries,
    )..where((x) => x.id.equals(rice))).getSingle();
    await h.ledger.updateEntry(
      rice,
      EntryDraft.fromEntry(e).copyWith(amount: 150000),
    );

    final s = await StatementData.load(
      h.db,
      partyId: imran,
      from: DateTime(2026, 12),
      to: DateTime(2026, 12, 22),
      paymentVia: (a) => 'Payment · $a',
    );
    expect(s.opening, 350000);
    expect(s.lines.map((l) => l.running), [150000, 300000, 385000]);
    expect(s.lines.first.details, 'Payment · Cash in galla');
    expect(s.lines.first.down, 200000);
    expect(s.up, 235000);
    expect(s.down, 200000);
    expect(s.closing, 385000);
    expect(s.edits, hasLength(1));
    expect(s.edits.single.$1.field, 'amount');
    expect(s.edits.single.$2.id, rice);
    await h.db.close();
  });
}
