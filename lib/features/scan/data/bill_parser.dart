import 'dart:math';

/// One line of text the recognizer found, with its box on the photo.
class OcrLine {
  const OcrLine(this.text, this.left, this.top, this.right, this.bottom);

  final String text;
  final double left;
  final double top;
  final double right;
  final double bottom;

  double get height => bottom - top;
  double get cy => (top + bottom) / 2;

  @override
  String toString() => 'OcrLine($text @ $left,$top)';
}

class ParsedItem {
  const ParsedItem({
    required this.name,
    required this.raw,
    required this.qty,
    required this.amount,
  });

  /// Tidied name ("4.5 Ltr Bottle Canola") and as printed.
  final String name;
  final String raw;

  /// Thousandths.
  final int qty;

  /// Paisa, the row's net value.
  final int amount;

  /// Paisa for one.
  int get rate => qty <= 0 ? amount : (amount * 1000 / qty).round();

  @override
  String toString() => 'ParsedItem($name, $qty, $amount)';
}

class ParsedBill {
  const ParsedBill({
    this.shop,
    this.phone,
    this.invoiceNo,
    this.date,
    this.total,
    this.paid,
    this.payBy,
    this.buyer,
    this.items = const [],
  });

  final String? shop;
  final String? phone;
  final String? invoiceNo;
  final DateTime? date;

  /// Paisa.
  final int? total;

  /// Paid now, usually handwritten: show "please check".
  final int? paid;
  final DateTime? payBy;

  /// "Sale To: …" — the buyer, never taken as the seller.
  final String? buyer;
  final List<ParsedItem> items;

  int get itemsSum => items.fold(0, (s, i) => s + i.amount);

  /// Items add up to the total (± 1 %), brief §9.1 #7.
  bool get itemsMatch {
    final t = total;
    if (t == null || t <= 0 || items.isEmpty) return false;
    return (itemsSum - t).abs() <= max(100, t ~/ 100);
  }

  /// Enough to fill the bill; otherwise the Handwritten bill screen.
  bool get confident => (total ?? 0) > 0;
}

