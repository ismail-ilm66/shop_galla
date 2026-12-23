import 'dart:math';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/db/effects.dart';
import 'package:shop_galla/data/repositories/ledger_repository.dart';
import 'package:shop_galla/data/repositories/shop_repository.dart';

void main() {
  late AppDatabase db;
  late LedgerRepository ledger;
  late ShopRepository shop;
  late int biz;
  late int cash;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    ledger = LedgerRepository(db);
    shop = ShopRepository(db, ledger);
    biz = await shop.createBusiness(name: 'Ali General Store');
    cash = (await shop.cashAccount(biz)).id;
  });
  tearDown(() => db.close());

  Future<int> partyBalance(int id) async => (await (db.select(
    db.parties,
  )..where((p) => p.id.equals(id))).getSingle()).balance;
  Future<int> accountBalance(int id) async => (await (db.select(
    db.accounts,
  )..where((a) => a.id.equals(id))).getSingle()).balance;

  Future<int> sumPartyEntries(int id) async {
    final row = await db
        .customSelect(
          'SELECT COALESCE(SUM(${Effects.partySql}),0) AS s FROM entries '
          'WHERE party_id = ? AND deleted_at IS NULL',
          variables: [Variable.withInt(id)],
        )
        .getSingle();
    return row.read<int>('s');
  }

  Future<int> sumAccountEntries(int id) async {
    final row = await db
        .customSelect(
          'SELECT COALESCE(SUM(${Effects.accountSql}),0) AS s FROM entries '
          'WHERE account_id = ? AND deleted_at IS NULL '
          "AND NOT (kind = 'opening' AND party_id IS NOT NULL)",
          variables: [Variable.withInt(id)],
        )
        .getSingle();
    return row.read<int>('s');
  }

  EntryDraft draft(
    EntryKind kind,
    int amount, {
    int? party,
    int? account,
    DateTime? due,
  }) => EntryDraft(
    businessId: biz,
    partyId: party,
    kind: kind,
    amount: amount,
    date: DateTime(2026, 12, 22),
    accountId: account,
    dueDate: due,
  );

  test('gave / got update party and account in one go', () async {
    final imran = await shop.addParty(
      businessId: biz,
      kind: PartyKind.customer,
      name: 'Imran Butt',
      openingBalance: 225000,
      openingDate: DateTime(2026, 12, 1),
    );
    expect(await partyBalance(imran), 225000);
    await ledger.addEntry(
      draft(EntryKind.gave, 120000, party: imran, due: DateTime(2026, 12, 30)),
    );
    expect(await partyBalance(imran), 345000);
    await ledger.addEntry(
      draft(EntryKind.got, 200000, party: imran, account: cash),
    );
    expect(await partyBalance(imran), 145000);
    expect(await accountBalance(cash), 200000);
    final p = await (db.select(
      db.parties,
    )..where((x) => x.id.equals(imran))).getSingle();
    expect(p.dueDate, DateTime(2026, 12, 30));
    expect(p.lastEntryAt, DateTime(2026, 12, 22));
  });

  test('undo right after saving removes the entry for good', () async {
    final imran = await shop.addParty(
      businessId: biz,
      kind: PartyKind.customer,
      name: 'Imran Butt',
    );
    final id = await ledger.addEntry(
      draft(EntryKind.got, 50000, party: imran, account: cash),
    );
    expect(await partyBalance(imran), -50000);
    expect(await accountBalance(cash), 50000);
    await ledger.discardNew(id);
    expect(await partyBalance(imran), 0);
    expect(await accountBalance(cash), 0);
    expect(await db.select(db.entries).get(), isEmpty);
    final p = await (db.select(
      db.parties,
    )..where((x) => x.id.equals(imran))).getSingle();
    expect(p.lastEntryAt, isNull);
  });

  test('due date clears when the khata is clear', () async {
    final s = await shop.addParty(
      businessId: biz,
      kind: PartyKind.customer,
      name: 'Sana',
    );
    await ledger.addEntry(
      draft(EntryKind.gave, 5000, party: s, due: DateTime(2026, 12, 30)),
    );
    await ledger.addEntry(draft(EntryKind.got, 5000, party: s, account: cash));
    final p = await (db.select(
      db.parties,
    )..where((x) => x.id.equals(s))).getSingle();
    expect(p.balance, 0);
    expect(p.dueDate, isNull);
  });

  test('edit writes history and moves balances', () async {
    final h = await shop.addParty(
      businessId: biz,
      kind: PartyKind.customer,
      name: 'Hamza',
    );
    final id = await ledger.addEntry(draft(EntryKind.gave, 100000, party: h));
    await ledger.updateEntry(id, draft(EntryKind.gave, 120000, party: h));
    expect(await partyBalance(h), 120000);
    await ledger.updateEntry(
      id,
      draft(EntryKind.got, 120000, party: h, account: cash),
    );
    expect(await partyBalance(h), -120000);
    expect(await accountBalance(cash), 120000);
    final hist = await (db.select(
      db.entryHistory,
    )..where((x) => x.entryId.equals(id))).get();
    expect(hist.map((x) => x.field), containsAll(['amount', 'kind']));
    expect(hist.first.oldValue, '100000');
  });

  test('delete → trash → restore, and purge keeps history', () async {
    final h = await shop.addParty(
      businessId: biz,
      kind: PartyKind.supplier,
      name: 'Usman Traders',
    );
    final id = await ledger.addEntry(draft(EntryKind.bought, 840000, party: h));
    expect(await partyBalance(h), 840000);
    final ids = await ledger.deleteEntry(id);
    expect(await partyBalance(h), 0);
    await ledger.restoreEntries(ids);
    expect(await partyBalance(h), 840000);
    await ledger.deleteEntry(id);
    expect(
      await ledger.purgeTrash(
        now: DateTime.now().add(const Duration(days: 31)),
      ),
      1,
    );
    expect(await db.select(db.entries).get(), isEmpty);
    expect(await db.select(db.entryHistory).get(), isNotEmpty);
  });

  test('transfer with fee; deleting one side deletes all', () async {
    final bank = await shop.addAccount(
      businessId: biz,
      type: AccountType.bank,
      name: 'Meezan',
      openingBalance: 5000000,
    );
    final fee = await shop.systemCategory(biz, 'bank_charges');
    await ledger.addTransfer(
      businessId: biz,
      fromAccountId: bank,
      toAccountId: cash,
      amount: 1000000,
      fee: 5000,
      feeCategoryId: fee!.id,
      date: DateTime(2026, 12, 22),
    );
    expect(await accountBalance(bank), 3995000);
    expect(await accountBalance(cash), 1000000);
    final out = await (db.select(
      db.entries,
    )..where((e) => e.kind.equalsValue(EntryKind.transferIn))).getSingle();
    final removed = await ledger.deleteEntry(out.id);
    expect(removed, hasLength(3));
    expect(await accountBalance(bank), 5000000);
    expect(await accountBalance(cash), 0);
  });

  test('balance = sum of entries after 500 random operations', () async {
    final rnd = Random(42);
    final parties = [
      for (var i = 0; i < 6; i++)
        await shop.addParty(
          businessId: biz,
          kind: i.isEven ? PartyKind.customer : PartyKind.supplier,
          name: 'P$i',
          openingBalance: rnd.nextInt(5) * 10000 - 10000,
        ),
    ];
    final bank = await shop.addAccount(
      businessId: biz,
      type: AccountType.wallet,
      name: 'JazzCash',
      openingBalance: 100000,
    );
    final accounts = [cash, bank];
    final live = <int>[];
    final trashed = <List<int>>[];
    for (var op = 0; op < 500; op++) {
      final r = rnd.nextInt(10);
      final p = parties[rnd.nextInt(parties.length)];
      final isCustomer = parties.indexOf(p).isEven;
      final amount = 100 + rnd.nextInt(500000);
      final account = rnd.nextBool() ? accounts[rnd.nextInt(2)] : null;
      if (r < 5 || live.isEmpty) {
        final kind = isCustomer
            ? (rnd.nextBool() ? EntryKind.gave : EntryKind.got)
            : (rnd.nextBool() ? EntryKind.bought : EntryKind.paid);
        live.add(
          await ledger.addEntry(
            draft(kind, amount, party: p, account: account),
          ),
        );
      } else if (r < 7) {
        final id = live[rnd.nextInt(live.length)];
        final kind = isCustomer ? EntryKind.got : EntryKind.paid;
        await ledger.updateEntry(
          id,
          draft(kind, amount, party: p, account: account),
        );
      } else if (r < 9) {
        final id = live.removeAt(rnd.nextInt(live.length));
        trashed.add(await ledger.deleteEntry(id));
      } else if (trashed.isNotEmpty) {
        final ids = trashed.removeAt(rnd.nextInt(trashed.length));
        await ledger.restoreEntries(ids);
        live.addAll(ids);
      }
      if (rnd.nextInt(20) == 0) {
        await ledger.addTransfer(
          businessId: biz,
          fromAccountId: cash,
          toAccountId: bank,
          amount: amount,
          date: DateTime(2026, 12, 22),
        );
      }
    }
    for (final p in parties) {
      expect(
        await partyBalance(p),
        await sumPartyEntries(p),
        reason: 'party $p',
      );
    }
    for (final a in accounts) {
      expect(
        await accountBalance(a),
        await sumAccountEntries(a),
        reason: 'acct $a',
      );
    }
    // recompute must agree with the incremental balances.
    final before = [for (final p in parties) await partyBalance(p)];
    await ledger.recomputeBalances();
    expect([for (final p in parties) await partyBalance(p)], before);
    expect(await db.checkIntegrity(), isTrue);
  });
}
