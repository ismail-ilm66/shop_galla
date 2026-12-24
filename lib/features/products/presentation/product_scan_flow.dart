import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../data/db/app_database.dart';
import '../../scan/presentation/scan_product_screen.dart';
import '../application/label_fill.dart';
import 'product_edit_screen.dart' show retakeLabel;

/// Products → Scan product: a saved barcode opens its product; otherwise
/// the form opens filled from the label (Retake scans again).
Future<void> scanProductLabel(BuildContext context, WidgetRef ref) async {
  for (;;) {
    if (!context.mounted) return;
    final r = await context.push<ProductScan>(Routes.scanProduct());
    if (r == null || !context.mounted) return;
    final known = await _byCode(ref, r.barcode);
    if (!context.mounted) return;
    if (known != null) {
      await context.push(Routes.product(known.id));
      return;
    }
    final fill = await LabelFill.build(
      ref.read(databaseProvider),
      ref.read(businessIdProvider),
      barcode: r.barcode,
      label: r.label,
    );
    if (!context.mounted) return;
    final out = await context.push<int>(Routes.newProduct, extra: fill);
    if (out != retakeLabel) return;
  }
}

/// "Add item: search or scan barcode": the product with the scanned code.
/// An unknown code opens a new product with it first.
Future<Product?> scanProductCode(BuildContext context, WidgetRef ref) async {
  final r = await context.push<ProductScan>(
    Routes.scanProduct(barcodeOnly: true),
  );
  if (r == null || !context.mounted) return null;
  final known = await _byCode(ref, r.barcode);
  if (known != null || !context.mounted) return known;
  final fill = await LabelFill.build(
    ref.read(databaseProvider),
    ref.read(businessIdProvider),
    barcode: r.barcode,
    label: r.label,
  );
  if (!context.mounted) return null;
  final id = await context.push<int>(Routes.newProduct, extra: fill);
  if (id == null || id == retakeLabel) return null;
  final db = ref.read(databaseProvider);
  return (db.select(
    db.products,
  )..where((p) => p.id.equals(id))).getSingleOrNull();
}

Future<Product?> _byCode(WidgetRef ref, String? code) async => code == null
    ? null
    : ref
          .read(productRepositoryProvider)
          .byBarcode(ref.read(businessIdProvider), code);
