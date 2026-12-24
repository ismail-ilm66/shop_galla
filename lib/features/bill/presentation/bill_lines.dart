import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatters.dart';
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
import '../../products/presentation/product_text.dart';

/// One line of the bill.
class BillLine {
  BillLine(this.product, {required this.qty, required this.price});

  final Product product;

  /// Thousandths.
  int qty;

  /// Paisa per 1 unit.
  int price;

  int get total => (price * qty / qtyScale).round();

  /// [purchase]: the price paid is the cost.
  ItemDraft toDraft({bool purchase = false}) => ItemDraft(
    productId: product.id,
    name: product.name,
    qty: qty,
    unit: product.unit,
    unitPrice: price,
    total: total,
    unitCost: purchase ? price : product.buyPrice,
    lineSource: LineSource.list,
  );
}

/// Quantity and price of one line; null when cancelled, qty 0 = remove.
Future<BillLine?> showLineSheet(BuildContext context, BillLine line) =>
    showModalBottomSheet<BillLine>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => LineSheet(line: line),
    );

/// A search result: name with the typed part marked, price, add button.
class ProductResultRow extends StatelessWidget {
  const ProductResultRow({
    super.key,
    required this.product,
    required this.query,
    required this.fmt,
    required this.onAdd,
    this.purchase = false,
  });

  final Product product;
  final String query;
  final MoneyFormat fmt;
  final VoidCallback onAdd;

  /// Show the buy price (a supplier bill).
  final bool purchase;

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
                      if ((purchase ? p.buyPrice : p.unitPrice) != null)
                        priceText(
                          l10n,
                          fmt,
                          (purchase ? p.buyPrice : p.unitPrice)!,
                          p.unit,
                        )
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

class BillLineRow extends StatelessWidget {
  const BillLineRow({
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
                  StepButton(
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
                  StepButton(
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

class StepButton extends StatelessWidget {
  const StepButton({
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
class LineSheet extends ConsumerStatefulWidget {
  const LineSheet({super.key, required this.line});

  final BillLine line;

  @override
  ConsumerState<LineSheet> createState() => LineSheetState();
}

class LineSheetState extends ConsumerState<LineSheet> {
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
