import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/router.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/money_format.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/buttons.dart';
import '../application/product_providers.dart';
import 'product_scan_flow.dart';
import 'product_text.dart';

/// Product list (brief §7.6 #20, canvas Products / ProductsLearned): sell
/// and buy price, optional stock with low-stock colour, voice tag.
class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key, this.lowStock = false});

  /// Open with the "Low stock" filter on (from the Restock to-do).
  final bool lowStock;

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

/// Filter chip value for "Low stock".
const _lowStock = '\u0000low';

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final _search = TextEditingController();
  String _query = '';
  late String? _filter = widget.lowStock ? _lowStock : null;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final all = ref.watch(productsProvider).value;
    final aliases = ref.watch(productAliasesProvider).value ?? const {};
    final categories = ref.watch(productCategoriesProvider);
    final products = all ?? const <Product>[];
    final voice = products.where((p) => p.source == ProductSource.voice).length;
    final low = products.where((p) => p.lowStock).length;
    final filter = _filter == _lowStock && low == 0
        ? null
        : (_filter != null &&
                  _filter != _lowStock &&
                  !categories.any((c) => c.$1 == _filter)
              ? null
              : _filter);
    final shown = searchProducts(
      [
        for (final p in products)
          if (filter == null ||
              (filter == _lowStock ? p.lowStock : p.category == filter))
            p,
      ],
      aliases,
      _query,
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        actions: [
          IconButton(
            key: const Key('productsVoiceBill'),
            tooltip: l10n.voiceBill,
            icon: const Icon(Icons.mic_none_rounded),
            onPressed: () => context.push(Routes.voiceBill),
          ),
          IconButton(
            key: const Key('productsScan'),
            tooltip: l10n.scanProduct,
            icon: const Icon(Icons.qr_code_scanner_rounded),
            onPressed: () => scanProductLabel(context, ref),
          ),
          if (products.isNotEmpty)
            IconButton(
              key: const Key('productsNewBill'),
              tooltip: l10n.newBill,
              icon: const Icon(Icons.receipt_long_outlined),
              onPressed: () => context.push(Routes.bill()),
            ),
          const SizedBox(width: 4),
        ],
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.products),
            Text(
              voice > 0
                  ? l10n.productsLearnedSub(products.length, voice)
                  : l10n.productsSub,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w400,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      ),
      body: all == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                if (voice > 0) const _LearnedCard(),
                if (products.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: SizedBox(
                      height: 44,
                      child: TextField(
                        key: const Key('productSearch'),
                        controller: _search,
                        onChanged: (v) => setState(() => _query = v),
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: l10n.searchProducts,
                          prefixIcon: const Icon(Icons.search_rounded),
                          contentPadding: EdgeInsets.zero,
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
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: Row(
                      children: [
                        for (final (key, label) in [
                          (null, l10n.allCount(products.length)),
                          if (low > 0) (_lowStock, l10n.lowStockCount(low)),
                          for (final c in categories) (c.$1, c.$1),
                        ])
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: PillButton(
                              key: ValueKey('productFilter${key ?? ''}'),
                              label: label,
                              height: 34,
                              selected: filter == key,
                              onPressed: () => setState(() => _filter = key),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 7),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.productCol, style: _colStyle),
                        Text(l10n.sellPriceCol, style: _colStyle),
                      ],
                    ),
                  ),
                ],
                if (products.isEmpty || shown.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(32, 40, 32, 0),
                    child: Text(
                      products.isEmpty ? l10n.noProducts : l10n.noProductsMatch,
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
                          _ProductRow(p, fmt),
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
        child: BigButton(
          key: const Key('addProductButton'),
          label: l10n.addProduct,
          icon: Icons.add_rounded,
          color: AppColors.indigo,
          onPressed: () => context.push(Routes.newProduct),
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

class _LearnedCard extends StatelessWidget {
  const _LearnedCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      key: const Key('learnedCard'),
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.customerBand,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.mic_rounded, color: AppColors.indigo),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.listBuildsItself,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.listBuildsItselfSub,
                  style: const TextStyle(fontSize: 12.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Small "voice" tag on products Galla learned from Voice bill.
class VoiceTag extends StatelessWidget {
  const VoiceTag({super.key});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsetsDirectional.only(start: 6),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
    decoration: BoxDecoration(
      color: AppColors.customerBand,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      context.l10n.voiceTag,
      style: const TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        color: AppColors.indigo,
      ),
    ),
  );
}

class _ProductRow extends StatelessWidget {
  const _ProductRow(this.p, this.fmt);

  final Product p;
  final MoneyFormat fmt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sub = p.buyPrice != null
        ? l10n.buyAt(priceText(l10n, fmt, p.buyPrice!, p.unit))
        : p.soldCount > 0 && p.lastSoldAt != null
        ? l10n.soldTimes(p.soldCount, relativeDay(l10n, p.lastSoldAt!))
        : p.source == ProductSource.manual
        ? l10n.addedByYou(monthDay(l10n, p.createdAt))
        : null;
    final price = p.unitPrice;
    final parts = price == null ? null : fmt.parts(price);
    final stockColor = p.outOfStock
        ? AppColors.red
        : p.lowStock
        ? AppColors.supplierLine
        : AppColors.muted;
    return InkWell(
      key: ValueKey('product${p.id}'),
      onTap: () => context.push(Routes.product(p.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          p.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (p.source == ProductSource.voice) const VoiceTag(),
                    ],
                  ),
                  if (sub != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (parts == null)
                  Text(
                    l10n.noPrice,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  )
                else
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      AmountText(
                        symbol: parts.symbol,
                        number: parts.number,
                        size: 15,
                        symbolSize: 11,
                      ),
                      if (p.unit != 'piece')
                        Text(
                          ' / ${unitLabel(l10n, p.unit)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                    ],
                  ),
                if (p.tracksStock)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      stockText(l10n, p),
                      key: ValueKey('stock${p.id}'),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: stockColor,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
