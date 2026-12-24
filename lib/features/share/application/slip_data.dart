import 'dart:io';
import 'dart:ui' as ui;

import 'package:path/path.dart' as p;

import 'package:drift/drift.dart';

import '../../../core/photos/photo_store.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/effects.dart';

/// Everything one entry slip shows (brief §7.1 #16), read once.
class SlipData {
  const SlipData({
    required this.business,
    required this.entry,
    required this.party,
    required this.before,
    required this.after,
    required this.payTo,
    this.items = const [],
    this.qr,
  });

  final Business business;
  final Entry entry;
  final Party party;

  /// The party's balance just before and just after this entry (by date,
  /// so an old entry shows the balance of its own day).
  final int before;
  final int after;

  /// Accounts marked "show on slips": "Meezan Bank ****4417".
  final List<String> payTo;
  final List<EntryItem> items;

  /// The payment QR picture, decoded (null when not set).
  final ui.Image? qr;

  /// "E-0912".
  String get number => 'E-${entry.id.toString().padLeft(4, '0')}';

  static Future<SlipData> load(
    AppDatabase db,
    int entryId, {
    PhotoStore? photos,
  }) async {
    final e = await (db.select(
      db.entries,
    )..where((x) => x.id.equals(entryId))).getSingle();
    final party = await (db.select(
      db.parties,
    )..where((p) => p.id.equals(e.partyId!))).getSingle();
    final business = await (db.select(
      db.businesses,
    )..where((b) => b.id.equals(e.businessId))).getSingle();
    final row = await db
        .customSelect(
          'SELECT COALESCE(SUM(${Effects.partySql}), 0) AS b FROM entries '
          'WHERE party_id = ? AND deleted_at IS NULL '
          'AND (date < ? OR (date = ? AND id <= ?))',
          variables: [
            Variable.withInt(party.id),
            Variable.withDateTime(e.date),
            Variable.withDateTime(e.date),
            Variable.withInt(e.id),
          ],
        )
        .getSingle();
    final after = e.deletedAt == null
        ? row.read<int>('b')
        : row.read<int>('b') + Effects.party(e.kind, e.amount);
    final accounts =
        await (db.select(db.accounts)..where(
              (a) =>
                  a.businessId.equals(e.businessId) &
                  a.showOnSlips.equals(true) &
                  a.archivedAt.isNull(),
            ))
            .get();
    final items = await (db.select(
      db.entryItems,
    )..where((i) => i.entryId.equals(e.id))).get();
    return SlipData(
      business: business,
      entry: e,
      party: party,
      before: after - Effects.party(e.kind, e.amount),
      after: after,
      payTo: [
        for (final a in accounts)
          a.last4 == null ? a.name : '${a.name} ****${a.last4}',
      ],
      items: items,
      qr: await _decode(business.paymentQrPath, photos ?? PhotoStore()),
    );
  }

  static Future<ui.Image?> _decode(String? path, PhotoStore photos) async {
    if (path == null) return null;
    // Stored relative to the photo folder (Settings → Payment QR).
    final f = p.isAbsolute(path) ? File(path) : await photos.file(path);
    if (!f.existsSync()) return null;
    final codec = await ui.instantiateImageCodec(
      await f.readAsBytes(),
      targetWidth: 360,
    );
    return (await codec.getNextFrame()).image;
  }
}
