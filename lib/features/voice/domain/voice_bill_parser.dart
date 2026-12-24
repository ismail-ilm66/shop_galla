import 'script.dart';
import 'words.dart';

/// A product the parser can match a spoken name to.
class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.name,
    this.aliases = const [],
    this.unit = 'piece',
    this.unitPrice,
  });

  final int id;
  final String name;
  final List<String> aliases;

  /// The product's unit ("kg") and its last price per unit, in paisa.
  final String unit;
  final int? unitPrice;
}

/// Why a line is amber: it is never saved like this (brief §7.13.4).
enum LineIssue {
  none,

  /// No price was said.
  noPrice,

  /// The price per unit is far from the last one (150 heard as 1500).
  priceCheck,

  /// The name sounds like more than one product.
  whichItem,
}

/// One bill line from speech.
class VoiceLine {
  const VoiceLine({
    required this.heard,
    required this.name,
    required this.qty,
    required this.unit,
    this.price,
    this.product,
    this.choices = const [],
    this.issue = LineIssue.none,
    this.lastPrice,
  });

  /// What was heard for this item ("lux sabun ek").
  final String heard;

  /// The product's name, or the name as spoken.
  final String name;

  /// Thousandths of [unit] ("½ kg" = 500, "kg").
  final int qty;
  final String unit;

  /// The line's amount, in paisa.
  final int? price;

  /// The product it is (null: a new product, or not sure).
  final CatalogItem? product;

  /// Not sure which product: the closest ones.
  final List<CatalogItem> choices;
  final LineIssue issue;

  /// The last price for this quantity, from the product's last price.
  final int? lastPrice;

  bool get amber => issue != LineIssue.none;

  @override
  String toString() =>
      'VoiceLine($name, $qty $unit, $price, ${issue.name}, last $lastPrice)';
}

/// A heard word, a number (number words joined) or a known word.
sealed class SpeechTok {
  const SpeechTok(this.raw);
  final String raw;
}

class SpeechWord extends SpeechTok {
  const SpeechWord(super.raw);
}

class SpeechNum extends SpeechTok {
  SpeechNum(super.raw, this.value, {required this.spoken});
  final double value;

  /// Said as a word ("do") rather than digits ("2").
  final bool spoken;
  bool price = false;
  Unit? unit;
}

class SpeechMark extends SpeechTok {
  const SpeechMark(super.raw, this.meaning);
  final Meaning meaning;
}

/// Words, numbers (number words joined into one value), units and breaks.
List<SpeechTok> speechTokens(String heard) {
  final text = asciiDigits(heard)
      .replaceAllMapped(RegExp(r'(\d),(\d{3})'), (m) => '${m[1]}${m[2]}')
      .replaceAll(RegExp(r'\brs\.?\s*', caseSensitive: false), ' rs ')
      .replaceAll(RegExp(r'[,،۔;|.](?!\d)'), ' , ')
      .replaceAllMapped(
        RegExp(r'(\d)([a-zA-Z\u0600-\u06FF\u0900-\u097F]+)'),
        (m) => '${m[1]} ${m[2]}',
      );
  final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  final out = <SpeechTok>[];
  // The number being said: its words and its running value.
  final numWords = <String>[];
  double total = 0;
  double cur = 0;
  double? mod;
  var lastBase = false;
  var lastEnglishTen = false;

  void flush() {
    if (numWords.isEmpty) return;
    if (mod != null) {
      // "sawa" / "paune" on their own: 1¼ / ¾.
      cur += 1 + mod!;
      mod = null;
    }
    out.add(
      SpeechNum(
        numWords.join(' '),
        total + cur,
        spoken: numWords.any((w) => !RegExp(r'^[\d.½¼¾]+$').hasMatch(w)),
      ),
    );
    numWords.clear();
    total = 0;
    cur = 0;
    lastBase = false;
    lastEnglishTen = false;
  }

  void base(String w, double value, {bool english = false}) {
    // "do 240" are two numbers; "twenty five" is one.
    final joinsTen = lastEnglishTen && value < 10;
    if (lastBase && !joinsTen) flush();
    numWords.add(w);
    cur += value + (mod ?? 0);
    mod = null;
    lastBase = true;
    lastEnglishTen = english;
  }

  for (final w in words) {
    if (w == ',') {
      flush();
      out.add(const SpeechMark(',', Sep()));
      continue;
    }
    final digits = RegExp(r'^\d+(?:\.\d+)?$').hasMatch(w)
        ? double.parse(w)
        : const {'½': 0.5, '¼': 0.25, '¾': 0.75}[w];
    if (digits != null) {
      base(w, digits);
      continue;
    }
    switch (meaningOf(w)) {
      case Base(:final value, :final english):
        base(w, value, english: english);
      case Mod(:final delta):
        if (lastBase) flush();
        numWords.add(w);
        mod = delta;
      case Mult(:final value):
        numWords.add(w);
        if (mod != null && cur == 0) {
          cur = 1 + mod!;
          mod = null;
        }
        if (value == 100) {
          cur = (cur == 0 ? 1 : cur) * 100;
        } else {
          total += (cur == 0 ? 1 : cur) * value;
          cur = 0;
        }
        lastBase = false;
        lastEnglishTen = false;
      case null:
        flush();
        out.add(SpeechWord(w));
      case final Meaning other:
        flush();
        out.add(SpeechMark(w, other));
    }
  }
  flush();
  return out;
}