/// Reads a printed bill from recognized text (brief §9.1). Pure Dart, so
/// it runs in an isolate and is tested without a phone. [ownShop] is the
/// shopkeeper's business name, which is never taken as the seller.
ParsedBill parseBill(List<OcrLine> lines, {String? ownShop}) {
  final clean = [
    for (final l in lines)
      if (l.text.trim().isNotEmpty) l,
  ];
  if (clean.isEmpty) return const ParsedBill();
  final rows = _rows(clean);
  final top = clean.map((l) => l.top).reduce(min);
  final bottom = clean.map((l) => l.bottom).reduce(max);
  final own = ownShop == null ? '' : _norm(ownShop);
  bool isOwn(String s) {
    if (own.length < 4) return false;
    final n = _norm(s);
    return n.contains(own) || (n.length >= 6 && own.contains(n));
  }

  // Buyer ("Sale To: …") and our own name are never the seller.
  String? buyer;
  final skip = <int>{};
  for (final (i, r) in rows.indexed) {
    final m = _buyerRe.firstMatch(r.text);
    if (m != null) {
      buyer ??= _pretty(m.group(2)!.replaceAll(RegExp(r'\(.*?\)'), '').trim());
      skip.add(i);
    } else if (isOwn(r.text)) {
      skip.add(i);
    }
  }

  // Shop name: the biggest text near the top.
  String? shop;
  var best = 0.0;
  for (final (i, r) in rows.indexed) {
    if (skip.contains(i)) continue;
    if (r.top > top + (bottom - top) * 0.3) break;
    for (final c in r.cells) {
      final t = c.text.trim();
      if (_letters(t) < 3 || _notName.hasMatch(t)) continue;
      if (c.height > best * 1.05) {
        best = c.height;
        shop = t;
      }
    }
  }

  final all = rows.map((r) => r.text).join('\n');
  final phone = _phoneRe.firstMatch(all)?.group(0);
  final invoiceNo = _invoiceRe
      .allMatches(all)
      .map((m) => m.group(1) ?? m.group(2) ?? '')
      .where((v) => RegExp(r'\d').hasMatch(v))
      .firstOrNull;

  // Pay-by from "Credit Till / Due"; the bill date is the first other date.
  DateTime? payBy;
  DateTime? date;
  for (final r in rows) {
    final d = _date(r.text);
    if (d == null) continue;
    if (_payByRe.hasMatch(r.text)) {
      payBy ??= d;
    } else {
      date ??= d;
    }
  }

  // Total: the last row with a strong label, else the last "Total".
  int? total;
  var totalRow = -1;
  for (final strong in [true, false]) {
    for (final (i, r) in rows.indexed) {
      if (!(strong ? _strongTotal : _weakTotal).hasMatch(r.text)) continue;
      if (_subTotal.hasMatch(r.text) && !strong) continue;
      final n = _numbers(r.text);
      if (n.isEmpty) continue;
      total = n.last;
      totalRow = i;
    }
    if (total != null) break;
  }

  // Items: rows under the "Description … Qty" header, above the totals.
  final items = <ParsedItem>[];
  final header = rows.indexWhere(
    (r) => _itemHead.hasMatch(r.text) && _qtyHead.hasMatch(r.text),
  );
  for (var i = header + 1; i < rows.length; i++) {
    if (header < 0) break;
    if (skip.contains(i)) continue;
    final r = rows[i];
    if (i >= totalRow && totalRow >= 0) break;
    if (_tableEnd.hasMatch(r.text)) break;
    final item = _item(r);
    if (item != null) items.add(item);
  }

  // Paid now: a labelled amount, or two bare numbers under the total that
  // add up to it (paid + balance), as written by hand on Ayan #26139.
  int? paid;
  if (total != null && totalRow >= 0) {
    final below = <int>[];
    for (var i = totalRow + 1; i < rows.length; i++) {
      final t = rows[i].text;
      if (_paidRe.hasMatch(t)) {
        final n = _numbers(t);
        if (n.isNotEmpty && n.last < total) paid ??= n.last;
        continue;
      }
      if (_letters(t) == 0) below.addAll(_numbers(t));
    }
    if (paid == null) {
      for (final p in below) {
        if (p <= 0 || p >= total) continue;
        if (below.any((b) => (p + b - total!).abs() <= 100)) {
          paid = p;
          break;
        }
      }
    }
  }

  return ParsedBill(
    shop: shop == null ? null : _pretty(shop),
    phone: phone,
    invoiceNo: invoiceNo,
    date: date,
    total: total,
    paid: paid,
    payBy: payBy,
    buyer: buyer,
    items: items,
  );
}

class _Row {
  _Row(OcrLine first) : cells = [first];

  final List<OcrLine> cells;

  double get cy =>
      cells.map((c) => c.cy).reduce((a, b) => a + b) / cells.length;
  double get h => cells.map((c) => c.height).reduce(max);
  double get top => cells.map((c) => c.top).reduce(min);
  String get text => cells.map((c) => c.text.trim()).join(' ');
}

/// Lines at the same height are one table row, left to right.
List<_Row> _rows(List<OcrLine> lines) {
  final sorted = [...lines]..sort((a, b) => a.cy.compareTo(b.cy));
  final rows = <_Row>[];
  for (final l in sorted) {
    final last = rows.lastOrNull;
    if (last != null && (l.cy - last.cy).abs() < min(l.height, last.h) * 0.5) {
      last.cells.add(l);
    } else {
      rows.add(_Row(l));
    }
  }
  for (final r in rows) {
    r.cells.sort((a, b) => a.left.compareTo(b.left));
  }
  return rows;
}

