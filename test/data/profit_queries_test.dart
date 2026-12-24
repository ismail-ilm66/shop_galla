import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/entry_draft.dart';
import 'package:shop_galla/features/reports/data/profit_queries.dart';
import 'package:shop_galla/features/reports/data/report_queries.dart';

import '../helpers/harness.dart';

void main() {
  test(
    'profit: sales − cost of goods − expenses, weeks, items, no cost',
    () async {
      final h = await Harness.create();
      final b = h.businessId;
      final cash = (await h.shop.cashAccount(b)).id;
      final c = await h.shop.addParty(
        businessId: b,
        kind: PartyKind.customer,
        name: 'Imran',
      );
      final s = await h.shop.addParty(
        businessId: b,
        kind: PartyKind.supplier,
        name: 'Ayan',
      );
      final oil = await h.db
          .into(h.db.products)
          .insert(
            ProductsCompanion.insert(
              businessId: b,
              name: 'Canola oil 4.5L',
              buyPrice: const Value(12000),
            ),
          );
      Future<int> add(
        EntryKind kind,
        int amount,
        int day, {
        int? party,
        bool sale = false,
        List<ItemDraft>? items,
        int month = 12,
      }) => h.ledger.addEntry(
        EntryDraft(
          businessId: b,
          partyId: party,
          kind: kind,
          amount: amount,
          date: DateTime(2026, month, day, 11),
          accountId: party == null ? cash : null,
          isSale: sale,
          items: items,
        ),
      );

      // Week 1: udhaar sale, cost from the product's buy price.
      await add(
        EntryKind.gave,
        30000,
        2,
        party: c,
        items: [
          ItemDraft(name: 'oil', productId: oil, qty: 2000, total: 30000),
        ],
      );
      // Week 2: cash sale with a typed line and its cost; a sale with no items.
      await add(
        EntryKind.cashIn,
        50000,
        9,
        sale: true,
        items: const [
          ItemDraft(name: 'Sugar', qty: 5000, total: 50000, unitCost: 8000),
        ],
      );
      await add(EntryKind.cashIn, 20000, 10, sale: true);
      // Week 3: a line with no cost; an expense.
      await add(
        EntryKind.gave,
        7000,
        16,
        party: c,
        items: const [ItemDraft(name: 'Misc', total: 7000)],
      );
      await h.ledger.addEntry(
        EntryDraft(
          businessId: b,
          kind: EntryKind.expense,
          amount: 15000,
          date: DateTime(2026, 12, 17),
          accountId: cash,
          categoryId:
              (await h.db.select(h.db.expenseCategories).get()).first.id,
        ),
      );
      // Not counted: plain cash in, supplier purchase, deleted, other month.
      await add(EntryKind.cashIn, 99900, 18);
      await add(EntryKind.bought, 88800, 18, party: s);
      await h.ledger.deleteEntry(
        await add(EntryKind.gave, 77700, 19, party: c),
      );
      await add(EntryKind.gave, 5000, 30, party: c, month: 11);

      final p = await ProfitQueries(
        h.db,
      ).watch(b, ReportRange.month(DateTime(2026, 12, 23))).first;
      expect(p.sales, 107000);
      expect(p.cogs, 64000);
      expect(p.gross, 43000);
      expect(p.expenses, 15000);
      expect(p.net, 28000);
      expect(p.noCost, 27000);
      expect(p.weeks.map((w) => w.profit), [6000, 30000, -8000, 0, 0]);
      expect(p.items.map((i) => (i.name, i.qty, i.profit, i.each)), [
        ('Sugar', 5000, 10000, 2000),
        ('Canola oil 4.5L', 2000, 6000, 3000),
      ]);
      await h.db.close();
    },
  );
}
