import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../core/domain/party_kind.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/fixed_point.dart';
import '../../../core/money/money_format.dart';
import '../../../core/money/qty.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/entry_draft.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../shared/widgets/amount_field.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/discard_guard.dart';
import '../../../shared/widgets/kind_widgets.dart';
import '../../../shared/widgets/party_avatar.dart';
import '../../entries/application/entry_rules.dart';
import '../../entries/application/saved_entry.dart';
import '../../entries/presentation/over_limit_sheet.dart';
import '../../parties/application/party_providers.dart';
import '../../products/application/product_providers.dart';
import '../../products/presentation/product_text.dart';
import 'customer_picker.dart';

/// One line of the bill.
class BillLine {
  BillLine(this.product, {required this.qty, required this.price});

  final Product product;

  /// Thousandths.
  int qty;

  /// Paisa per 1 unit.
  int price;

  int get total => (price * qty / qtyScale).round();

  ItemDraft toDraft() => ItemDraft(
    productId: product.id,
    name: product.name,
    qty: qty,
    unit: product.unit,
    unitPrice: price,
    total: total,
    unitCost: product.buyPrice,
    lineSource: LineSource.list,
  );
}

/// Bill from product list (brief §7.6 #21, canvas PickItems): search, add
/// with a stepper, total, then **Udhaar** (to the customer's khata) or
/// **Cash sale** (to the Cash book).
class BillScreen extends ConsumerStatefulWidget {
  const BillScreen({super.key, this.partyId});

  /// The customer, when opened from their ledger.
  final int? partyId;

  @override
  ConsumerState<BillScreen> createState() => _BillScreenState();
}

class _BillScreenState extends ConsumerState<BillScreen> {
  final _search = TextEditingController();
  String _query = '';
  final _lines = <BillLine>[];
  Party? _picked;
  bool _saving = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Party? get _party {
    final id = widget.partyId;
    if (id == null) return _picked;
    return ref.watch(partyProvider(id)).value ?? _picked;
  }

  int get _total => _lines.fold(0, (t, l) => t + l.total);

  Future<void> _add(Product p) async {
    unawaited(HapticFeedback.selectionClick());
    final i = _lines.indexWhere((l) => l.product.id == p.id);
    if (i >= 0) {
      setState(() => _lines[i].qty += qtyScale);
      return;
    }
    final price = p.unitPrice;
    if (price == null || price <= 0) {
      final line = await _editLine(BillLine(p, qty: qtyScale, price: 0));
      if (line != null) setState(() => _lines.add(line));
      return;
    }
    setState(() => _lines.add(BillLine(p, qty: qtyScale, price: price)));
  }

  void _step(BillLine l, int by) {
    setState(() {
      final next = l.qty + by * qtyScale;
      if (next <= 0) {
        _lines.remove(l);
      } else {
        l.qty = next;
      }
    });
  }

