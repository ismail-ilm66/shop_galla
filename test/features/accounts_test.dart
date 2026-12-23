import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/entry_draft.dart';
import 'package:shop_galla/features/accounts/data/account_queries.dart';
import 'package:shop_galla/features/accounts/presentation/account_statement_screen.dart';
import 'package:shop_galla/features/accounts/presentation/accounts_screen.dart';
import 'package:shop_galla/features/accounts/presentation/add_account_screen.dart';

import '../helpers/harness.dart';

void main() {
  test('statement running balance, month in/out, moves', () async {
    final h = await Harness.create();
    final cash = await h.shop.cashAccount(h.businessId);
    final bank = await h.shop.addAccount(
      businessId: h.businessId,
      type: AccountType.bank,
      name: 'Meezan Bank',
      openingBalance: 1000000,
      openingDate: DateTime(2026, 11, 1),
    );
    final imran = await h.shop.addParty(
      businessId: h.businessId,
      kind: PartyKind.customer,
      name: 'Imran Butt',
    );
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 10);
    await h.ledger.addEntry(
      EntryDraft(
        businessId: h.businessId,
        partyId: imran,
        kind: EntryKind.got,
        amount: 50000,
        date: today,
        accountId: bank,
      ),
    );
    final fee = await h.shop.systemCategory(h.businessId, 'bank_charges');
    await h.ledger.addTransfer(
      businessId: h.businessId,
      fromAccountId: bank,
      toAccountId: cash.id,
      amount: 200000,
      fee: 2500,
      feeCategoryId: fee?.id,
      date: today.add(const Duration(hours: 1)),
    );

    final q = AccountQueries(h.db);
    final st = await q.watchStatement(bank, 50).first;
    expect(st.hasMore, isFalse);
    // The bank fee is folded into the transfer line.
    expect(
      [for (final l in st.lines) l.entry.kind],
      [EntryKind.transferOut, EntryKind.got, EntryKind.opening],
    );
    expect([for (final l in st.lines) l.delta], [-202500, 50000, 1000000]);
    expect([for (final l in st.lines) l.running], [847500, 1050000, 1000000]);
    // The running balance agrees with the stored balance.
    final stored = await (h.db.select(
      h.db.accounts,
    )..where((a) => a.id.equals(bank))).getSingle();
    expect(stored.balance, st.lines.first.running);
    expect(st.lines.first.otherAccount, 'Cash in galla');

    final month = await q.watchInOut(bank, DateTime(now.year, now.month)).first;
    expect(month, (moneyIn: 50000, moneyOut: 202500));

    final moves = await q
        .watchMoves(h.businessId, DateTime(now.year, now.month, now.day))
        .first;
    // The transfer shows once, carrying its fee; openings are left out.
    expect(
      [for (final m in moves) m.entry.kind],
      [EntryKind.transferOut, EntryKind.got],
    );
    expect(moves.first.fee, 2500);
    expect(moves[1].partyName, 'Imran Butt');
    await h.db.close();
  });

  testWidgets('add a bank account with opening balance, open statement', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final h = await Harness.pumpNew(tester);
    await h.start(tester);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('moreAccounts')));
    await tester.pumpAndSettle();
    expect(find.byType(AccountsScreen), findsOneWidget);
    expect(find.text('Cash in galla'), findsOneWidget);

    await tester.tap(find.byKey(const Key('addAccountButton')));
    await tester.pumpAndSettle();
    expect(find.byType(AddAccountScreen), findsOneWidget);
    await tester.tap(find.text('Meezan Bank'));
    await tester.pump();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('accountName')))
          .controller!
          .text,
      'Meezan Bank',
    );
    await tester.enterText(find.byKey(const Key('accountLast4')), '441799');
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('accountOpening')),
        matching: find.byType(TextField),
      ),
      '87525',
    );
    await tester.pump();
    await tester.ensureVisible(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(find.text('Customers see "Pay to Meezan Bank ****4417"'), findsOne);
    await Harness.tapAndSettle(
      tester,
      find.byKey(const Key('saveAccountButton')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AddAccountScreen), findsNothing);

    final acc = await h.run(
      tester,
      () => (h.db.select(
        h.db.accounts,
      )..where((a) => a.name.equals('Meezan Bank'))).getSingle(),
    );
    expect(acc.balance, 8752500);
    expect(acc.last4, '4417');
    expect(acc.bankName, 'Meezan Bank');
    expect(acc.showOnSlips, isTrue);
    expect(find.text('Rs 87,525'), findsWidgets);

    final router = GoRouter.of(tester.element(find.byType(AccountsScreen)));
    unawaited(router.push(Routes.account(acc.id)));
    await tester.pumpAndSettle();
    expect(find.byType(AccountStatementScreen), findsOneWidget);
    expect(find.text('Current account · ****4417'), findsOneWidget);
    expect(find.text('Opening balance'), findsOneWidget);
    expect(find.text('Bal. Rs 87,525'), findsOneWidget);
    expect(find.byKey(const Key('accountDeposit')), findsOneWidget);
    await h.dispose(tester);
  });
}
