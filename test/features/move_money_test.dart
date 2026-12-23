import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/features/accounts/presentation/account_statement_screen.dart';
import 'package:shop_galla/features/accounts/presentation/move_money_screen.dart';

import '../helpers/harness.dart';

Future<Account> account(WidgetTester tester, Harness h, int id) => h.run(
  tester,
  () => (h.db.select(h.db.accounts)..where((a) => a.id.equals(id))).getSingle(),
);

String rich(WidgetTester tester, String key) => tester
    .widget<RichText>(
      find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(RichText),
      ),
    )
    .text
    .toPlainText();

void main() {
  testWidgets('deposit cash to bank with a fee, then delete the move', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final h = await Harness.pumpNew(tester);
    final (cashId, bankId) = await h.run(tester, () async {
      final cash = await h.shop.cashAccount(h.businessId);
      // Cash in the galla to start with.
      await (h.db.update(h.db.accounts)..where((a) => a.id.equals(cash.id)))
          .write(const AccountsCompanion(balance: Value(1214000)));
      final bank = await h.shop.addAccount(
        businessId: h.businessId,
        type: AccountType.bank,
        name: 'Meezan Bank',
        openingBalance: 8450000,
      );
      return (cash.id, bank);
    });
    await h.start(tester);
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    unawaited(router.push(Routes.account(bankId)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('accountDeposit')));
    await tester.pumpAndSettle();
    expect(find.byType(MoveMoneyScreen), findsOneWidget);
    expect(find.text('Cash in galla'), findsOneWidget);
    expect(find.text('Meezan Bank'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('moveAmount')),
        matching: find.byType(TextField),
      ),
      '5000',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('moveFee')),
        matching: find.byType(TextField),
      ),
      '25',
    );
    await tester.pump();
    expect(rich(tester, 'beforeAfterFROM'), 'Rs 12,140 → Rs 7,115');
    expect(rich(tester, 'beforeAfterTO'), 'Rs 84,500 → Rs 89,500');
    expect(find.textContaining('Bank charges'), findsOneWidget);
    expect(find.text('Move Rs 5,000'), findsOneWidget);

    await Harness.tapAndSettle(tester, find.byKey(const Key('moveMoneySave')));
    await tester.pumpAndSettle();
    expect(find.byType(MoveMoneyScreen), findsNothing);
    expect((await account(tester, h, cashId)).balance, 711500);
    expect((await account(tester, h, bankId)).balance, 8950000);
    final fee = await h.run(
      tester,
      () => (h.db.select(
        h.db.entries,
      )..where((e) => e.kind.equalsValue(EntryKind.expense))).getSingle(),
    );
    expect(fee.amount, 2500);
    expect(fee.accountId, cashId);
    expect(fee.categoryId, isNotNull);

    // The statement shows the deposit; deleting it removes every side.
    expect(find.byType(AccountStatementScreen), findsOneWidget);
    expect(find.text('Moved from Cash in galla'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Moved from Cash in galla'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('editEntryAction')), findsNothing);
    await tester.tap(find.byKey(const Key('deleteEntryAction')));
    await tester.pumpAndSettle();
    await Harness.tapAndSettle(
      tester,
      find.byKey(const Key('confirmDeleteEntry')),
    );
    await tester.pumpAndSettle();
    expect((await account(tester, h, cashId)).balance, 1214000);
    expect((await account(tester, h, bankId)).balance, 8450000);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await h.dispose(tester);
  });

  testWidgets('no bank yet: asks to add one', (tester) async {
    final h = await Harness.pumpNew(tester);
    await h.start(tester);
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    unawaited(router.push(Routes.moveMoney()));
    await tester.pumpAndSettle();
    expect(find.text('Add a bank or wallet first'), findsOneWidget);
    await tester.tap(find.byKey(const Key('moveAddAccount')));
    await tester.pumpAndSettle();
    expect(find.text('Save account'), findsOneWidget);
    await h.dispose(tester);
  });
}