ParsedItem? _item(_Row r) {
  final desc = <String>[];
  final nums = <int>[];
  final qtys = <int>[];
  for (final c in r.cells) {
    final t = c.text.trim();
    if (nums.isEmpty && _letters(t) >= 2) {
      desc.add(t);
    } else {
      nums.addAll(_numbers(t));
      qtys.addAll(_qtys(t));
    }
  }
  var name = desc.join(' ');
  int? qty = nums.length >= 2 && qtys.isNotEmpty && qtys.first > 0
      ? qtys.first
      : null;
  // Rate and amount the same: one of it, not "3100 × Rs 1".
  if (nums.length == 2 && nums[0] == nums[1]) qty = 1000;
  // The Qty cell read together with the name: "Rice Basmati 10kg 1".
  final stuck = _stuckQty.firstMatch(name);
  // Only with a rate to check it against: "Surf Excel 500" keeps its size.
  if (stuck != null && nums.length >= 2) {
    final q = _qty(stuck.group(2)!);
    final rate = nums[nums.length - 2];
    if (q > 0 && ((rate * q / 1000) - nums.last).abs() <= nums.last / 100 + 1) {
      name = stuck.group(1)!;
      qty = q;
    }
  }
  if (desc.isEmpty || nums.isEmpty) {
    // One merged line: "4.5 LTR BOTTLE CANOLA 4 11931.0".
    final m = _mergedRow.firstMatch(r.text);
    if (m == null) return null;
    name = m.group(1)!;
    qty = _qty(m.group(2)!);
    nums
      ..clear()
      ..add(_money(m.group(3)!));
  }
  if (_letters(name) < 2 || nums.isEmpty) return null;
  final amount = nums.last;
  if (amount <= 0) return null;
  name = _digitOs(name);
  return ParsedItem(
    name: _pretty(name),
    raw: name.trim(),
    qty: qty == null || qty <= 0 ? 1000 : qty,
    amount: amount,
  );
}

final _buyerRe = RegExp(
  r'^\s*(sale\s*to|sold\s*to|bill\s*to|buyer|customer|m/s)\b\s*[:.\-]?\s*(.+)$',
  caseSensitive: false,
);
final _notName = RegExp(
  r'invoice|bill\b|date|phone|contact|tel\b|mob|ntn|strn|gst|receipt|'
  r'@|www|\.com|cash\s*memo|estimate|quotation|^\W*\d',
  caseSensitive: false,
);
final _phoneRe = RegExp(r'(?:\+92[\s-]?|0)3\d{2}[\s-]?\d{7}');
final _invoiceRe = RegExp(
  r'\b(?:invoice|inv|bill)\s*(?:no\.?|number|#)\s*[:#.]?\s*([A-Za-z0-9-]+)|'
  r'\b(?:invoice|inv)\s*[:#]\s*([A-Za-z0-9-]+)',
  caseSensitive: false,
);
final _payByRe = RegExp(
  r'credit\s*till|due\s*(date|on|by)?|pay\s*by',
  caseSensitive: false,
);
final _strongTotal = RegExp(
  r'net\s*inv(oice)?\.?\s*amount|grand\s*total|net\s*total|net\s*amount|'
  r'net\s*payable|total\s*amount|amount\s*payable|total\s*payable',
  caseSensitive: false,
);
final _weakTotal = RegExp(r'\btotal\b', caseSensitive: false);
final _subTotal = RegExp(r'sub\s*-?\s*total', caseSensitive: false);
final _itemHead = RegExp(
  r'description|\bitems?\b|product|particulars|\bdetail',
  caseSensitive: false,
);
final _qtyHead = RegExp(r'\bqty\b|quantity|\bpcs\b', caseSensitive: false);
final _tableEnd = RegExp(
  r'^\s*items?\s*[:#]|total|discount|net\s|amount\s*payable',
  caseSensitive: false,
);
final _paidRe = RegExp(
  r'\b(paid|received|advance|cash\s*recd)\b',
  caseSensitive: false,
);
final _mergedRow = RegExp(
  r'^(.*?[A-Za-z].*?)\s+(\d+(?:\.\d+)?)\s+(?:.*\s)?(\d{1,3}(?:,\d{2,3})+(?:\.\d+)?|\d+(?:\.\d+)?)\s*$',
);
final _stuckQty = RegExp(r'^(.*[A-Za-z].*?)\s+(\d{1,3}(?:\.\d+)?)$');

