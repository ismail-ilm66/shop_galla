import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/entry_draft.dart';
import 'package:shop_galla/features/share/application/slip_data.dart';

import '../helpers/harness.dart';

void main() {
  test('slip data: balance before/after by date, pay-to accounts', () async {
    final h = await Harness.create();
    final imran = await h.shop.addParty(
      businessId: h.businessId,
      kind: PartyKind.customer,
      name: 'Imran Butt',
      openingBalance: 225000,
      openingDate: DateTime(2026, 12, 1),
    );
    Future<int> add(EntryKind kind, int amount, DateTime date) =>
        h.ledger.addEntry(
          EntryDraft(
            businessId: h.businessId,
            partyId: imran,
            kind: kind,
            amount: amount,
            date: date,
          ),
        );
    final gave = await add(EntryKind.gave, 120000, DateTime(2026, 12, 20));
    await add(EntryKind.got, 50000, DateTime(2026, 12, 22));
    final acc = await h.shop.addAccount(
      businessId: h.businessId,
      type: AccountType.bank,
      name: 'Meezan Bank',
      last4: '4417',
      showOnSlips: true,
    );
    expect(acc, isPositive);

    final s = await SlipData.load(h.db, gave);
    // The slip of the 20th shows that day's balance, not today's.
    expect(s.before, 225000);
    expect(s.after, 345000);
    expect(s.payTo, ['Meezan Bank ****4417']);
    expect(s.number, 'E-${gave.toString().padLeft(4, '0')}');
    await h.db.close();
  });
}
