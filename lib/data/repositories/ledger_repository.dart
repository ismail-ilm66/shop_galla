import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../db/app_database.dart';
import '../db/effects.dart';
import 'entry_draft.dart';

export 'entry_draft.dart';

/// All writes that move money. Every method runs in one transaction and
/// updates the stored party / account balances together with the entry
/// (brief §4.3, §8, §9).
class LedgerRepository {
  LedgerRepository(this.db, {this.device = 'phone'});

  final AppDatabase db;
  final String device;

  static const trashDays = 30;

  // ---------------------------------------------------------------- create

  Future<int> addEntry(EntryDraft d) => db.transaction(() async {
    _validate(d);
    final id = await db.into(db.entries).insert(_companion(d));
    if (d.items != null) await _writeItems(id, d.items!);
    final e = await _entry(id);
    await _apply(e, 1);
    await _learn(e);
    if (d.dueDate != null && d.partyId != null) {
      await (db.update(db.parties)..where((p) => p.id.equals(d.partyId!)))
          .write(PartiesCompanion(dueDate: Value(d.dueDate)));
    }
    await _refreshParty(e.partyId);
    return id;
  });

  /// A move between accounts: two linked entries (+ a "Bank charges"
  /// expense when [fee] > 0), all sharing one `transferId` (brief §9).
  Future<String> addTransfer({
    required int businessId,
    required int fromAccountId,
    required int toAccountId,
    required int amount,
    required DateTime date,
    int fee = 0,
    int? feeCategoryId,
    String? note,
  }) => db.transaction(() async {
    if (fromAccountId == toAccountId) {
      throw ArgumentError('Cannot move money to the same account');
    }
    final transferId = const Uuid().v4();
    Future<void> add(EntryKind kind, int account, int value, {int? cat}) async {
      final id = await db
          .into(db.entries)
          .insert(
            _companion(
              EntryDraft(
                businessId: businessId,
                kind: kind,
                amount: value,
                date: date,
                note: note,
                accountId: account,
                categoryId: cat,
              ),
            ).copyWith(transferId: Value(transferId)),
          );
      await _apply(await _entry(id), 1);
    }

    await add(EntryKind.transferOut, fromAccountId, amount);
    await add(EntryKind.transferIn, toAccountId, amount);
    if (fee > 0) {
      await add(EntryKind.expense, fromAccountId, fee, cat: feeCategoryId);
    }
    return transferId;
  });

  // ---------------------------------------------------------------- update

  /// Rewrites entry [id]: reverses its old effect, applies the new one and
  /// logs every changed field in `entry_history`.
  Future<void> updateEntry(int id, EntryDraft d) => db.transaction(() async {
    _validate(d);
    final old = await _entry(id);
    if (old.deletedAt != null) throw StateError('Entry $id is in Trash');
    await _apply(old, -1);
    await (db.update(db.entries)..where((e) => e.id.equals(id))).write(
      _companion(d).copyWith(
        updatedAt: Value(DateTime.now()),
        createdAt: const Value.absent(),
      ),
    );
    if (d.items != null) {
      await (db.delete(db.entryItems)..where((i) => i.entryId.equals(id))).go();
      await _writeItems(id, d.items!);
    }
    final now = await _entry(id);
    await _apply(now, 1);
    await _logChanges(old, now);
    if (old.partyId != now.partyId) await _refreshParty(old.partyId);
    if (d.dueDate != null && d.partyId != null) {
      await (db.update(db.parties)..where((p) => p.id.equals(d.partyId!)))
          .write(PartiesCompanion(dueDate: Value(d.dueDate)));
    }
    await _refreshParty(now.partyId);
  });

