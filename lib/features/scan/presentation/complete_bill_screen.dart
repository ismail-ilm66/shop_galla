import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/qty.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/bill_photo.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/kind_widgets.dart';
import '../../../shared/widgets/toast.dart';
import '../../bill/presentation/bill_lines.dart';
import '../../parties/application/party_providers.dart';
import '../../products/application/product_providers.dart';
import '../../products/presentation/product_scan_flow.dart';
import '../application/pending_bills.dart';

/// Add details later (brief §7.3 #15, canvas CompleteBill): the photo on
/// top with Zoom, add items by search, "Items Rs X of bill total Rs Y".
/// **The bill total never changes** — items only add detail, move stock
/// and teach products their prices.
class CompleteBillScreen extends ConsumerStatefulWidget {
  const CompleteBillScreen({super.key, required this.entryId});

  final int entryId;

  @override
  ConsumerState<CompleteBillScreen> createState() => _CompleteBillScreenState();
}

class _CompleteBillScreenState extends ConsumerState<CompleteBillScreen> {
  final _search = TextEditingController();
  String _query = '';
  List<BillLine>? _lines;
  bool _changed = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Items already on the bill (a bill completed earlier, or "Later").
  Future<void> _load() async {
    final db = ref.read(databaseProvider);
    final items = await (db.select(
      db.entryItems,
    )..where((i) => i.entryId.equals(widget.entryId))).get();
    final ids = {for (final i in items) ?i.productId};
    final products = ids.isEmpty
        ? const <Product>[]
        : await (db.select(db.products)..where((p) => p.id.isIn(ids))).get();
    final byId = {for (final p in products) p.id: p};
    if (!mounted) return;
    setState(
      () => _lines = [
        for (final i in items)
          if (byId[i.productId] case final p?)
            BillLine(p, qty: i.qty, price: i.unitPrice),
      ],
    );
  }

  int? _priceOf(Product p, bool purchase) {
    final v = purchase ? p.buyPrice : p.unitPrice;
    return v != null && v > 0 ? v : null;
  }

  Future<void> _add(Product p, bool purchase) async {
    final lines = _lines;
    if (lines == null) return;
    unawaited(HapticFeedback.selectionClick());
    _changed = true;
    final i = lines.indexWhere((l) => l.product.id == p.id);
    if (i >= 0) {
      setState(() => lines[i].qty += qtyScale);
      return;
    }
    final price = _priceOf(p, purchase);
    if (price == null) {
      final line = await showLineSheet(
        context,
        BillLine(p, qty: qtyScale, price: 0),
      );
      if (line != null && line.qty > 0) setState(() => lines.add(line));
      return;
    }
    setState(() {
      lines.add(BillLine(p, qty: qtyScale, price: price));
      _search.clear();
      _query = '';
    });
  }

  /// Typed a name that is not a product yet: add it to Products, then
  /// ask its quantity and price.
  Future<void> _addNew(String name, bool purchase) async {
    final repo = ref.read(productRepositoryProvider);
    final id = await repo.add(
      ref.read(businessIdProvider),
      ProductDraft(name: name.trim()),
    );
    final db = ref.read(databaseProvider);
    final p = await (db.select(
      db.products,
    )..where((x) => x.id.equals(id))).getSingle();
    if (!mounted) return;
    setState(() {
      _search.clear();
      _query = '';
    });
    await _add(p, purchase);
  }

  void _step(BillLine l, int by) {
    _changed = true;
    setState(() {
      final next = l.qty + by * qtyScale;
      if (next <= 0) {
        _lines!.remove(l);
      } else {
        l.qty = next;
      }
    });
  }

  Future<void> _tapLine(BillLine l) async {
    final out = await showLineSheet(context, l);
    if (out == null) return;
    _changed = true;
    setState(() {
      if (out.qty <= 0) {
        _lines!.remove(l);
      } else {
        l
          ..qty = out.qty
          ..price = out.price;
      }
    });
  }

  Future<void> _save(Entry e, {required bool done}) async {
    final lines = _lines;
    if (_saving || lines == null) return;
    final purchase = e.kind == EntryKind.bought;
    if (!done && !_changed) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _saving = true);
    await ref.read(ledgerRepositoryProvider).completeDetails(e.id, [
      for (final l in lines) l.toDraft(purchase: purchase),
    ], done: done);
    if (!mounted) return;
    if (done) showToast(context, context.l10n.detailsSaved);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final e = ref.watch(entryProvider(widget.entryId)).value;
    final lines = _lines;
    if (e == null || lines == null) {
      return const Scaffold(body: SizedBox.expand());
    }
    final purchase = e.kind == EntryKind.bought;
    final party = e.partyId == null
        ? null
        : ref.watch(partyProvider(e.partyId!)).value;
    final all = ref.watch(productsProvider).value ?? const <Product>[];
    final aliases = ref.watch(productAliasesProvider).value ?? const {};
    final q = _query.trim();
    final results = q.isEmpty
        ? const <Product>[]
        : searchProducts(all, aliases, q).take(6).toList();
    final exact = results.any((p) => normalizeName(p.name) == normalizeName(q));
    final items = lines.fold(0, (t, l) => t + l.total);
    final left = e.amount - items;
    final kind = party?.kind;