/// "5Okg" → "50kg": the letter O read for a zero next to digits.
String _digitOs(String s) => s.replaceAllMapped(
  RegExp(r'\S*\d\S*'),
  (m) => m
      .group(0)!
      .replaceAllMapped(
        RegExp(r'(?<=\d)[Oo]+|[Oo]+(?=\d)'),
        (o) => '0' * o.group(0)!.length,
      ),
);

final _numRe = RegExp(r'\d{1,3}(?:,\d{2,3})+(?:\.\d+)?|\d+(?:\.\d+)?');

int _letters(String s) => RegExp('[A-Za-z]').allMatches(s).length;

/// Money in a text, in paisa.
List<int> _numbers(String s) => [
  for (final m in _numRe.allMatches(s.replaceAll(RegExp(r'[٠-٩۰-۹]'), '')))
    _money(m.group(0)!),
];

List<int> _qtys(String s) => [
  for (final m in _numRe.allMatches(s)) _qty(m.group(0)!),
];

int _money(String s) =>
    ((double.tryParse(s.replaceAll(',', '')) ?? 0) * 100).round();

int _qty(String s) =>
    ((double.tryParse(s.replaceAll(',', '')) ?? 0) * 1000).round();

String _norm(String s) => s.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');

/// "AYAN MARKETING" → "Ayan Marketing"; mixed case is kept.
String _pretty(String s) {
  // OCR reads O as 0 inside words ("B0TTLE").
  final t = s
      .trim()
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAllMapped(RegExp(r'(?<=[A-Za-z])0(?=[A-Za-z])'), (m) => 'O');
  if (t != t.toUpperCase()) return t;
  return t
      .split(' ')
      .map(
        (w) => w.isEmpty
            ? w
            : (RegExp(r'^\d').hasMatch(w)
                  ? w.toLowerCase()
                  : '${w[0]}${w.substring(1).toLowerCase()}'),
      )
      .join(' ');
}

const _months = {
  'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6, //
  'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
};

/// The first date in [s]: 08-Mar-2023, 08/03/2023, 2023-03-08 (day first).
DateTime? _date(String s) {
  DateTime? make(int y, int m, int d) {
    if (y < 100) y += 2000;
    if (m < 1 || m > 12 || d < 1 || d > 31 || y < 2000 || y > 2100) {
      return null;
    }
    final dt = DateTime(y, m, d);
    return dt.month == m ? dt : null;
  }

  final named = RegExp(
    r'\b(\d{1,2})[\s\-/.]*([A-Za-z]{3,9})[\s\-/.,]*(\d{2,4})\b',
  ).firstMatch(s);
  if (named != null) {
    final m = _months[named.group(2)!.substring(0, 3).toLowerCase()];
    if (m != null) {
      final d = make(int.parse(named.group(3)!), m, int.parse(named.group(1)!));
      if (d != null) return d;
    }
  }
  final iso = RegExp(
    r'\b(\d{4})[\-/.](\d{1,2})[\-/.](\d{1,2})\b',
  ).firstMatch(s);
  if (iso != null) {
    final d = make(
      int.parse(iso.group(1)!),
      int.parse(iso.group(2)!),
      int.parse(iso.group(3)!),
    );
    if (d != null) return d;
  }
  final dmy = RegExp(
    r'\b(\d{1,2})[\-/.](\d{1,2})[\-/.](\d{2,4})\b',
  ).firstMatch(s);
  if (dmy != null) {
    return make(
      int.parse(dmy.group(3)!),
      int.parse(dmy.group(2)!),
      int.parse(dmy.group(1)!),
    );
  }
  return null;
}