  /// Items for a bill saved with total + photo (brief §8 Bills to
  /// complete). The total never changes; the items move stock and teach
  /// products their prices. [done] marks the bill complete.
  Future<void> completeDetails(
    int id,
    List<ItemDraft> items, {
    bool done = true,
  }) => db.transaction(() async {
    final old = await _entry(id);
    if (old.deletedAt != null) throw StateError('Entry $id is in Trash');
    // Stock only: the balance part of _apply cancels out (same amount).
    await _apply(old, -1);
    await (db.delete(db.entryItems)..where((i) => i.entryId.equals(id))).go();
    await _writeItems(id, items);
    await (db.update(db.entries)..where((e) => e.id.equals(id))).write(
      EntriesCompanion(
        detailsStatus: Value(
          done || old.detailsStatus == DetailsStatus.complete
              ? DetailsStatus.complete
              : DetailsStatus.pending,
        ),
        updatedAt: Value(DateTime.now()),
      ),
    );
    final now = await _entry(id);
    await _apply(now, 1);
    // Learn once, when the bill is finished (sales count stays right).
    if (done && old.detailsStatus != DetailsStatus.complete) {
      await _learn(now);
    }
  });

  /// Updates fields that never move money (note, photo, details status…).
  Future<void> updateDetails(
    int id, {
    String? note,
    DetailsStatus? detailsStatus,
    String? photoPath,
    String? thumbPath,
  }) => db.transaction(() async {
    final old = await _entry(id);
    await (db.update(db.entries)..where((e) => e.id.equals(id))).write(
      EntriesCompanion(
        note: note == null ? const Value.absent() : Value(note),
        detailsStatus: detailsStatus == null
            ? const Value.absent()
            : Value(detailsStatus),
        photoPath: photoPath == null ? const Value.absent() : Value(photoPath),
        thumbPath: thumbPath == null ? const Value.absent() : Value(thumbPath),
        updatedAt: Value(DateTime.now()),
      ),
    );
    await _logChanges(old, await _entry(id));
  });

  // ---------------------------------------------------------- delete/trash

  /// Moves an entry (and every entry of the same transfer) to Trash.
  /// Returns the ids moved, for Undo.
  Future<List<int>> deleteEntry(int id) => db.transaction(() async {
    final group = await _group(id);
    final now = DateTime.now();
    for (final e in group.where((e) => e.deletedAt == null)) {
      await _apply(e, -1);
      await (db.update(db.entries)..where((x) => x.id.equals(e.id))).write(
        EntriesCompanion(deletedAt: Value(now)),
      );
      await _log(e.id, 'deleted', null, now.toIso8601String());
      await _refreshParty(e.partyId);
    }
    return [for (final e in group) e.id];
  });

  /// Undo right after saving: reverses and removes a new entry for good
  /// (it never reaches Trash, and it has no history yet).
  Future<void> discardNew(int id) => db.transaction(() async {
    final e = await _entry(id);
    if (e.deletedAt == null) await _apply(e, -1);
    await (db.delete(db.entryItems)..where((i) => i.entryId.equals(id))).go();
    await (db.delete(db.entryHistory)..where((h) => h.entryId.equals(id))).go();
    await (db.delete(db.entries)..where((x) => x.id.equals(id))).go();
    await _refreshParty(e.partyId);
  });

  /// Brings entries back from Trash (Undo or Restore).
  Future<void> restoreEntries(Iterable<int> ids) => db.transaction(() async {
    final all = <int>{};
    for (final id in ids) {
      all.addAll((await _group(id)).map((e) => e.id));
    }
    for (final id in all) {
      final e = await _entry(id);
      if (e.deletedAt == null) continue;
      await (db.update(db.entries)..where((x) => x.id.equals(id))).write(
        const EntriesCompanion(deletedAt: Value(null)),
      );
      await _apply(e, 1);
      await _log(id, 'restored', null, null);
      await _refreshParty(e.partyId);
    }
  });

  /// Removes Trash older than [trashDays]. History rows stay (brief §9).
  Future<int> purgeTrash({DateTime? now}) => db.transaction(() async {
    final cutoff = (now ?? DateTime.now()).subtract(
      const Duration(days: trashDays),
    );
    final old = await (db.select(
      db.entries,
    )..where((e) => e.deletedAt.isSmallerThanValue(cutoff))).get();
    if (old.isEmpty) return 0;
    final ids = old.map((e) => e.id).toList();
    await (db.delete(db.entryItems)..where((i) => i.entryId.isIn(ids))).go();
    await (db.delete(db.entries)..where((e) => e.id.isIn(ids))).go();
    return ids.length;
  });