class _Item {
  final words = <String>[];
  final nums = <SpeechNum>[];
  final heard = <String>[];
  bool get hasPrice => nums.any((n) => n.price);
  bool get hasQty => nums.any((n) => n.unit != null);
}

/// Splits what was heard into items (brief §9.3 #1–#2): on a break word
/// or comma, and where a new name starts after a price or a quantity.
List<_Item> _items(List<SpeechTok> toks) {
  final items = <_Item>[];
  var cur = _Item();
  void finish() {
    if (cur.words.isNotEmpty || cur.nums.isNotEmpty) items.add(cur);
    cur = _Item();
  }

  SpeechNum? lastNum;
  var priceNext = false;
  for (final t in toks) {
    switch (t) {
      case SpeechMark(meaning: Sep()):
        finish();
        lastNum = null;
      case SpeechMark(meaning: Filler()):
        cur.heard.add(t.raw);
      case SpeechMark(meaning: final Unit u):
        cur.heard.add(t.raw);
        if (lastNum != null && lastNum.unit == null && !lastNum.price) {
          lastNum.unit = u;
        } else {
          // "kilo cheeni": one of the unit.
          final one = SpeechNum(t.raw, 1, spoken: true)..unit = u;
          cur.nums.add(one);
        }
        lastNum = null;
      case SpeechMark(meaning: Price()):
        cur.heard.add(t.raw);
        if (lastNum != null && lastNum.unit == null) {
          lastNum.price = true;
        } else {
          priceNext = true;
        }
      case SpeechNum():
        cur.heard.add(t.raw);
        if (priceNext) {
          t.price = true;
          priceNext = false;
        }
        cur.nums.add(t);
        lastNum = t;
      case SpeechWord():
        if (cur.words.isNotEmpty && (cur.hasPrice || cur.hasQty) ||
            cur.words.isNotEmpty &&
                cur.nums.isNotEmpty &&
                cur.nums.last.unit == null &&
                !cur.nums.last.spoken) {
          finish();
        }
        cur.words.add(t.raw);
        cur.heard.add(t.raw);
        lastNum = null;
      case SpeechMark():
        break;
    }
  }
  finish();
  return items;
}

/// How many of [to] one [from] is, if they measure the same thing.
double? convertUnit(String from, String to) {
  if (from == to) return 1;
  const weight = {'kg': 1000.0, 'g': 1.0};
  const volume = {'litre': 1000.0, 'ml': 1.0};
  for (final scale in [weight, volume]) {
    if (scale.containsKey(from) && scale.containsKey(to)) {
      return scale[from]! / scale[to]!;
    }
  }
  if (from == 'piece' && to == 'dozen') return 1 / 12;
  if (from == 'dozen' && to == 'piece') return 12;
  return null;
}

