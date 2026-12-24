import 'package:drift/drift.dart' show Value, leftOuterJoin;
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/reminder_repository.dart';
import 'package:shop_galla/features/reminders/application/reminder_items.dart';

import '../helpers/harness.dart';

void main() {
  test(
    'reminder items: party dates, rows, settled and duplicate skipped',
    () async {
      final h = await Harness.create();
      final r = ReminderRepository(h.db);
      final now = DateTime(2026, 12, 22, 12);
      Future<int> party(String name, PartyKind kind, int opening) =>
          h.shop.addParty(
            businessId: h.businessId,
            kind: kind,
            name: name,
            openingBalance: opening,
            openingDate: DateTime(2026, 12),
          );
      final imran = await party('Imran Butt', PartyKind.customer, 345000);
      final sana = await party('Sana Bakery', PartyKind.customer, 1280000);
      final paid = await party('Paid Up', PartyKind.customer, 0);
      final ayan = await party('Ayan Marketing', PartyKind.supplier, 3328200);
      Future<void> due(int id, DateTime d) =>
          h.shop.updateParty(id, PartiesCompanion(dueDate: Value(d)));
      await due(imran, DateTime(2026, 12, 22));
      await due(ayan, DateTime(2026, 12, 20));
      await due(paid, DateTime(2026, 12, 23));
      // Imran also has a weekly collect: his promised date wins.
      await r.setCollect(
        businessId: h.businessId,
        partyId: imran,
        on: true,
        now: now,
      );
      await r.setCollect(
        businessId: h.businessId,
        partyId: sana,
        on: true,
        now: now,
      );
      await r.setCollect(
        businessId: h.businessId,
        partyId: paid,
        on: true,
        now: now,
      );
      await r.add(
        businessId: h.businessId,
        type: ReminderType.bill,
        title: 'Electricity bill',
        amount: 845000,
        dueAt: DateTime(2027, 1, 10, 9),
      );

      final rows = await (h.db.select(h.db.reminders).join([
        leftOuterJoin(
          h.db.parties,
          h.db.parties.id.equalsExp(h.db.reminders.partyId),
        ),
      ])).get();
      final parties = await (h.db.select(
        h.db.parties,
      )..where((p) => p.dueDate.isNotNull())).get();
      final items = buildReminderItems([
        for (final x in rows)
          (x.readTable(h.db.reminders), x.readTableOrNull(h.db.parties)),
      ], parties);

      String label(ReminderItem i) =>
          '${i.type.name}:${i.party?.name ?? i.row?.title}:${i.amount}';
      expect(items.map(label), [
        'pay:Ayan Marketing:3328200',
        'collect:Imran Butt:345000',
        'collect:Sana Bakery:1280000',
        'bill:Electricity bill:845000',
      ]);
      expect(items.first.isPartyDate, isTrue);
      expect(items[2].row?.repeat, ReminderRepeat.weekly);
      expect(items.map((i) => sectionOf(i.date, now)), [
        ReminderSection.today, // overdue counts as today
        ReminderSection.today,
        ReminderSection.week, // Saturday Dec 26
        ReminderSection.later,
      ]);
      await h.db.close();
    },
  );
}
