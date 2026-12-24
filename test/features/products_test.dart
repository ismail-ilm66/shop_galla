import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/product_repository.dart';
import 'package:shop_galla/features/products/presentation/product_edit_screen.dart';
import 'package:shop_galla/features/products/presentation/products_screen.dart';

import '../helpers/harness.dart';

Future<void> enter(WidgetTester tester, Finder f, String text) async {
  await reveal(tester, f);
  await tester.enterText(f, text);
  await tester.pump();
}

/// Tap, let database work run, then finish page / sheet animations.
/// Scrolls a lazy list until [f] is built, then onto the screen.
Future<void> reveal(WidgetTester tester, Finder f) async {
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      f,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}

Future<void> go(WidgetTester tester, Finder f) async {
  await reveal(tester, f);
  await Harness.tapAndSettle(tester, f);
  await Harness.settle(tester);
  await tester.pumpAndSettle();
}

Finder fieldIn(String key) =>
    find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField));

void main() {
  testWidgets(
    'products: add with unit, prices and stock; filter; search',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final h = await Harness.pumpNew(tester);
      await h.run(tester, () async {
        final repo = ProductRepository(h.db);
        await repo.add(
          h.businessId,
          const ProductDraft(
            name: 'Tea 950g',
            category: 'Sugar & tea',
            unitPrice: 135000,
            buyPrice: 125000,
            stock: 6000,
          ),
        );
      });
      await h.start(tester);
      await tester.tap(find.text('More').last);
      await tester.pumpAndSettle();
      await go(tester, find.byKey(const Key('moreProducts')));
      expect(find.byType(ProductsScreen), findsOneWidget);
      expect(find.text('Buy Rs 1,250'), findsOneWidget);
      expect(find.text('6 left'), findsOneWidget);

      await go(tester, find.byKey(const Key('addProductButton')));
      expect(find.byType(ProductEditScreen), findsOneWidget);
      await enter(tester, find.byKey(const Key('productName')), 'Daal masoor');
      // Ready-made categories for a general store.
      await go(tester, find.byKey(const ValueKey('categoryChipDaal & beans')));
      await go(tester, find.byKey(const ValueKey('unitkg')));
      expect(find.text('Sell price / kg'), findsOneWidget);
      await enter(tester, fieldIn('sellPrice'), '300');
      await enter(tester, fieldIn('buyPrice'), '250');
      expect(find.text('Profit Rs 50 each'), findsOneWidget);
      await enter(
        tester,
        find.byKey(const Key('productStock'), skipOffstage: false),
        '1.5',
      );
      await go(tester, find.byKey(const Key('saveProductButton')));

      expect(find.byType(ProductsScreen), findsOneWidget);
      expect(find.text('Daal masoor'), findsOneWidget);
      expect(find.text(' / kg'), findsOneWidget);
      expect(find.text('1.5 kg left'), findsOneWidget);
      final daal = (await h.db.select(h.db.products).get()).firstWhere(
        (p) => p.name == 'Daal masoor',
      );
      expect(
        (daal.unit, daal.unitPrice, daal.buyPrice, daal.stock, daal.category),
        ('kg', 30000, 25000, 1500, 'Daal & beans'),
      );
      // 1.5 kg is under the default low mark of 2: amber, and a filter.
      final stock = tester.widget<Text>(
        find.byKey(ValueKey('stock${daal.id}')),
      );
      expect(stock.style!.color, isNot(const Color(0xFF5B6175)));
      await go(tester, find.text('Low stock · 1'));
      expect(find.text('Tea 950g'), findsNothing);
      await go(tester, find.text('All · 2'));
      await enter(tester, find.byKey(const Key('productSearch')), 'tea');
      expect(find.text('Daal masoor'), findsNothing);
      expect(find.text('Tea 950g'), findsOneWidget);
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );

  testWidgets(
    'products: other names, barcode clash, merge, delete',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final h = await Harness.pumpNew(tester);
      late int cheeni;
      await h.run(tester, () async {
        final repo = ProductRepository(h.db);
        cheeni = await repo.add(
          h.businessId,
          const ProductDraft(name: 'Cheeni', unit: 'kg', stock: 4000),
        );
        await repo.add(
          h.businessId,
          const ProductDraft(
            name: 'chini',
            unit: 'kg',
            stock: 1000,
            barcode: '555',
          ),
          source: ProductSource.voice,
        );
      });
      await h.start(tester);
      await tester.tap(find.text('More').last);
      await tester.pumpAndSettle();
      await go(tester, find.byKey(const Key('moreProducts')));
      expect(find.text('2 items · 1 learned from voice'), findsOneWidget);
      expect(find.byKey(const Key('learnedCard')), findsOneWidget);
      expect(find.byType(VoiceTag), findsOneWidget);

      await go(tester, find.byKey(ValueKey('product$cheeni')));
      // Another product owns this barcode.
      await enter(
        tester,
        find.byKey(const Key('productBarcode'), skipOffstage: false),
        '555',
      );
      await go(tester, find.byKey(const Key('saveProductButton')));
      expect(find.text('chini already has this barcode'), findsOneWidget);
      await enter(
        tester,
        find.byKey(const Key('productBarcode'), skipOffstage: false),
        '',
      );

      await go(tester, find.byKey(const Key('addAlias'), skipOffstage: false));
      await tester.enterText(find.byKey(const Key('aliasField')), 'چینی');
      await go(tester, find.byKey(const Key('aliasSave')));
      expect(find.byKey(const ValueKey('aliasچینی')), findsOneWidget);

      await go(tester, find.byKey(const Key('mergeWith'), skipOffstage: false));
      await go(tester, find.text('chini').last);
      expect(find.text('Merge chini into Cheeni?'), findsOneWidget);
      await go(tester, find.byKey(const Key('mergeConfirm')));
      expect(find.byType(ProductsScreen), findsOneWidget);
      expect(find.text('Merged'), findsOneWidget);
      expect(find.text('chini'), findsNothing);
      expect(find.text('5 kg left'), findsOneWidget);
      final names = await h.db.select(h.db.productAliases).get();
      expect(names.map((a) => a.aliasText).toSet(), {'چینی', 'chini'});
      // Let the snackbar go before tapping near the bottom.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await go(tester, find.byKey(ValueKey('product$cheeni')));
      await go(
        tester,
        find.byKey(const Key('deleteProduct'), skipOffstage: false),
      );
      await go(tester, find.byKey(const Key('deleteProductConfirm')));
      expect(find.text('Cheeni deleted'), findsOneWidget);
      expect(find.byKey(ValueKey('product$cheeni')), findsNothing);
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );

  testWidgets(
    'low stock: Restock to-do, opens the low filter, done + undo',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final h = await Harness.pumpNew(tester);
      await h.run(tester, () async {
        final repo = ProductRepository(h.db);
        for (final (name, stock) in [
          ('Tea 950g', 1000),
          ('Atta 10kg', 0),
          ('Sugar 1kg', 40000),
          ('Canola oil 5L', 2000),
        ]) {
          await repo.add(h.businessId, ProductDraft(name: name, stock: stock));
        }
      });
      await h.start(tester);
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      unawaited(router.push(Routes.reminders));
      await Harness.settle(tester);
      await tester.pumpAndSettle();
      expect(find.text('Restock Atta 10kg, Canola oil 5L +1'), findsOneWidget);
      expect(find.text('3 items low on stock'), findsOneWidget);

      await go(tester, find.byKey(const ValueKey('reminderlowStock')));
      expect(find.byType(ProductsScreen), findsOneWidget);
      expect(find.text('Sugar 1kg'), findsNothing);
      expect(find.text('Out of stock'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await go(tester, find.byKey(const ValueKey('reminderDonelowStock')));
      expect(find.byKey(const ValueKey('reminderlowStock')), findsNothing);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      await Harness.settle(tester);
      expect(find.byKey(const ValueKey('reminderlowStock')), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );
}
