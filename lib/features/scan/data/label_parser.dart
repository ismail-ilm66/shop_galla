import 'bill_parser.dart' show OcrLine;

/// What a product label says (brief §9.2).
class ParsedLabel {
  const ParsedLabel({
    this.name,
    this.size,
    this.sizeShort,
    this.price,
    this.expiry,
    this.text = '',
  });

  /// From the largest lines, with the short size ("Sunrise Canola Oil 3L").
  final String? name;

  /// As printed ("3 Litre").
  final String? size;

  /// Compact ("3L", "500g").
  final String? sizeShort;

  /// Retail price / MRP, in paisa.
  final int? price;

  /// First day of the expiry month.
  final DateTime? expiry;

  /// Everything read, lowercased: for guessing the category.
  final String text;

  bool get isEmpty => name == null && price == null && size == null;
}

/// Size as printed: "3 Litre", "500g", "1.5 ltr", "250 ML".
final sizeRe = RegExp(
  r'(\d+(?:\.\d+)?)\s?(kgs?|kilo(?:gram)?s?|grams?|gms?|g|ltrs?|litres?|liters?|l|ml)\b',
  caseSensitive: false,
);

/// A size in ml / g for comparing ("3 Litre" and "3 Ltr" → 3000), with
/// its kind (true for volume). Null when there is no size.
(double, bool)? sizeValue(String text) {
  final m = sizeRe.firstMatch(text);
  if (m == null) return null;
  final n = double.tryParse(m.group(1)!);
  if (n == null) return null;
  final u = m.group(2)!.toLowerCase();
  if (u == 'ml') return (n, true);
  if (u.startsWith('l')) return (n * 1000, true);
  if (u.startsWith('k')) return (n * 1000, false);
  return (n, false);
}

String _short(Match m) {
  final u = m.group(2)!.toLowerCase();
  final unit = u == 'ml'
      ? 'ml'
      : u.startsWith('l')
      ? 'L'
      : u.startsWith('k')
      ? 'kg'
      : 'g';
  return '${m.group(1)}$unit';
}

final _priceRe = RegExp(
  r'(?:retail\s*price|m\.?\s?r\.?\s?p\.?|price|rs\.?|pkr)\s*[:.\-]?\s*(?:rs\.?\s*)?(\d[\d,]*(?:\.\d{1,2})?)',
  caseSensitive: false,
);

final _expRe = RegExp(
  r'(?:exp(?:iry)?|best\s*before|use\s*by)\.?\s*(?:date)?\s*[:.\-]?\s*'
  r'((?:\d{1,2}[/.\-])?\d{1,2}[/.\-]\d{2,4}|[a-z]{3,9}[\s\-/]*\d{2,4})',
  caseSensitive: false,
);

const _months = {
  'jan': 1,
  'feb': 2,
  'mar': 3,
  'apr': 4,
  'may': 5,
  'jun': 6,
  'jul': 7,
  'aug': 8,
  'sep': 9,
  'oct': 10,
  'nov': 11,
  'dec': 12,
};

DateTime? _month(String s) {
  int year(String y) {
    final v = int.parse(y);
    return v < 100 ? 2000 + v : v;
  }

  final named = RegExp(
    r'^([a-z]{3})[a-z]*[\s\-/]*(\d{2,4})$',
  ).firstMatch(s.toLowerCase());
  if (named != null) {
    final m = _months[named.group(1)];
    return m == null ? null : DateTime(year(named.group(2)!), m);
  }
  final parts = s.split(RegExp(r'[/.\-]'));
  if (parts.length < 2) return null;
  final m = int.tryParse(parts[parts.length - 2]);
  final y = int.tryParse(parts.last);
  if (m == null || y == null || m < 1 || m > 12) return null;
  return DateTime(year(parts.last), m);
}

/// Lines that are not part of the name: prices, dates, batch, barcode
/// digits, addresses and the like.
final _notName = RegExp(
  r'retail|price|mrp|rs\.?\s*\d|mfg|exp|batch|lot\b|net\s*(wt|weight|vol)|'
  r'ingredients|made\s*in|manufactured|marketed|address|www\.|@|\d{6,}|'
  r'^[\d\s.,:/\-]+$',
  caseSensitive: false,
);

String _title(String s) {
  if (s != s.toUpperCase()) return s;
  return s
      .split(' ')
      .map(
        (w) => w.isEmpty || RegExp(r'^\d').hasMatch(w)
            ? w.toLowerCase()
            : '${w[0]}${w.substring(1).toLowerCase()}',
      )
      .join(' ');
}

/// Reads a label: name from the largest lines, size, price and expiry.
ParsedLabel parseLabel(List<OcrLine> lines) {
  if (lines.isEmpty) return const ParsedLabel();
  final all = lines.map((l) => l.text).join('\n');

  final sizeMatch = sizeRe.firstMatch(all);
  final size = sizeMatch?.group(0)?.trim();

  int? price;
  for (final m in _priceRe.allMatches(all)) {
    final v = double.tryParse(m.group(1)!.replaceAll(',', ''));
    if (v != null && v > 0) {
      price = (v * 100).round();
      break;
    }
  }

  DateTime? expiry;
  final e = _expRe.firstMatch(all);
  if (e != null) expiry = _month(e.group(1)!.trim());

  // Name: the biggest text that is not a price, date or a size alone.
  final names = [
    for (final l in lines)
      if (RegExp('[A-Za-z]{3}').hasMatch(l.text) &&
          !_notName.hasMatch(l.text) &&
          l.text.replaceAll(sizeRe, '').trim().length >= 3)
        l,
  ];
  String? name;
  if (names.isNotEmpty) {
    final biggest = names.map((l) => l.height).reduce((a, b) => a > b ? a : b);
    final picked =
        names.where((l) => l.height >= biggest * 0.6).take(3).toList()
          ..sort((a, b) => a.top.compareTo(b.top));
    final words = picked
        .map((l) => _title(l.text.replaceAll(sizeRe, '').trim()))
        .join(' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (words.isNotEmpty) {
      name = sizeMatch == null ? words : '$words ${_short(sizeMatch)}';
    }
  }

  return ParsedLabel(
    name: name,
    size: size == null ? null : _title(size),
    sizeShort: sizeMatch == null ? null : _short(sizeMatch),
    price: price,
    expiry: expiry,
    text: all.toLowerCase(),
  );
}