/// How alike a spoken name and a product name are; a name that is part
/// of the other ("daal" / "Daal chana") counts, but never as sure.
double nameScore(String spoken, String product) {
  final full = similarity(spoken, product);
  final said = spoken.split(RegExp(r'\s+'));
  final has = product.split(RegExp(r'\s+'));
  bool found(String w, List<String> in_) =>
      in_.any((x) => similarity(w, x) >= 0.85);
  final part =
      said.every((w) => found(w, has)) || has.every((w) => found(w, said))
      ? 0.8
      : 0.0;
  return full > part ? full : part;
}

/// The closest products to a spoken name: (sure match, close ones).
(CatalogItem?, List<CatalogItem>) matchName(
  String name,
  List<CatalogItem> catalog,
) {
  final scored = <(CatalogItem, double)>[];
  for (final c in catalog) {
    var best = nameScore(name, c.name);
    for (final a in c.aliases) {
      final s = nameScore(name, a);
      if (s > best) best = s;
    }
    if (best >= 0.5) scored.add((c, best));
  }
  scored.sort((a, b) => b.$2.compareTo(a.$2));
  if (scored.isEmpty) return (null, const []);
  final top = scored.first;
  final second = scored.length > 1 ? scored[1].$2 : 0.0;
  if (top.$2 >= 0.85 && top.$2 - second >= 0.1) return (top.$1, const []);
  return (null, [for (final s in scored.take(3)) s.$1]);
}

String _capital(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Reads a spoken bill into lines (brief §9.3). Every line that is not
/// clear is amber: no price, a price far from the last one (when
/// [priceCheck] is on), or a name that could be more than one product.
List<VoiceLine> parseVoiceBill(
  String heard, {
  List<CatalogItem> catalog = const [],
  bool priceCheck = true,
}) {
  final lines = <VoiceLine>[];
  for (final item in _items(speechTokens(heard))) {
    if (item.words.isEmpty) continue;
    final spokenName = item.words.join(' ');
    final (product, choices) = matchName(spokenName, catalog);

    // Quantity: the number with a unit; price: the number said as one, or
    // the last other number (brief §9.3 #2).
    final qtyNum = item.nums.where((n) => n.unit != null).firstOrNull;
    final others = item.nums.where((n) => n.unit == null).toList();
    SpeechNum? priceNum = others.where((n) => n.price).lastOrNull;
    SpeechNum? countNum;
    if (priceNum == null && others.isNotEmpty) {
      if (qtyNum != null || others.length >= 2) {
        priceNum = others.last;
        if (qtyNum == null) countNum = others.first;
      } else {
        // One number and no unit: the price, unless it is a small count
        // said as a word ("lux sabun ek").
        final only = others.single;
        if (only.spoken &&
            only.value <= 12 &&
            only.value == only.value.roundToDouble()) {
          countNum = only;
        } else {
          priceNum = only;
        }
      }
    } else if (priceNum != null && qtyNum == null) {
      countNum = others.where((n) => n != priceNum).firstOrNull;
    }

    final unit = qtyNum?.unit?.unit ?? product?.unit ?? 'piece';
    final amount = qtyNum != null
        ? qtyNum.value * qtyNum.unit!.factor
        : countNum?.value ?? 1;
    final qty = (amount * 1000).round();
    final price = priceNum == null ? null : (priceNum.value * 100).round();

    // The last price for this quantity.
    int? last;
    final unitPrice = product?.unitPrice;
    if (product != null && unitPrice != null && unitPrice > 0) {
      final f = convertUnit(unit, product.unit);
      if (f != null) last = (unitPrice * amount * f).round();
    }

    var issue = LineIssue.none;
    if (product == null && choices.isNotEmpty) {
      issue = LineIssue.whichItem;
    } else if (price == null || price <= 0) {
      issue = LineIssue.noPrice;
    } else if (priceCheck && last != null && last > 0) {
      final ratio = price / last;
      if (ratio > 1.5 || ratio < 0.5) issue = LineIssue.priceCheck;
    }

    lines.add(
      VoiceLine(
        heard: item.heard.join(' '),
        name: product?.name ?? _capital(spokenName),
        qty: qty,
        unit: unit,
        price: price,
        product: product,
        choices: choices,
        issue: issue,
        lastPrice: last,
      ),
    );
  }
  return lines;
}
