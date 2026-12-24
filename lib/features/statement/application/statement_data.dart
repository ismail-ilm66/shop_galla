import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart';
import '../../../data/db/effects.dart';

/// One row of the statement table.
class StatementLine {
  const StatementLine({
    required this.entry,
    required this.details,
    required this.up,
    required this.down,
    required this.running,
  });

  final Entry entry;

  /// Items, note, or "Payment · JazzCash". Empty means "use the kind".
  final String details;

  /// Raises what the party owes (Gave / Bought), or 0.
  final int up;

  /// Lowers it (Got / Paid), or 0.
  final int down;

  /// Balance after this row.
  final int running;
}

/// A bill photo, decoded for the page.
class StatementPhoto {
  const StatementPhoto(this.entry, this.image);
  final Entry entry;
  final ui.Image image;
}

/// Everything a party statement shows (brief §7.1 #17, §10.2), read once
/// for one date range.
class StatementData {
  const StatementData({
    required this.business,
    required this.party,
    required this.from,
    required this.to,
    required this.opening,
    required this.lines,
    required this.payTo,
    required this.edits,
    required this.photoCount,
    this.photos = const [],
  });

  final Business business;
  final Party party;

  /// First and last day (inclusive).
  final DateTime from;
  final DateTime to;

  /// Balance before [from].
  final int opening;
  final List<StatementLine> lines;
  final List<String> payTo;

  /// Changes made to these entries after they were saved, oldest first.
  final List<(EntryChange, Entry)> edits;

  /// Entries in range with a bill photo (shown or not).
  final int photoCount;
  final List<StatementPhoto> photos;

  int get up => lines.fold(0, (s, l) => s + l.up);
  int get down => lines.fold(0, (s, l) => s + l.down);
  int get closing => lines.isEmpty ? opening : lines.last.running;

  static Future<StatementData> load(
    AppDatabase db, {
    required int partyId,
    required DateTime from,
    required DateTime to,
    bool photos = false,
    String Function(String account)? paymentVia,

    /// Finds a stored photo (paths in the DB are relative to the app
    /// folder).
    Future<File> Function(String path)? photoFile,
  }) async {
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day + 1);
    final party = await (db.select(
      db.parties,
    )..where((p) => p.id.equals(partyId))).getSingle();
    final business = await (db.select(
      db.businesses,
    )..where((b) => b.id.equals(party.businessId))).getSingle();
    final before = await db
        .customSelect(
          'SELECT COALESCE(SUM(${Effects.partySql}), 0) AS b FROM entries '
          'WHERE party_id = ? AND deleted_at IS NULL AND date < ?',
          variables: [Variable.withInt(partyId), Variable.withDateTime(start)],
        )
        .getSingle();
    final opening = before.read<int>('b');
    final entries =
        await (db.select(db.entries)
              ..where(
                (e) =>
                    e.partyId.equals(partyId) &
                    e.deletedAt.isNull() &
                    e.date.isBiggerOrEqualValue(start) &
                    e.date.isSmallerThanValue(end),
              )
              ..orderBy([
                (e) => OrderingTerm.asc(e.date),
                (e) => OrderingTerm.asc(e.id),
              ]))
            .get();
    final ids = [for (final e in entries) e.id];
    final items = ids.isEmpty
        ? const <EntryItem>[]
        : await (db.select(
            db.entryItems,
          )..where((i) => i.entryId.isIn(ids))).get();
    final accounts = await (db.select(
      db.accounts,
    )..where((a) => a.businessId.equals(party.businessId))).get();
    final accountName = {for (final a in accounts) a.id: a.name};

    var running = opening;
    final lines = <StatementLine>[];
    for (final e in entries) {
      final effect = Effects.party(e.kind, e.amount);
      running += effect;
      final names = [
        for (final i in items)
          if (i.entryId == e.id) i.name,
      ];
      final note = e.note?.trim() ?? '';
      final account = accountName[e.accountId];
      final details = names.isNotEmpty
          ? names.join(', ')
          : note.isNotEmpty
          ? note
          : (effect < 0 && account != null && paymentVia != null)
          ? paymentVia(account)
          : '';
      lines.add(
        StatementLine(
          entry: e,
          details: details,
          up: effect > 0 ? effect : 0,
          down: effect < 0 ? -effect : 0,
          running: running,
        ),
      );
    }

    final changes = ids.isEmpty
        ? const <EntryChange>[]
        : await (db.select(db.entryHistory)
                ..where(
                  (h) =>
                      h.entryId.isIn(ids) &
                      h.field.isNotIn(const ['deleted', 'restored']),
                )
                ..orderBy([(h) => OrderingTerm.asc(h.changedAt)]))
              .get();
    final byId = {for (final e in entries) e.id: e};

    final withPhoto = [
      for (final e in entries)
        if (e.photoPath != null) e,
    ];
    final decoded = <StatementPhoto>[];
    if (photos) {
      for (final e in withPhoto) {
        final img = await _decode(
          photoFile == null
              ? File(e.photoPath!)
              : await photoFile(e.photoPath!),
        );
        if (img != null) decoded.add(StatementPhoto(e, img));
      }
    }

    return StatementData(
      business: business,
      party: party,
      from: start,
      to: DateTime(to.year, to.month, to.day),
      opening: opening,
      lines: lines,
      payTo: [
        for (final a in accounts)
          if (a.showOnSlips && a.archivedAt == null)
            a.last4 == null ? a.name : '${a.name} ****${a.last4}',
      ],
      edits: [for (final c in changes) (c, byId[c.entryId]!)],
      photoCount: withPhoto.length,
      photos: decoded,
    );
  }

  static Future<ui.Image?> _decode(File f) async {
    if (!f.existsSync()) return null;
    try {
      final codec = await ui.instantiateImageCodec(
        await f.readAsBytes(),
        targetWidth: 900,
      );
      return (await codec.getNextFrame()).image;
    } on Exception {
      return null;
    }
  }
}
