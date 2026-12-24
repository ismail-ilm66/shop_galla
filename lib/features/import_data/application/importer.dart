import 'dart:convert';
import 'dart:isolate';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/party_kind.dart';
import '../../../core/region/phone.dart';
import '../../../core/share/xlsx_reader.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/shop_repository.dart';
import 'import_table.dart';

typedef PickedFile = ({String name, List<int> bytes});

/// The system file picker: a .csv or .xlsx. Null when cancelled.
final importFilePickerProvider = Provider<Future<PickedFile?> Function()>(
  (ref) => () async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['csv', 'xlsx', 'txt'],
    );
    if (files.isEmpty) return null;
    final f = files.first;
    return (name: f.name, bytes: await f.readAsBytes());
  },
);

/// Reads a picked file off the UI isolate (brief §4.2). Throws
/// [FormatException] when it isn't a CSV or Excel file.
Future<ImportTable> readImportFile(
  PickedFile file, {
  PartyKind defaultKind = PartyKind.customer,
}) {
  final name = file.name.toLowerCase();
  final bytes = file.bytes;
  return Isolate.run(() {
    final table = name.endsWith('.xlsx')
        ? readXlsxRows(bytes)
        : parseCsv(utf8.decode(bytes, allowMalformed: true));
    return parseImportTable(table, defaultKind: defaultKind);
  });
}

/// Marks rows already in Galla (same phone; or same name when there's no
/// phone to compare) and repeats within [rows].
void markDuplicates(List<ImportRow> rows, List<Party> existing, String dial) {
  final phones = {for (final p in existing) ?p.phone};
  final names = {for (final p in existing) p.name.trim().toLowerCase()};
  for (final r in rows) {
    final phone = r.phone == null ? null : Phone.toE164(r.phone!, dial);
    final name = r.name.trim().toLowerCase();
    r.duplicate = phone != null ? phones.contains(phone) : names.contains(name);
    if (phone != null) phones.add(phone);
    names.add(name);
  }
}

/// Adds the rows that aren't duplicates, all or nothing. Balances become
/// opening entries marked as imported. Returns how many were added.
Future<int> importRows(
  AppDatabase db,
  ShopRepository shop, {
  required int businessId,
  required List<ImportRow> rows,
  required String dial,
  DateTime? now,
}) => db.transaction(() async {
  var added = 0;
  for (final r in rows) {
    if (r.duplicate) continue;
    await shop.addParty(
      businessId: businessId,
      kind: r.kind,
      name: r.name,
      phone: r.phone == null ? null : Phone.toE164(r.phone!, dial),
      openingBalance: r.balance,
      openingDate: now ?? DateTime.now(),
      source: EntrySource.import,
    );
    added++;
  }
  return added;
});
