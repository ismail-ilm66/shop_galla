import 'package:drift/drift.dart' show BooleanExpressionOperators;

import '../../../core/domain/party_kind.dart';
import '../../../core/photos/photo_store.dart';
import '../../../core/region/phone.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/ledger_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/repositories/shop_repository.dart';
import '../../products/application/product_providers.dart' show normalizeName;
import '../data/bill_parser.dart';

/// The party a bill names: same phone, or the same name (one containing
/// the other for longer names).
Party? matchParty(List<Party> parties, String? name, String? phoneE164) {
  if (phoneE164 != null) {
    for (final p in parties) {
      if (p.phone == phoneE164) return p;
    }
  }
  final n = name == null ? '' : normalizeName(name).replaceAll(' ', '');
  if (n.length < 3) return null;
  for (final p in parties) {
    if (normalizeName(p.name).replaceAll(' ', '') == n) return p;
  }
  if (n.length < 6) return null;
  for (final p in parties) {
    final m = normalizeName(p.name).replaceAll(' ', '');
    if (m.length >= 6 && (m.contains(n) || n.contains(m))) return p;
  }
  return null;
}

/// A product with this name or other name, if any.
Product? matchProduct(
  List<Product> products,
  Map<int, List<ProductAlias>> aliases,
  ParsedItem item,
) {
  final names = {normalizeName(item.name), normalizeName(item.raw)};
  for (final p in products) {
    if (names.contains(normalizeName(p.name))) return p;
    for (final a in aliases[p.id] ?? const <ProductAlias>[]) {
      if (names.contains(normalizeName(a.aliasText))) return p;
    }
  }
  return null;
}

/// Saves a bill read from a photo (canvas BillReview): the party (new ones
/// added to the list), new products with their rates, the bill with its
/// lines (complete when the lines add up to the total), what was paid at
/// the counter, and the pay-by date. Returns the bill's entry id.
class ScannedBillSaver {
  ScannedBillSaver({
    required this.db,
    required this.ledger,
    required this.shop,
    required this.products,
  });

  final AppDatabase db;
  final LedgerRepository ledger;
  final ShopRepository shop;
  final ProductRepository products;

  Future<int> save({
    required int businessId,
    required bool supplier,
    int? partyId,
    required String partyName,
    String? phone,
    required String dialCode,
    required int total,
    int paid = 0,
    List<ParsedItem> items = const [],
    StoredPhoto? photo,
    String? billNo,
    DateTime? billDate,
    DateTime? payBy,
    required DateTime now,
    required String paidNote,
  }) async {
    final kind = supplier ? PartyKind.supplier : PartyKind.customer;
    final party =
        partyId ??
        await shop.addParty(
          businessId: businessId,
          kind: kind,
          name: partyName,
          phone: phone == null ? null : Phone.toE164(phone, dialCode),
        );

    final lines = <ItemDraft>[];
    if (items.isNotEmpty) {
      final all =
          await (db.select(db.products)..where(
                (p) => p.businessId.equals(businessId) & p.deletedAt.isNull(),
              ))
              .get();
      final aliases = <int, List<ProductAlias>>{};
      for (final a in await db.select(db.productAliases).get()) {
        (aliases[a.productId] ??= []).add(a);
      }
      for (final i in items) {
        final match = matchProduct(all, aliases, i);
        final id =
            match?.id ??
            await products.add(
              businessId,
              ProductDraft(
                name: i.name,
                buyPrice: supplier ? i.rate : null,
                unitPrice: supplier ? null : i.rate,
                // Bought now: stock starts here and the bill puts it in.
                stock: supplier ? 0 : null,
              ),
              source: ProductSource.scan,
            );
        lines.add(
          ItemDraft(
            productId: id,
            name: match?.name ?? i.name,
            qty: i.qty,
            unit: match?.unit ?? 'piece',
            unitPrice: i.rate,
            total: i.amount,
            unitCost: supplier ? i.rate : match?.buyPrice,
            lineSource: LineSource.scan,
          ),
        );
      }
    }
    final sum = lines.fold(0, (s, l) => s + l.total);
    final match = lines.isNotEmpty && (sum - total).abs() <= _tolerance(total);

    // A recent bill keeps its date; an old or misread one is dated today.
    final day = billDate;
    final date =
        day != null &&
            !day.isAfter(now) &&
            now.difference(day) <= const Duration(days: 30)
        ? DateTime(day.year, day.month, day.day, now.hour, now.minute)
        : now;
    final id = await ledger.addEntry(
      EntryDraft(
        businessId: businessId,
        partyId: party,
        kind: supplier ? EntryKind.bought : EntryKind.gave,
        amount: total,
        date: date,
        billNo: billNo,
        photoPath: photo?.photo,
        thumbPath: photo?.thumb,
        dueDate: payBy != null && payBy.isAfter(now) ? payBy : null,
        detailsStatus: match ? DetailsStatus.complete : DetailsStatus.pending,
        items: lines.isEmpty ? null : lines,
        source: EntrySource.scan,
      ),
    );
    if (paid > 0 && paid <= total) {
      final cash = await shop.cashAccount(businessId);
      await ledger.addEntry(
        EntryDraft(
          businessId: businessId,
          partyId: party,
          kind: supplier ? EntryKind.paid : EntryKind.got,
          accountId: cash.id,
          amount: paid,
          date: date.add(const Duration(seconds: 1)),
          note: paidNote,
          source: EntrySource.scan,
        ),
      );
    }
    return id;
  }

  static int _tolerance(int total) => total ~/ 100 < 100 ? 100 : total ~/ 100;
}
