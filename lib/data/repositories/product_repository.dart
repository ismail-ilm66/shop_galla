import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../db/app_database.dart';

/// What the product form edits.
@immutable
class ProductDraft {
  const ProductDraft({
    required this.name,
    this.size,
    this.category,
    this.unit = 'piece',
    this.unitPrice,
    this.buyPrice,
    this.stock,
    this.lowStockAt,
    this.barcode,
    this.expiry,
  });

  factory ProductDraft.of(Product p) => ProductDraft(
    name: p.name,
    size: p.size,
    category: p.category,
    unit: p.unit,
    unitPrice: p.unitPrice,
    buyPrice: p.buyPrice,
    stock: p.stock,
    lowStockAt: p.lowStockAt,
    barcode: p.barcode,
    expiry: p.expiry,
  );

  final String name;
  final String? size;
  final String? category;
  final String unit;

  /// Sell price, paisa per 1 [unit].
  final int? unitPrice;
  final int? buyPrice;

  /// Thousandths; null = not tracked.
  final int? stock;
  final int? lowStockAt;
  final String? barcode;
  final DateTime? expiry;

  @override
  bool operator ==(Object other) =>
      other is ProductDraft &&
      other.name == name &&
      other.size == size &&
      other.category == category &&
      other.unit == unit &&
      other.unitPrice == unitPrice &&
      other.buyPrice == buyPrice &&
      other.stock == stock &&
      other.lowStockAt == lowStockAt &&
      other.barcode == barcode &&
      other.expiry == expiry;

  @override
  int get hashCode => Object.hash(
    name,
    size,
    category,
    unit,
    unitPrice,
    buyPrice,
    stock,
    lowStockAt,
    barcode,
    expiry,
  );
}

/// Below this many units (thousandths) stock shows as low when the
/// product has no own [Product.lowStockAt].
const defaultLowStock = 2000;

extension ProductStock on Product {
  bool get tracksStock => stock != null;
  bool get outOfStock => stock != null && stock! <= 0;
  bool get lowStock =>
      stock != null && stock! <= (lowStockAt ?? defaultLowStock);
}

/// Which script an alias is written in (for voice matching, brief §8).
AliasScript scriptOf(String text) {
  if (RegExp('[\u0600-\u06FF]').hasMatch(text)) return AliasScript.urdu;
  if (RegExp('[\u0900-\u097F]').hasMatch(text)) return AliasScript.hindi;
  return AliasScript.roman;
}

class ProductRepository {
  ProductRepository(this.db);

  final AppDatabase db;

  static String? _blank(String? s) =>
      s == null || s.trim().isEmpty ? null : s.trim();

  ProductsCompanion _companion(ProductDraft d) => ProductsCompanion(
    name: Value(d.name.trim()),
    size: Value(_blank(d.size)),
    category: Value(_blank(d.category)),
    unit: Value(d.unit),
    unitPrice: Value(d.unitPrice),
    buyPrice: Value(d.buyPrice),
    stock: Value(d.stock),
    lowStockAt: Value(d.lowStockAt),
    barcode: Value(_blank(d.barcode)),
    expiry: Value(d.expiry),
  );

  /// Live products of a business, A–Z.
  Stream<List<Product>> watchAll(int businessId) =>
      (db.select(db.products)
            ..where(
              (p) => p.businessId.equals(businessId) & p.deletedAt.isNull(),
            )
            ..orderBy([
              (p) => OrderingTerm.asc(p.name.collate(Collate.noCase)),
              (p) => OrderingTerm.asc(p.id),
            ]))
          .watch();

  Stream<Product?> watchOne(int id) => (db.select(
    db.products,
  )..where((p) => p.id.equals(id))).watchSingleOrNull();

  /// productId → its other names, for search and voice matching.
  Stream<Map<int, List<ProductAlias>>> watchAliases(int businessId) {
    final q = db.select(db.productAliases).join([
      innerJoin(
        db.products,
        db.products.id.equalsExp(db.productAliases.productId),
      ),
    ])..where(db.products.businessId.equals(businessId));
    return q.watch().map((rows) {
      final out = <int, List<ProductAlias>>{};
      for (final r in rows) {
        final a = r.readTable(db.productAliases);
        out.putIfAbsent(a.productId, () => []).add(a);
      }
      return out;
    });
  }

