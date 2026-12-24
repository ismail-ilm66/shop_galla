import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../data/db/app_database.dart';

final productsProvider = StreamProvider.autoDispose<List<Product>>(
  (ref) => ref
      .watch(productRepositoryProvider)
      .watchAll(ref.watch(businessIdProvider)),
);

final productAliasesProvider =
    StreamProvider.autoDispose<Map<int, List<ProductAlias>>>(
      (ref) => ref
          .watch(productRepositoryProvider)
          .watchAliases(ref.watch(businessIdProvider)),
    );

final productProvider = StreamProvider.autoDispose.family<Product?, int>(
  (ref, id) => ref.watch(productRepositoryProvider).watchOne(id),
);

/// Categories in use, most products first.
final productCategoriesProvider = Provider.autoDispose<List<(String, int)>>((
  ref,
) {
  final products = ref.watch(productsProvider).value ?? const <Product>[];
  final counts = <String, int>{};
  for (final p in products) {
    final c = p.category;
    if (c != null) counts[c] = (counts[c] ?? 0) + 1;
  }
  return counts.entries.map((e) => (e.key, e.value)).toList()..sort((a, b) {
    final c = b.$2.compareTo(a.$2);
    return c != 0 ? c : a.$1.compareTo(b.$1);
  });
});

/// Lower-case, no extra spaces: for matching what was typed or said.
String normalizeName(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

/// Products whose name, size, category, barcode or other names contain
/// [query].
List<Product> searchProducts(
  List<Product> all,
  Map<int, List<ProductAlias>> aliases,
  String query,
) {
  final q = normalizeName(query);
  if (q.isEmpty) return all;
  bool hit(String? s) => s != null && normalizeName(s).contains(q);
  return [
    for (final p in all)
      if (hit(p.name) ||
          hit(p.size) ||
          hit(p.category) ||
          (p.barcode != null && p.barcode!.contains(q)) ||
          (aliases[p.id] ?? const []).any((a) => hit(a.aliasText)))
        p,
  ];
}