  // ------------------------------------------------------------ integrity

  /// Recalculates every stored balance from the entries. Used after a
  /// restore and by tests; normal writes never need it.
  Future<void> recomputeBalances() => db.transaction(() async {
    await db.customUpdate(
      'UPDATE parties SET balance = COALESCE((SELECT SUM(${Effects.partySql}) '
      'FROM entries WHERE entries.party_id = parties.id '
      'AND entries.deleted_at IS NULL), 0)',
      updates: {db.parties},
    );
    await db.customUpdate(
      'UPDATE accounts SET balance = COALESCE((SELECT SUM(${Effects.accountSql}) '
      'FROM entries WHERE entries.account_id = accounts.id '
      'AND entries.deleted_at IS NULL '
      "AND NOT (entries.kind = 'opening' AND entries.party_id IS NOT NULL)), 0)",
      updates: {db.accounts},
    );
  });

  // -------------------------------------------------------------- helpers

  void _validate(EntryDraft d) {
    if (d.kind != EntryKind.opening && d.amount <= 0) {
      throw ArgumentError.value(d.amount, 'amount', 'must be > 0');
    }
    if (d.kind.isPartyKind && d.partyId == null) {
      throw ArgumentError('${d.kind} needs a party');
    }
  }

  EntriesCompanion _companion(EntryDraft d) => EntriesCompanion.insert(
    businessId: d.businessId,
    partyId: Value(d.partyId),
    kind: d.kind,
    amount: d.amount,
    note: Value(_blankToNull(d.note)),
    date: d.date,
    dueDate: Value(d.dueDate),
    accountId: Value(d.accountId),
    categoryId: Value(d.categoryId),
    isSale: Value(d.isSale),
    photoPath: Value(d.photoPath),
    thumbPath: Value(d.thumbPath),
    detailsStatus: Value(d.detailsStatus),
    source: Value(d.source),
    voiceText: Value(d.voiceText),
    billNo: Value(d.billNo),
  );

  static String? _blankToNull(String? s) =>
      s == null || s.trim().isEmpty ? null : s.trim();

  Future<void> _writeItems(int entryId, List<ItemDraft> items) async {
    for (final i in items) {
      await db
          .into(db.entryItems)
          .insert(
            EntryItemsCompanion.insert(
              entryId: entryId,
              productId: Value(i.productId),
              name: i.name,
              qty: Value(i.qty),
              unit: Value(i.unit),
              unitPrice: Value(i.unitPrice),
              total: i.total,
              unitCost: Value(i.unitCost),
              lineSource: Value(i.lineSource),
            ),
          );
    }
  }

  Future<Entry> _entry(int id) =>
      (db.select(db.entries)..where((e) => e.id.equals(id))).getSingle();

  Future<List<Entry>> _group(int id) async {
    final e = await _entry(id);
    if (e.transferId == null) return [e];
    return (db.select(
      db.entries,
    )..where((x) => x.transferId.equals(e.transferId!))).get();
  }

  /// Stock moves with bill lines: a sale (udhaar given, cash sale) takes
  /// it out, a purchase (bought from a supplier) puts it in. Null for
  /// entries that leave stock alone.
  static int? _stockSign(Entry e) => switch (e.kind) {
    EntryKind.gave => -1,
    EntryKind.cashIn when e.isSale => -1,
    EntryKind.bought => 1,
    _ => null,
  };

  Future<List<EntryItem>> _items(int entryId) => (db.select(
    db.entryItems,
  )..where((i) => i.entryId.equals(entryId) & i.productId.isNotNull())).get();

