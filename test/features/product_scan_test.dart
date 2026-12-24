import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/features/bill/presentation/bill_screen.dart';
import 'package:shop_galla/features/products/presentation/product_edit_screen.dart';
import 'package:shop_galla/features/scan/data/code_reader.dart';
import 'package:shop_galla/features/scan/data/label_parser.dart';
import 'package:shop_galla/features/scan/presentation/scan_product_screen.dart';

import '../data/label_fill_test.dart' show saveAyan;
import '../data/label_parser_test.dart' show sunrise;
import '../helpers/harness.dart';
import 'bill_test.dart' show go;

class _NoCodes implements CodeReader {
  @override
  Future<String?> fromFrame(CameraImage image, CameraDescription camera) =>
      Future.value();
  @override
  Future<String?> fromFile(String path) => Future.value();
  @override
  Future<void> close() async {}
}

Future<Harness> open(WidgetTester tester, String location) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final h = await Harness.pumpNew(tester);
  h.overrides.add(codeReaderProvider.overrideWithValue(_NoCodes.new));
  await h.run(tester, () => saveAyan(h));
  await h.start(tester);
  final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
  unawaited(router.push(location));
  await tester.pumpAndSettle();
  return h;
}

/// The camera "finds" [scan].
Future<void> found(WidgetTester tester, ProductScan scan) async {
  await tester.pumpAndSettle();
  expect(find.byType(ScanProductScreen), findsOneWidget);
  Navigator.of(tester.element(find.byType(ScanProductScreen))).pop(scan);
  await tester.pumpAndSettle();
  for (var i = 0; i < 3; i++) {
    await Harness.settle(tester);
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'label fills the bill product; its barcode opens it next time',
    (tester) async {
      final h = await open(tester, Routes.products);
      await go(tester, find.byKey(const Key('productsScan')));
      await found(
        tester,
        ProductScan(barcode: '8964000123457', label: parseLabel(sunrise())),
      );

      expect(find.byType(ProductEditScreen), findsOneWidget);
      expect(
        find.text('Filled from the label · check and save'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('barcodeSavedNote')), findsOneWidget);
      expect(find.text('Sunrise Canola Cooking Oil 3L'), findsOneWidget);
      expect(find.text('3 Litre'), findsOneWidget);
      expect(find.text('Oil & ghee'), findsWidgets);
      for (final tag in ['from label', 'label MRP', 'last bill', 'check']) {
        expect(find.text(tag), findsOneWidget, reason: tag);
      }
      for (final note in [
        'Buy price matched from Ayan Marketing bill #26139',
        'Expiry alert 30 days before Aug 2027',
      ]) {
        await tester.scrollUntilVisible(
          find.text(note),
          200,
          scrollable: find.byType(Scrollable).first,
        );
      }

      await go(tester, find.byKey(const Key('saveProductButton')));
      await Harness.settle(tester);
      await tester.pumpAndSettle();
      final products = await h.db.select(h.db.products).get();
      expect(products, hasLength(3), reason: 'completed, not added');
      final p = products.firstWhere((p) => p.barcode == '8964000123457');
      expect(
        (p.name, p.size, p.unitPrice, p.buyPrice, p.stock, p.expiry),
        (
          'Sunrise Canola Cooking Oil 3L',
          '3 Litre',
          215000,
          198850,
          6000,
          DateTime(2027, 8),
        ),
      );
      final aliases = await h.db.select(h.db.productAliases).get();
      expect(aliases.map((a) => a.aliasText), contains('3 Ltr Bottle Canola'));

      // Scanned again: the saved product opens.
      await go(tester, find.byKey(const Key('productsScan')));
      await found(tester, const ProductScan(barcode: '8964000123457'));
      expect(find.text('Edit product'), findsOneWidget);
      expect(find.text('Sunrise Canola Cooking Oil 3L'), findsOneWidget);
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );

  testWidgets(
    'scan a barcode into a bill; a new code adds the product',
    (tester) async {
      final h = await open(tester, Routes.bill());
      expect(find.byType(BillScreen), findsOneWidget);
      await go(tester, find.byKey(const Key('billScanCode')));
      await found(tester, const ProductScan(barcode: '4006381333931'));

      // Unknown code: a new product with it, then it is on the bill.
      expect(find.byType(ProductEditScreen), findsOneWidget);
      expect(find.byKey(const Key('barcodeSavedNote')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('productName')), 'Pencil');
      await tester.pump();
      await go(tester, find.byKey(const Key('saveProductButton')));
      await Harness.settle(tester);
      await tester.pumpAndSettle();
      final pencil = (await h.db.select(h.db.products).get()).firstWhere(
        (p) => p.name == 'Pencil',
      );
      expect(pencil.barcode, '4006381333931');
      expect(find.byType(BillScreen), findsOneWidget);
      // No price yet: the line sheet asks.
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('linePrice')),
          matching: find.byType(TextField),
        ),
        '20',
      );
      await tester.pump();
      await go(tester, find.byKey(const Key('lineSave')));
      expect(find.text('IN THIS BILL · 1'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(ValueKey('billLine${pencil.id}')),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      // Known code: straight onto the bill.
      await go(tester, find.byKey(const Key('billScanCode')));
      await found(tester, const ProductScan(barcode: '4006381333931'));
      expect(find.byType(BillScreen), findsOneWidget);
      expect(find.byType(ProductEditScreen), findsNothing);
      expect(find.text('IN THIS BILL · 1'), findsOneWidget);
      expect(find.text('Rs 40'), findsWidgets, reason: 'two pencils');
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );
}
