import '../../../core/domain/party_kind.dart';

/// One customer / supplier read from a file or picked from contacts.
class ImportRow {
  ImportRow({
    required this.name,
    this.phone,
    this.balance = 0,
    required this.kind,
    this.kindGiven = false,
  });

  final String name;
  final String? phone;

  /// Minor units. > 0: they owe the shop (customer) / the shop owes them
  /// (supplier); < 0: an advance.
  final int balance;
  PartyKind kind;

  /// The file said customer or supplier (otherwise the screen's choice
  /// applies).
  final bool kindGiven;

  /// Already in Galla (same phone, or same name with no phone): skipped.
  bool duplicate = false;
}

/// What came out of a file.
typedef ImportTable = ({List<ImportRow> rows, int skipped});

/// RFC 4180-style CSV with the delimiter guessed from the first line
/// (comma, semicolon or tab). Handles quotes and a byte-order mark.
List<List<String>> parseCsv(String text) {
  var s = text.startsWith('\uFEFF') ? text.substring(1) : text;
  s = s.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  final firstLine = s.split('\n').first;
  final delim = [',', ';', '\t'].reduce(
    (a, b) =>
        b.allMatches(firstLine).length > a.allMatches(firstLine).length ? b : a,
  );
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  for (var i = 0; i < s.length; i++) {
    final ch = s[i];
    if (quoted) {
      if (ch == '"') {
        if (i + 1 < s.length && s[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        cell.write(ch);
      }
    } else if (ch == '"') {
      quoted = true;
    } else if (ch == delim) {
      row.add(cell.toString().trim());
      cell.clear();
    } else if (ch == '\n') {
      row.add(cell.toString().trim());
      cell.clear();
      rows.add(row);
      row = <String>[];
    } else {
      cell.write(ch);
    }
  }
  if (cell.isNotEmpty || row.isNotEmpty) {
    row.add(cell.toString().trim());
    rows.add(row);
  }
  return rows;
}

const _nameWords = {
  'name',
  'names',
  'naam',
  'nam',
  'customer',
  'customer name',
  'party',
  'party name',
  'supplier name',
  'full name',
  'نام',
  'नाम',
  'নাম',
};
const _phoneWords = {
  'phone',
  'phone number',
  'mobile',
  'mobile number',
  'number',
  'contact',
  'contact number',
  'cell',
  'whatsapp',
  'فون',
  'موبائل',
  'फ़ोन',
  'फोन',
  'मोबाइल',
  'ফোন',
  'মোবাইল',
};
const _balanceWords = {
  'balance',
  'amount',
  'due',
  'udhaar',
  'udhar',
  'baqaya',
  'bakaya',
  'baki',
  'baaki',
  'opening balance',
  'balance due',
  'بقایا',
  'ادھار',
  'رقم',
  'बकाया',
  'उधार',
  'रकम',
  'বাকি',
  'টাকা',
};
const _typeWords = {
  'type',
  'kind',
  'customer/supplier',
  'party type',
  'قسم',
  'प्रकार',
  'ধরন',
};
const _supplierWords = {
  'supplier',
  'suppliers',
  's',
  'vendor',
  'seller',
  'wholesaler',
  'سپلائر',
  'सप्लायर',
  'সাপ্লায়ার',
};
const _customerWords = {
  'customer',
  'customers',
  'c',
  'buyer',
  'گاہک',
  'ग्राहक',
  'গ্রাহক',
};

String _key(String s) => s.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// Rows (from CSV or Excel) → customers / suppliers. Finds columns by their
/// header in English, Roman Urdu, Urdu, Hindi or Bengali; without a header
/// the columns are Name, Phone, Balance, Type. Rows without a name are
/// skipped.
ImportTable parseImportTable(
  List<List<String>> table, {
  PartyKind defaultKind = PartyKind.customer,
}) {
  final rows = [
    for (final r in table)
      if (r.any((c) => c.trim().isNotEmpty)) r,
  ];
  if (rows.isEmpty) return (rows: const [], skipped: 0);
  int? find(List<String> header, Set<String> words) {
    for (final (i, h) in header.indexed) {
      if (words.contains(_key(h))) return i;
    }
    return null;
  }

  final header = rows.first;
  var name = find(header, _nameWords);
  var phone = find(header, _phoneWords);
  var balance = find(header, _balanceWords);
  var type = find(header, _typeWords);
  final hasHeader =
      name != null || phone != null || balance != null || type != null;
  if (!hasHeader) {
    (name, phone, balance, type) = (0, 1, 2, 3);
  }
  name ??= 0;
  final out = <ImportRow>[];
  var skipped = 0;
  for (final r in rows.skip(hasHeader ? 1 : 0)) {
    String? at(int? i) => i == null || i >= r.length ? null : r[i].trim();
    final n = at(name) ?? '';
    if (n.isEmpty) {
      skipped++;
      continue;
    }
    final t = _key(at(type) ?? '');
    final kind = _supplierWords.contains(t)
        ? PartyKind.supplier
        : _customerWords.contains(t)
        ? PartyKind.customer
        : null;
    final p = at(phone);
    out.add(
      ImportRow(
        name: n,
        phone: p == null || p.isEmpty ? null : p,
        balance: parseImportAmount(at(balance) ?? ''),
        kind: kind ?? defaultKind,
        kindGiven: kind != null,
      ),
    );
  }
  return (rows: out, skipped: skipped);
}

/// "Rs 1,200.50" → 120050; "(500)", "-500" and "500-" → -50000; "" → 0.
/// Digits of any script.
int parseImportAmount(String raw) {
  var s = _latinDigits(raw.trim());
  if (s.isEmpty) return 0;
  var negative = false;
  if (s.startsWith('(') && s.endsWith(')')) negative = true;
  if (s.startsWith('-') || s.startsWith('−') || s.endsWith('-')) {
    negative = true;
  }
  s = s.replaceAll(RegExp(r'[^0-9.]'), '');
  if (s.isEmpty) return 0;
  final parts = s.split('.');
  final whole = int.tryParse(parts.first.isEmpty ? '0' : parts.first) ?? 0;
  var cents = 0;
  if (parts.length > 1 && parts[1].isNotEmpty) {
    final frac = '${parts[1]}00'.substring(0, 2);
    cents = int.tryParse(frac) ?? 0;
  }
  final v = whole * 100 + cents;
  return negative ? -v : v;
}

String _latinDigits(String s) {
  const zeros = [0x0660, 0x06F0, 0x0966, 0x09E6];
  final out = StringBuffer();
  for (final c in s.runes) {
    final zero = zeros.where((z) => c >= z && c <= z + 9).firstOrNull;
    out.writeCharCode(zero == null ? c : 0x30 + c - zero);
  }
  return out.toString();
}