    return PopScope(
      canPop: !_changed || _saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_save(e, done: false));
      },
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          toolbarHeight: 64,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.addBillDetails),
              const SizedBox(height: 4),
              Row(
                children: [
                  if (kind != null)
                    KindChip(
                      kind: kind,
                      label: (kind.isCustomer ? l10n.customer : l10n.supplier)
                          .toUpperCase(),
                    )
                  else
                    _CashChip(label: l10n.cashSaleCaps),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      [?party?.name, shortDate(l10n, e.date)].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            if (e.photoPath != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: BillPhotoBox(path: e.photoPath!),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.itemsOfTotal(
                            fmt.format(items),
                            fmt.format(e.amount),
                          ),
                          key: const Key('itemsOfTotal'),
                          style: const TextStyle(fontSize: 13.5),
                        ),
                      ),
                      Text(
                        left >= 0
                            ? l10n.amountLeft(fmt.format(left))
                            : l10n.amountOver(fmt.format(-left)),
                        key: const Key('billLeft'),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: left >= 0 ? AppColors.green : AppColors.amber,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: e.amount <= 0
                          ? 0
                          : (items / e.amount).clamp(0, 1).toDouble(),
                      minHeight: 8,
                      color: left >= 0 ? AppColors.green : AppColors.amber,
                      backgroundColor: AppColors.separator,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: TextField(
                key: const Key('detailSearch'),
                controller: _search,
                onChanged: (v) => setState(() => _query = v),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.addItemSearch,
                  prefixIcon: const Icon(Icons.add_rounded),
                  suffixIcon: IconButton(
                    key: const Key('detailScanCode'),
                    tooltip: l10n.scanBarcode,
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                    onPressed: () async {
                      final p = await scanProductCode(context, ref);
                      if (p != null && mounted) await _add(p, purchase);
                    },
                  ),
                ),
              ),
            ),
            if (q.isNotEmpty)
              AppCard(
                child: Column(
                  children: [
                    for (final p in results)
                      ProductResultRow(
                        product: p,
                        query: q,
                        fmt: fmt,
                        purchase: purchase,
                        onAdd: () => _add(p, purchase),
                      ),
                    if (!exact)
                      ListTile(
                        key: const Key('detailAddNew'),
                        leading: const Icon(
                          Icons.add_circle_outline_rounded,
                          color: AppColors.indigo,
                        ),
                        title: Text(l10n.newProductNamed(q)),
                        onTap: () => _addNew(q, purchase),
                      ),
                  ],
                ),
              ),
            if (lines.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 7),
                child: Text(
                  l10n.itemsCaps(lines.length),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                    color: AppColors.muted,
                  ),
                ),
              ),
              AppCard(
                child: Column(
                  children: [
                    for (final (i, l) in lines.indexed) ...[
                      if (i > 0)
                        const Divider(
                          height: 1,
                          indent: 14,
                          color: AppColors.separator,
                        ),
                      BillLineRow(
                        key: ValueKey('detailLine${l.product.id}'),
                        line: l,
                        fmt: fmt,
                        onLess: () => _step(l, -1),
                        onMore: () => _step(l, 1),
                        onTap: () => _tapLine(l),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 16,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.billTotalStays(fmt.format(e.amount)),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.cardBorder)),
          ),
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            12 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: BigButton(
                  key: const Key('detailLater'),
                  label: l10n.later,
                  color: Colors.white,
                  foreground: AppColors.ink,
                  border: AppColors.cardBorder,
                  onPressed: _saving ? null : () => _save(e, done: false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: BigButton(
                  key: const Key('detailSave'),
                  icon: Icons.check_rounded,
                  label: l10n.saveDetails,
                  color: AppColors.indigo,
                  onPressed: _saving || lines.isEmpty
                      ? null
                      : () => _save(e, done: true),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CashChip extends StatelessWidget {
  const _CashChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    height: 26,
    padding: const EdgeInsets.symmetric(horizontal: 9),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppColors.green,
      borderRadius: BorderRadius.circular(13),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.6,
      ),
    ),
  );
}
