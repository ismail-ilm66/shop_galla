import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart';
import '../../scan/data/label_parser.dart';
import 'product_providers.dart' show normalizeName;

/// A product form filled from a scanned label and / or barcode (brief §9.2,
/// canvas ProductAutoFill).
class LabelFill {
  const LabelFill({
    this.barcode,
    this.label,
    this.match,
    this.billParty,
    this.billNo,
  });

  final String? barcode;
  final ParsedLabel? label;

  /// A product already bought on a bill that this label names (same size,
  /// a word in common): the form completes that product rather than adding
  /// a second one, and takes its buy price and stock.
  final Product? match;

  /// Where [match]'s buy price came from.
  final String? billParty;
  final String? billNo;

  static Future<LabelFill> build(
    AppDatabase db,
    int businessId, {
    String? barcode,
    ParsedLabel? label,
  }) async {
    if (label == null) return LabelFill(barcode: barcode);
    final products =
        await (db.select(db.products)..where(
              (p) =>
                  p.businessId.equals(businessId) &
                  p.deletedAt.isNull() &
                  p.barcode.isNull(),
            ))
            .get();
    final match = matchLabelProduct(products, label);
    if (match == null) return LabelFill(barcode: barcode, label: label);
    final q =
        db.select(db.entryItems).join([
            innerJoin(
              db.entries,
              db.entries.id.equalsExp(db.entryItems.entryId),
            ),
            innerJoin(db.parties, db.parties.id.equalsExp(db.entries.partyId)),
          ])
          ..where(
            db.entryItems.productId.equals(match.id) &
                db.entries.kind.equalsValue(EntryKind.bought) &
                db.entries.deletedAt.isNull(),
          )
          ..orderBy([OrderingTerm.desc(db.entries.date)])
          ..limit(1);
    final row = await q.getSingleOrNull();
    return LabelFill(
      barcode: barcode,
      label: label,
      match: match,
      billParty: row?.readTable(db.parties).name,
      billNo: row?.readTable(db.entries).billNo,
    );
  }
}

const _skipWords = {
  'bottle',
  'pack',
  'packet',
  'pouch',
  'bag',
  'poly',
  'tin',
  'jar',
  'box',
  'carton',
  'the',
  'and',
  'new',
};

Set<String> _words(String s) => normalizeName(s.replaceAll(sizeRe, ' '))
    .split(RegExp(r'[^a-z0-9]+'))
    .where((w) => w.length >= 3 && !_skipWords.contains(w))
    .where((w) => !RegExp(r'^\d+$').hasMatch(w))
    .toSet();

/// The bill product this label is, if one is clear: the same size where
/// both have one, and the most words in common (at least one).
Product? matchLabelProduct(List<Product> products, ParsedLabel label) {
  final name = label.name;
  if (name == null) return null;
  final words = _words(name);
  final size = label.size == null ? null : sizeValue(label.size!);
  Product? best;
  var bestScore = 0;
  for (final p in products) {
    final pSize = sizeValue('${p.size ?? ''} ${p.name}');
    if (size != null && pSize != null && pSize != size) continue;
    final score = _words(p.name).intersection(words).length;
    if (score > bestScore) {
      best = p;
      bestScore = score;
    }
  }
  return best;
}

/// A category from the label's words ("Oil & ghee" for canola oil).
String? guessCategory(String text, Iterable<String> categories) {
  final said = normalizeName(text).split(RegExp(r'[^a-z0-9]+')).toSet();
  for (final c in categories) {
    final words = normalizeName(
      c,
    ).split(RegExp(r'[^a-z0-9]+')).where((w) => w.length >= 3);
    if (words.any(said.contains)) return c;
  }
  return null;
}