  /// A new bill teaches its products: latest sell price, sales count and
  /// last sale (sales), or the buy price (purchases) (brief 7.13.6).
  Future<void> _learn(Entry e) async {
    final dir = _stockSign(e);
    if (dir == null) return;
    for (final i in await _items(e.id)) {
      if (dir < 0) {
        await db.customUpdate(
          'UPDATE products SET sold_count = sold_count + 1, '
          'last_sold_at = CASE WHEN last_sold_at IS NULL '
          'OR last_sold_at < ?1 THEN ?1 ELSE last_sold_at END, '
          'unit_price = CASE WHEN ?2 > 0 THEN ?2 ELSE unit_price END '
          'WHERE id = ?3',
          variables: [
            Variable.withDateTime(e.date),
            Variable.withInt(i.unitPrice),
            Variable.withInt(i.productId!),
          ],
          updates: {db.products},
          updateKind: UpdateKind.update,
        );
      } else if (i.unitPrice > 0) {
        await db.customUpdate(
          'UPDATE products SET buy_price = ? WHERE id = ?',
          variables: [
            Variable.withInt(i.unitPrice),
            Variable.withInt(i.productId!),
          ],
          updates: {db.products},
          updateKind: UpdateKind.update,
        );
      }
    }
  }

  /// Applies (sign = 1) or reverses (sign = −1) an entry's balance effect,
  /// and its lines' effect on stock.
  Future<void> _apply(Entry e, int sign) async {
    final dir = _stockSign(e);
    if (dir != null) {
      for (final i in await _items(e.id)) {
        await db.customUpdate(
          'UPDATE products SET stock = stock + ? '
          'WHERE id = ? AND stock IS NOT NULL',
          variables: [
            Variable.withInt(i.qty * dir * sign),
            Variable.withInt(i.productId!),
          ],
          updates: {db.products},
          updateKind: UpdateKind.update,
        );
      }
    }
    if (e.partyId != null) {
      final delta = Effects.party(e.kind, e.amount) * sign;
      if (delta != 0) {
        await db.customUpdate(
          'UPDATE parties SET balance = balance + ? WHERE id = ?',
          variables: [Variable.withInt(delta), Variable.withInt(e.partyId!)],
          updates: {db.parties},
          updateKind: UpdateKind.update,
        );
      }
    }
    final isPartyOpening = e.kind == EntryKind.opening && e.partyId != null;
    if (e.accountId != null && !isPartyOpening) {
      final delta = Effects.account(e.kind, e.amount) * sign;
      await db.customUpdate(
        'UPDATE accounts SET balance = balance + ? WHERE id = ?',
        variables: [Variable.withInt(delta), Variable.withInt(e.accountId!)],
        updates: {db.accounts},
        updateKind: UpdateKind.update,
      );
    }
  }

  /// Keeps `last_entry_at` current and clears the due date once paid up.
  Future<void> _refreshParty(int? partyId) async {
    if (partyId == null) return;
    await db.customUpdate(
      'UPDATE parties SET last_entry_at = (SELECT MAX(date) FROM entries '
      'WHERE party_id = ?1 AND deleted_at IS NULL), '
      'due_date = CASE WHEN balance <= 0 THEN NULL ELSE due_date END '
      'WHERE id = ?1',
      variables: [Variable.withInt(partyId)],
      updates: {db.parties},
      updateKind: UpdateKind.update,
    );
  }

  Future<void> _logChanges(Entry a, Entry b) async {
    String? d(DateTime? t) => t?.toIso8601String();
    final pairs = <String, (String?, String?)>{
      'amount': ('${a.amount}', '${b.amount}'),
      'kind': (a.kind.name, b.kind.name),
      'note': (a.note, b.note),
      'date': (d(a.date), d(b.date)),
      'dueDate': (d(a.dueDate), d(b.dueDate)),
      'partyId': (a.partyId?.toString(), b.partyId?.toString()),
      'accountId': (a.accountId?.toString(), b.accountId?.toString()),
      'detailsStatus': (a.detailsStatus.name, b.detailsStatus.name),
      'photoPath': (a.photoPath, b.photoPath),
    };
    for (final MapEntry(key: field, value: (before, after)) in pairs.entries) {
      if (before != after) await _log(a.id, field, before, after);
    }
  }

  Future<void> _log(int entryId, String field, String? from, String? to) => db
      .into(db.entryHistory)
      .insert(
        EntryHistoryCompanion.insert(
          entryId: entryId,
          field: field,
          oldValue: Value(from),
          newValue: Value(to),
          device: Value(device),
        ),
      );
}