  /// Quantity and price of one line; null when cancelled.
  Future<BillLine?> _editLine(BillLine l) async {
    final out = await showModalBottomSheet<BillLine>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _LineSheet(line: l),
    );
    if (out != null && out.qty <= 0) {
      setState(() => _lines.remove(l));
      return null;
    }
    return out;
  }

  Future<void> _tapLine(BillLine l) async {
    final out = await _editLine(l);
    if (out == null) return;
    setState(() {
      l.qty = out.qty;
      l.price = out.price;
    });
  }

  Future<void> _save({required bool udhaar}) async {
    if (_saving || _lines.isEmpty) return;
    var party = _party;
    if (udhaar && party == null) {
      party = await pickCustomer(context);
      if (party == null || !mounted) return;
      setState(() => _picked = party);
    }
    final amount = _total;
    if (udhaar && EntryRules.overLimit(party!, EntryKind.gave, amount)) {
      final choice = await showOverLimitSheet(
        context,
        party: party,
        amount: amount,
        allowPartial: false,
      );
      if (!mounted) return;
      switch (choice) {
        case null || GiveUpToLimit():
          return;
        case AskToPayFirst():
          await context.push(Routes.paymentReminder(party.id));
          return;
        case GiveAnyway():
          break;
      }
    }
    setState(() => _saving = true);
    final db = ref.read(databaseProvider);
    final biz = ref.read(businessIdProvider);
    final cash = udhaar
        ? null
        : (await ref.read(shopRepositoryProvider).cashAccount(biz)).id;
    final id = await ref
        .read(ledgerRepositoryProvider)
        .addEntry(
          EntryDraft(
            businessId: biz,
            partyId: udhaar ? party!.id : null,
            kind: udhaar ? EntryKind.gave : EntryKind.cashIn,
            isSale: !udhaar,
            accountId: cash,
            amount: amount,
            date: DateTime.now(),
            items: [for (final l in _lines) l.toDraft()],
          ),
        );
    final saved = await SavedEntry.load(
      db,
      id,
      againLocation: Routes.bill(partyId: widget.partyId),
    );
    if (!mounted) return;
    _lines.clear();
    context.pushReplacement(Routes.saved, extra: saved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final all = ref.watch(productsProvider).value ?? const <Product>[];
    final aliases = ref.watch(productAliasesProvider).value ?? const {};
    final party = _party;
    final shown = _query.trim().isEmpty
        ? ([...all]..sort((a, b) {
                final c = b.soldCount.compareTo(a.soldCount);
                return c != 0 ? c : a.name.compareTo(b.name);
              }))
              .take(12)
              .toList()
        : searchProducts(all, aliases, _query).take(30).toList();
    final total = _total;

    return DiscardGuard(
      dirty: _lines.isNotEmpty,
      child: Scaffold(
        body: Column(
          children: [
            PartyBand(
              kind: PartyKind.customer,
              child: Row(
                children: [
                  const BackButton(),
                  if (party != null) ...[
                    PartyAvatar(name: party.name, ring: true),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          party?.name ?? l10n.newBill,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            if (party != null)
                              KindChip(
                                kind: PartyKind.customer,
                                label: l10n.customer.toUpperCase(),
                              )
                            else
                              PillButton(
                                key: const Key('billPickCustomer'),
                                icon: Icons.person_outline_rounded,
                                label: l10n.walkIn,
                                height: 28,
                                onPressed: () async {
                                  final p = await pickCustomer(context);
                                  if (p != null) setState(() => _picked = p);
                                },
                              ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                party == null ? '' : l10n.newBill,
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
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: TextField(
                      key: const Key('billSearch'),
                      controller: _search,
                      onChanged: (v) => setState(() => _query = v),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: l10n.searchProducts,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: l10n.close,
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () => setState(() {
                                  _search.clear();
                                  _query = '';
                                }),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (all.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Text(
                            l10n.noProductsYetBill,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.muted),
                          ),
                          const SizedBox(height: 12),
                          PillButton(
                            key: const Key('billAddProduct'),
                            icon: Icons.add_rounded,
                            label: l10n.addProduct,
                            onPressed: () => context.push(Routes.newProduct),
                          ),
                        ],
                      ),
                    )
                  else if (shown.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        l10n.noProductsMatch,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    )
                  else
                    AppCard(
                      child: Column(
                        children: [
                          for (final (i, p) in shown.indexed) ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                indent: 14,
                                color: AppColors.separator,
                              ),
                            _ResultRow(
                              product: p,
                              query: _query,
                              fmt: fmt,
                              onAdd: () => _add(p),
                            ),
                          ],
                        ],
                      ),
                    ),
                  if (_lines.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 7),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.inThisBill(_lines.length),
                            style: _colStyle,
                          ),
                          Text(l10n.amountCol, style: _colStyle),
                        ],
                      ),
                    ),
                    AppCard(
                      child: Column(
                        children: [
                          for (final (i, l) in _lines.indexed) ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                indent: 14,
                                color: AppColors.separator,
                              ),
                            _LineRow(
                              key: ValueKey('billLine${l.product.id}'),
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
                    Padding(
                      padding: const EdgeInsets.fromLTRB(30, 12, 30, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.total,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          AmountText(
                            key: const Key('billTotal'),
                            symbol: fmt.parts(total).symbol,
                            number: fmt.parts(total).number,
                            size: 20,
                            symbolSize: 14,
                          ),
                        ],
                      ),
                    ),
                  ],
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
                child: BigButton(
                  key: const Key('billUdhaar'),
                  label: l10n.onCreditButton,
                  subtitle: l10n.addToKhata(fmt.format(total)),
                  color: AppColors.red,
                  height: 60,
                  onPressed: _lines.isEmpty || _saving
                      ? null
                      : () => _save(udhaar: true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BigButton(
                  key: const Key('billCashSale'),
                  label: l10n.cashSale,
                  subtitle: l10n.paidNow,
                  color: AppColors.green,
                  height: 60,
                  onPressed: _lines.isEmpty || _saving
                      ? null
                      : () => _save(udhaar: false),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _colStyle = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w700,
  letterSpacing: 0.7,
  color: AppColors.muted,
);

/// A search result: name with the typed part marked, price, add button.
class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.product,
    required this.query,
    required this.fmt,
    required this.onAdd,
  });

  final Product product;
  final String query;
  final MoneyFormat fmt;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = product;
    final name = p.name;
    final q = query.trim().toLowerCase();
    final at = q.isEmpty ? -1 : name.toLowerCase().indexOf(q);
    const style = TextStyle(
      fontSize: 14.5,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    );
    return InkWell(
      onTap: onAdd,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    at < 0
                        ? TextSpan(text: name)
                        : TextSpan(
                            children: [
                              TextSpan(text: name.substring(0, at)),
                              TextSpan(
                                text: name.substring(at, at + q.length),
                                style: const TextStyle(
                                  backgroundColor: Color(0xFFFFF1D6),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              TextSpan(text: name.substring(at + q.length)),
                            ],
                          ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    [
                      if (p.unitPrice != null)
                        priceText(l10n, fmt, p.unitPrice!, p.unit)
                      else
                        l10n.noPrice,
                      if (p.tracksStock) stockText(l10n, p),
                    ].join(' · '),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Tooltip(
              message: l10n.addItemNamed(name),
              child: Material(
                color: const Color(0xFFEEF0FA),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  key: ValueKey('billAdd${p.id}'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: onAdd,
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(Icons.add_rounded, color: AppColors.indigo),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({
    super.key,
    required this.line,
    required this.fmt,
    required this.onLess,
    required this.onMore,
    required this.onTap,
  });

  final BillLine line;
  final MoneyFormat fmt;
  final VoidCallback onLess;
  final VoidCallback onMore;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = line.product;
    final short = p.stock != null && line.qty > p.stock!;
    final each = p.unit == 'piece'
        ? l10n.eachPrice(fmt.format(line.price))
        : priceText(l10n, fmt, line.price, p.unit);
    final parts = fmt.parts(line.total);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: each),
                        if (short)
                          TextSpan(
                            text:
                                ' · ${l10n.onlyLeft(qtyText(p.stock! < 0 ? 0 : p.stock!))}',
                            style: const TextStyle(
                              color: AppColors.amber,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.fieldBorder),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _StepButton(
                    key: ValueKey('billLess${p.id}'),
                    icon: Icons.remove_rounded,
                    tooltip: l10n.less,
                    onTap: onLess,
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 24),
                    child: Text(
                      qtyText(line.qty),
                      key: ValueKey('billQty${p.id}'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  _StepButton(
                    key: ValueKey('billMore${p.id}'),
                    icon: Icons.add_rounded,
                    tooltip: l10n.moreQty,
                    onTap: onMore,
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 78,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AmountText(
                  symbol: parts.symbol,
                  number: parts.number,
                  size: 15,
                  symbolSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onTap,
    icon: Icon(icon, size: 18),
    constraints: const BoxConstraints.tightFor(width: 36, height: 36),
    padding: EdgeInsets.zero,
  );
}

/// Change quantity (decimals for kg / litre) and price of one line.
class _LineSheet extends ConsumerStatefulWidget {
  const _LineSheet({required this.line});

  final BillLine line;

  @override
  ConsumerState<_LineSheet> createState() => _LineSheetState();
}

class _LineSheetState extends ConsumerState<_LineSheet> {
  late final _qty = TextEditingController(text: qtyText(widget.line.qty));
  late int? _price = widget.line.price == 0 ? null : widget.line.price;

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  int? get _q => FixedPoint.parse(_qty.text, 3, round: true);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final p = widget.line.product;
    final unit = unitLabel(l10n, p.unit);
    final q = _q;
    final ok = q != null && q > 0 && _price != null && _price! > 0;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.name, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.unit == 'piece'
                              ? l10n.quantity
                              : '${l10n.quantity} ($unit)',
                          style: _label,
                        ),
                        const SizedBox(height: 5),
                        TextField(
                          key: const Key('lineQty'),
                          controller: _qty,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.٠-٩۰-۹]'),
                            ),
                            LengthLimitingTextInputFormatter(9),
                          ],
                          onChanged: (_) => setState(() {}),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      key: const Key('linePrice'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.unit == 'piece'
                              ? l10n.sellPrice
                              : l10n.pricePer(unit),
                          style: _label,
                        ),
                        const SizedBox(height: 5),
                        AmountField(
                          initial: _price,
                          symbol: fmt.currency.symbol,
                          autofocus: _price == null,
                          onChanged: (v) => setState(() => _price = v),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (widget.line.price > 0)
                    TextButton.icon(
                      key: const Key('lineRemove'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.red,
                      ),
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: Text(l10n.removeLine),
                      onPressed: () =>
                          Navigator.pop(context, BillLine(p, qty: 0, price: 0)),
                    ),
                  const Spacer(),
                  FilledButton(
                    key: const Key('lineSave'),
                    onPressed: ok
                        ? () => Navigator.pop(
                            context,
                            BillLine(p, qty: q, price: _price!),
                          )
                        : null,
                    child: Text(l10n.save),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _label = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w600,
  color: AppColors.muted,
);
