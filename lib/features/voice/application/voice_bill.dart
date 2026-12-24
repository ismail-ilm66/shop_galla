import '../../../data/db/app_database.dart';
import '../../../data/repositories/ledger_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../domain/voice_bill_parser.dart';

/// One line of a voice bill while it is checked (brief §7.13.4). Amber
/// lines are never saved.
class BillVoiceLine {
  BillVoiceLine({
    required this.heard,
    required this.name,
    required this.qty,
    required this.unit,
    this.price,
    this.product,
    this.choices = const [],
    this.issue = LineIssue.none,
    this.lastPrice,
    this.source = LineSource.voice,
  });

  /// What was heard for this line ("lux sabun ek").
  String heard;

  /// The product's name, or the new name as spoken.
  String name;

  /// Thousandths of [unit].
  int qty;
  String unit;

  /// The line's amount, in paisa.
  int? price;

  /// The product (null: a new product made on save).
  Product? product;

  /// Not sure which product: the closest ones.
  List<Product> choices;
  LineIssue issue;

  /// The product's last price for this quantity.
  int? lastPrice;

  /// Spoken, typed, or carried over from Bill from product list.
  final LineSource source;

  bool get amber => issue != LineIssue.none;

  BillVoiceLine copy() => BillVoiceLine(
    heard: heard,
    name: name,
    qty: qty,
    unit: unit,
    price: price,
    product: product,
    choices: choices,
    issue: issue,
    lastPrice: lastPrice,
    source: source,
  );
  bool get isNew => product == null;

  /// Paisa per 1 unit.
  int? get unitPrice {
    final p = price;
    if (p == null || qty <= 0) return null;
    return (p * 1000 / qty).round();
  }

  ItemDraft toDraft({required int productId}) => ItemDraft(
    productId: productId,
    name: name,
    qty: qty,
    unit: unit,
    unitPrice: unitPrice ?? 0,
    total: price ?? 0,
    unitCost: product?.buyPrice,
    lineSource: source,
  );
}

/// The products as the parser sees them.
List<CatalogItem> voiceCatalog(
  List<Product> products,
  Map<int, List<ProductAlias>> aliases,
) => [
  for (final p in products)
    CatalogItem(
      id: p.id,
      name: p.name,
      aliases: [
        for (final a in aliases[p.id] ?? const <ProductAlias>[]) a.aliasText,
      ],
      unit: p.unit,
      unitPrice: p.unitPrice,
    ),
];

/// The last price of [qty] [unit] of [p], if the units go together.
int? lastPriceFor(Product p, int qty, String unit) {
  final each = p.unitPrice;
  if (each == null || each <= 0) return null;
  final f = convertUnit(unit, p.unit);
  if (f == null) return null;
  return (each * qty / 1000 * f).round();
}

/// Bill lines from what was heard, matched to [products].
List<BillVoiceLine> voiceBillLines(
  String heard, {
  required List<Product> products,
  required Map<int, List<ProductAlias>> aliases,
  bool priceCheck = true,
}) {
  final byId = {for (final p in products) p.id: p};
  final lines = parseVoiceBill(
    heard,
    catalog: voiceCatalog(products, aliases),
    priceCheck: priceCheck,
  );
  return [for (final l in lines) _fromParsed(l, byId)];
}

BillVoiceLine _fromParsed(VoiceLine l, Map<int, Product> byId) {
  final product = l.product == null ? null : byId[l.product!.id];
  var qty = l.qty;
  var unit = l.unit;
  // Said in another unit of the same kind ("250 gram" of a kg product):
  // keep the product's unit so stock and price per unit line up.
  if (product != null && product.unit != unit) {
    final f = convertUnit(unit, product.unit);
    if (f != null) {
      qty = (qty * f).round();
      unit = product.unit;
    }
  }
  return BillVoiceLine(
    heard: l.heard,
    name: l.name,
    qty: qty,
    unit: unit,
    price: l.price,
    product: product,
    choices: [for (final c in l.choices) ?byId[c.id]],
    issue: l.issue,
    lastPrice: l.lastPrice,
  );
}

/// Saves a checked voice bill: new names become products (source voice),
/// then one sale entry whose lines teach every product its latest price
/// (brief §7.13.6). [party] null: a cash sale. Returns the entry id.
Future<int> saveVoiceBill({
  required AppDatabase db,
  required LedgerRepository ledger,
  required ProductRepository products,
  required int businessId,
  required List<BillVoiceLine> lines,
  required String heard,
  Party? party,
  int? cashAccountId,
  DateTime? now,
}) async {
  assert(lines.isNotEmpty && lines.every((l) => !l.amber));
  return db.transaction(() async {
    final items = <ItemDraft>[];
    final made = <String, int>{};
    for (final l in lines) {
      var id = l.product?.id;
      if (id == null) {
        final key = '${l.name.trim().toLowerCase()}|${l.unit}';
        id = made[key] ??= await products.add(
          businessId,
          ProductDraft(
            name: l.name.trim(),
            unit: l.unit,
            unitPrice: l.unitPrice,
          ),
          source: ProductSource.voice,
        );
      } else if (l.source == LineSource.voice) {
        // A different word picked for this product is remembered ("surf"
        // for "Ariel powder"); part of its name ("sabun") never is.
        final spoken = _spokenName(l.heard);
        if (spoken != null &&
            nameScore(spoken.toLowerCase(), l.name.toLowerCase()) < 0.8) {
          await products.addAlias(id, spoken);
        }
      }
      items.add(l.toDraft(productId: id));
    }
    final total = items.fold(0, (t, i) => t + i.total);
    return ledger.addEntry(
      EntryDraft(
        businessId: businessId,
        partyId: party?.id,
        kind: party == null ? EntryKind.cashIn : EntryKind.gave,
        isSale: party == null,
        accountId: party == null ? cashAccountId : null,
        amount: total,
        date: now ?? DateTime.now(),
        items: items,
        source: EntrySource.voice,
        voiceText: heard.trim().isEmpty ? null : heard.trim(),
      ),
    );
  });
}

/// The name words of a heard line ("daal aadha kilo 150" → "daal"), only
/// when the line was said as a picked product, so nothing odd is learned.
String? _spokenName(String heard) {
  final words = <String>[];
  for (final t in speechTokens(heard)) {
    if (t is SpeechWord) words.add(t.raw);
  }
  final s = words.join(' ').trim();
  return s.isEmpty || s.length > 40 ? null : s;
}