  /// A live product with this barcode, other than [exceptId].
  Future<Product?> byBarcode(
    int businessId,
    String code, {
    int? exceptId,
  }) async {
    final c = code.trim();
    if (c.isEmpty) return null;
    final rows =
        await (db.select(db.products)..where(
              (p) =>
                  p.businessId.equals(businessId) &
                  p.barcode.equals(c) &
                  p.deletedAt.isNull() &
                  (exceptId == null
                      ? const Constant(true)
                      : p.id.equals(exceptId).not()),
            ))
            .get();
    return rows.firstOrNull;
  }

  Future<int> add(
    int businessId,
    ProductDraft d, {
    ProductSource source = ProductSource.manual,
  }) => db
      .into(db.products)
      .insert(
        _companion(
          d,
        ).copyWith(businessId: Value(businessId), source: Value(source)),
      );

  Future<void> update(int id, ProductDraft d) => (db.update(
    db.products,
  )..where((p) => p.id.equals(id))).write(_companion(d));

  /// Hidden from lists; old bills keep their lines.
  Future<void> delete(int id, {DateTime? now}) =>
      (db.update(db.products)..where((p) => p.id.equals(id))).write(
        ProductsCompanion(
          deletedAt: Value(now ?? DateTime.now()),
          barcode: const Value(null),
        ),
      );

  /// Adds another name; ignores blanks and names it already has.
  Future<void> addAlias(int productId, String text) => db.transaction(() async {
    final t = text.trim();
    if (t.isEmpty) return;
    final p = await (db.select(
      db.products,
    )..where((p) => p.id.equals(productId))).getSingle();
    if (p.name.toLowerCase() == t.toLowerCase()) return;
    final have = await (db.select(
      db.productAliases,
    )..where((a) => a.productId.equals(productId))).get();
    if (have.any((a) => a.aliasText.toLowerCase() == t.toLowerCase())) {
      return;
    }
    await db
        .into(db.productAliases)
        .insert(
          ProductAliasesCompanion.insert(
            productId: productId,
            aliasText: t,
            script: Value(scriptOf(t)),
          ),
        );
  });

  Future<void> removeAlias(int aliasId) =>
      (db.delete(db.productAliases)..where((a) => a.id.equals(aliasId))).go();

  /// "Merge with…" (brief 7.13.6): [other] folds into [keep]. Its name and
  /// other names become [keep]'s other names; its bill lines, sales count
  /// and stock move over; the latest sell price wins.
  Future<void> merge({
    required int keep,
    required int other,
    DateTime? now,
  }) => db.transaction(() async {
    if (keep == other) return;
    Future<Product> one(int id) =>
        (db.select(db.products)..where((p) => p.id.equals(id))).getSingle();
    final k = await one(keep);
    final o = await one(other);

    await (db.update(db.productAliases)
          ..where((a) => a.productId.equals(other)))
        .write(ProductAliasesCompanion(productId: Value(keep)));
    await addAlias(keep, o.name);
    // Drop duplicates the move may have made (same text twice, or k's name).
    final all = await (db.select(
      db.productAliases,
    )..where((a) => a.productId.equals(keep))).get();
    final seen = <String>{k.name.toLowerCase()};
    for (final a in all) {
      if (!seen.add(a.aliasText.toLowerCase())) {
        await removeAlias(a.id);
      }
    }

    await (db.update(db.entryItems)..where((i) => i.productId.equals(other)))
        .write(EntryItemsCompanion(productId: Value(keep)));

    final oNewer =
        o.lastSoldAt != null &&
        (k.lastSoldAt == null || o.lastSoldAt!.isAfter(k.lastSoldAt!));
    await (db.update(db.products)..where((p) => p.id.equals(keep))).write(
      ProductsCompanion(
        size: Value(k.size ?? o.size),
        category: Value(k.category ?? o.category),
        unitPrice: Value(
          oNewer ? (o.unitPrice ?? k.unitPrice) : (k.unitPrice ?? o.unitPrice),
        ),
        buyPrice: Value(k.buyPrice ?? o.buyPrice),
        stock: Value(
          k.stock == null && o.stock == null
              ? null
              : (k.stock ?? 0) + (o.stock ?? 0),
        ),
        lowStockAt: Value(k.lowStockAt ?? o.lowStockAt),
        barcode: Value(k.barcode ?? o.barcode),
        expiry: Value(k.expiry ?? o.expiry),
        soldCount: Value(k.soldCount + o.soldCount),
        lastSoldAt: Value(oNewer ? o.lastSoldAt : k.lastSoldAt),
      ),
    );
    await delete(other, now: now);
  });
}
