import 'package:meta/meta.dart';

import '../db/app_database.dart';

/// One bill line to save with an entry.
@immutable
class ItemDraft {
  const ItemDraft({
    required this.name,
    required this.total,
    this.productId,
    this.qty = 1000,
    this.unit,
    this.unitPrice = 0,
    this.unitCost,
    this.lineSource = LineSource.typed,
  });

  final int? productId;
  final String name;

  /// Thousandths.
  final int qty;
  final String? unit;
  final int unitPrice;
  final int total;
  final int? unitCost;
  final LineSource lineSource;
}

/// Everything needed to write or rewrite an entry.
@immutable
class EntryDraft {
  const EntryDraft({
    required this.businessId,
    required this.kind,
    required this.amount,
    required this.date,
    this.partyId,
    this.note,
    this.dueDate,
    this.accountId,
    this.categoryId,
    this.isSale = false,
    this.photoPath,
    this.thumbPath,
    this.detailsStatus = DetailsStatus.none,
    this.source = EntrySource.manual,
    this.voiceText,
    this.billNo,
    this.items,
  });

  final int businessId;
  final int? partyId;
  final EntryKind kind;
  final int amount;
  final String? note;
  final DateTime date;
  final DateTime? dueDate;
  final int? accountId;
  final int? categoryId;
  final bool isSale;
  final String? photoPath;
  final String? thumbPath;
  final DetailsStatus detailsStatus;
  final EntrySource source;
  final String? voiceText;
  final String? billNo;

  /// Null = leave existing items alone on update.
  final List<ItemDraft>? items;

  /// The draft that would write [e] again (start of an edit).
  factory EntryDraft.fromEntry(Entry e) => EntryDraft(
    businessId: e.businessId,
    partyId: e.partyId,
    kind: e.kind,
    amount: e.amount,
    date: e.date,
    note: e.note,
    dueDate: e.dueDate,
    accountId: e.accountId,
    categoryId: e.categoryId,
    isSale: e.isSale,
    photoPath: e.photoPath,
    thumbPath: e.thumbPath,
    detailsStatus: e.detailsStatus,
    source: e.source,
    voiceText: e.voiceText,
    billNo: e.billNo,
  );

  EntryDraft copyWith({
    int? partyId,
    EntryKind? kind,
    int? amount,
    String? note,
    bool clearNote = false,
    DateTime? date,
    DateTime? dueDate,
    bool clearDueDate = false,
    int? accountId,
    bool clearAccount = false,
    DetailsStatus? detailsStatus,
    List<ItemDraft>? items,
  }) => EntryDraft(
    businessId: businessId,
    partyId: partyId ?? this.partyId,
    kind: kind ?? this.kind,
    amount: amount ?? this.amount,
    note: clearNote ? null : (note ?? this.note),
    date: date ?? this.date,
    dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
    accountId: clearAccount ? null : (accountId ?? this.accountId),
    categoryId: categoryId,
    isSale: isSale,
    photoPath: photoPath,
    thumbPath: thumbPath,
    detailsStatus: detailsStatus ?? this.detailsStatus,
    source: source,
    voiceText: voiceText,
    billNo: billNo,
    items: items ?? this.items,
  );
}
