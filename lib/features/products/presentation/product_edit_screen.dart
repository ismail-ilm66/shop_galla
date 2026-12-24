import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/fixed_point.dart';
import '../../../core/money/qty.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../shared/widgets/amount_field.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/discard_guard.dart';
import '../application/label_fill.dart';
import '../application/product_providers.dart';
import 'product_text.dart';

/// New product, or edit one (id): prices per unit, stock, barcode, expiry,
/// other names and Merge with… (brief 7.13.6). With [fill] the form comes
/// filled from a scanned label / barcode (canvas ProductAutoFill), and a
/// bill product the label names is completed instead of a second one
/// added. Closes with the saved product's id.
class ProductEditScreen extends ConsumerWidget {
  const ProductEditScreen({super.key, this.id, this.fill});

  final int? id;
  final LabelFill? fill;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id ?? fill?.match?.id;
    if (id == null) return _ProductForm(product: null, fill: fill);
    final p = ref.watch(productProvider(id));
    return switch (p) {
      AsyncData(value: final product?) => _ProductForm(
        key: ValueKey(product.id),
        product: product,
        fill: fill,
      ),
      AsyncData() => const Scaffold(body: SizedBox.shrink()),
      _ => const Scaffold(body: SizedBox.shrink()),
    };
  }
}

class _ProductForm extends ConsumerStatefulWidget {
  const _ProductForm({super.key, required this.product, this.fill});

  final Product? product;
  final LabelFill? fill;

  @override
  ConsumerState<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends ConsumerState<_ProductForm> {
  late final ProductDraft _initial = widget.product == null
      ? const ProductDraft(name: '')
      : ProductDraft.of(widget.product!);

  /// What the form opens with: the product, with the label read over it.
  late final ProductDraft _start = () {
    final i = _initial;
    final l = widget.fill?.label;
    return ProductDraft(
      name: l?.name ?? i.name,
      size: l?.size ?? i.size,
      category: i.category,
      unit: i.unit,
      unitPrice: l?.price ?? i.unitPrice,
      buyPrice: i.buyPrice,
      stock: i.stock,
      lowStockAt: i.lowStockAt,
      barcode: widget.fill?.barcode ?? i.barcode,
      expiry: l?.expiry ?? i.expiry,
    );
  }();
  late final _name = TextEditingController(text: _start.name);
  late final _size = TextEditingController(text: _start.size ?? '');
  late final _category = TextEditingController(text: _start.category ?? '');
  late final _barcode = TextEditingController(text: _start.barcode ?? '');
  late final _stock = TextEditingController(
    text: _start.stock == null ? '' : qtyText(_start.stock!),
  );
  late final _lowAt = TextEditingController(
    text: _start.lowStockAt == null ? '' : qtyText(_start.lowStockAt!),
  );
  late String _unit = _start.unit;
  late int? _sell = _start.unitPrice;
  late int? _buy = _start.buyPrice;
  late DateTime? _expiry = _start.expiry;
  bool _guessed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A category from the label's words, once.
    final label = widget.fill?.label;
    if (_guessed || label == null || _category.text.isNotEmpty) return;
    _guessed = true;
    final shopType = ref.read(currentBusinessProvider).value?.type;
    final guess = guessCategory(label.text, {
      for (final c in ref.read(productCategoriesProvider)) c.$1,
      ...categoryPresets(context.l10n, shopType),
    });
    if (guess != null) _category.text = guess;
  }

  String? _barcodeError;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _size, _category, _barcode, _stock, _lowAt]) {
      c.dispose();
    }
    super.dispose();
  }

  static int? _qty(String s) =>
      s.trim().isEmpty ? null : FixedPoint.parse(s, 3, round: true);

  ProductDraft get _draft => ProductDraft(
    name: _name.text.trim(),
    size: _size.text.trim().isEmpty ? null : _size.text.trim(),
    category: _category.text.trim().isEmpty ? null : _category.text.trim(),
    unit: _unit,
    unitPrice: _sell,
    buyPrice: _buy,
    stock: _qty(_stock.text),
    lowStockAt: _qty(_lowAt.text),
    barcode: _barcode.text.trim().isEmpty ? null : _barcode.text.trim(),
    expiry: _expiry,
  );

  bool get _dirty => _draft != _initial;

  /// Writes the form and gives the product's id; null when the barcode
  /// belongs to another product.
  Future<int?> _write() async {
    final repo = ref.read(productRepositoryProvider);
    final biz = ref.read(businessIdProvider);
    final d = _draft;
    if (d.barcode != null) {
      final other = await repo.byBarcode(
        biz,
        d.barcode!,
        exceptId: widget.product?.id,
      );
      if (other != null) {
        if (mounted) {
          setState(() => _barcodeError = context.l10n.barcodeUsed(other.name));
        }
        return null;
      }
    }
    final p = widget.product;
    if (p == null) {
      return repo.add(
        biz,
        d,
        source: widget.fill == null ? ProductSource.manual : ProductSource.scan,
      );
    }
    if (d != _initial) {
      await repo.update(p.id, d);
      // The bill's name stays findable once the label's name replaces it.
      if (widget.fill != null &&
          normalizeName(d.name) != normalizeName(p.name)) {
        await repo.addAlias(p.id, p.name);
      }
    }
    return p.id;
  }

  Future<void> _save() async {
    if (_saving || _name.text.trim().isEmpty) return;
    setState(() => _saving = true);
    final id = await _write();
    if (!mounted) return;
    setState(() => _saving = false);
    if (id != null) Navigator.of(context).pop(id);
  }

  Future<void> _pickExpiry() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      helpText: context.l10n.pickMonth,
      initialDatePickerMode: DatePickerMode.year,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 10),
      initialDate: _expiry ?? DateTime(now.year + 1, now.month),
    );
    if (picked != null) setState(() => _expiry = picked);
  }

  Future<void> _addAlias() async {
    final text = await showDialog<String>(
      context: context,
      builder: (d) => const _AliasDialog(),
    );
    if (text == null || text.trim().isEmpty) return;
    await ref
        .read(productRepositoryProvider)
        .addAlias(widget.product!.id, text);
  }

  Future<void> _merge() async {
    final l10n = context.l10n;
    final keep = widget.product!;
    final all = ref.read(productsProvider).value ?? const <Product>[];
    final aliases = ref.read(productAliasesProvider).value ?? const {};
    final other = await showModalBottomSheet<Product>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => _MergePicker(
        products: [
          for (final p in all)
            if (p.id != keep.id) p,
        ],
        aliases: aliases,
      ),
    );
    if (other == null || !mounted) return;
    final name = _name.text.trim().isEmpty ? keep.name : _name.text.trim();
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l10n.mergeTitle(other.name, name)),
        content: Text(l10n.mergeBody(other.name, name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('mergeConfirm'),
            onPressed: () => Navigator.pop(d, true),
            child: Text(l10n.merge),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    // Keep what was typed, then fold the other one in.
    if (_name.text.trim().isNotEmpty && await _write() == null) return;
    await ref
        .read(productRepositoryProvider)
        .merge(keep: keep.id, other: other.id);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(l10n.merged)));
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final p = widget.product!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l10n.deleteProductTitle(p.name)),
        content: Text(l10n.deleteProductBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('deleteProductConfirm'),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            onPressed: () => Navigator.pop(d, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref.read(productRepositoryProvider).delete(p.id);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.productDeleted(p.name))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final p = widget.product;
    final unitName = unitLabel(l10n, _unit);
    final perUnit = _unit != 'piece';
    final categories = ref.watch(productCategoriesProvider);
    final shopType = ref.watch(currentBusinessProvider).value?.type;
    final typed = normalizeName(_category.text);
    final suggestions =
        <String>{
              for (final c in categories) c.$1,
              ...categoryPresets(l10n, shopType),
            }
            .where((c) {
              final n = normalizeName(c);
              return n != typed && (typed.isEmpty || n.contains(typed));
            })
            .take(8)
            .toList();
    final aliases = p == null
        ? const <ProductAlias>[]
        : ref.watch(productAliasesProvider).value?[p.id] ??
              const <ProductAlias>[];
    final margin = _sell != null && _buy != null ? _sell! - _buy! : null;
    final fill = widget.fill;
    final label = fill?.label;
    final match = fill?.match;
    final notes = <(IconData, String)>[
      if (match?.buyPrice != null && fill?.billParty != null)
        (
          Icons.receipt_long_outlined,
          fill!.billNo != null
              ? l10n.buyPriceFromBill(fill.billParty!, fill.billNo!)
              : l10n.buyPriceFromLastBill(fill.billParty!),
        ),
      if (label?.expiry != null && _expiry != null)
        (
          Icons.event_outlined,
          l10n.expiryAlertNote(
            DateFormat.yMMM(l10n.localeName).format(_expiry!),
          ),
        ),
    ];

    Widget field(
      String label,
      Widget child, {
      String? error,
      Key? key,
      String? tag,
      bool warn = false,
    }) => Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: _labelStyle)),
            if (tag != null)
              Text(
                tag,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: warn ? AppColors.amber : AppColors.muted,
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        child,
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              error,
              style: const TextStyle(fontSize: 12, color: AppColors.red),
            ),
          ),
      ],
    );
    Widget text(
      TextEditingController c, {
      required Key key,
      String? hint,
      TextInputType? keyboard,
      List<TextInputFormatter>? formatters,
      TextCapitalization caps = TextCapitalization.sentences,
    }) => TextField(
      key: key,
      controller: c,
      keyboardType: keyboard,
      inputFormatters: formatters,
      textCapitalization: caps,
      onChanged: (_) => setState(() {
        if (c == _barcode) _barcodeError = null;
      }),
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      decoration: InputDecoration(hintText: hint),
    );
    final qtyFormat = [
      FilteringTextInputFormatter.allow(RegExp(r'[0-9.٠-٩۰-۹]')),
      LengthLimitingTextInputFormatter(10),
    ];
    Widget pair(Widget a, Widget b) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: a),
        const SizedBox(width: 10),
        Expanded(child: b),
      ],
    );

    return DiscardGuard(
      dirty: _dirty,
      entry: false,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: fill == null
              ? Text(p == null ? l10n.newProduct : l10n.editProduct)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.newProduct),
                    if (label != null)
                      Text(
                        l10n.filledFromLabel,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.muted,
                        ),
                      ),
                  ],
                ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (fill?.barcode case final code?)
              Container(
                key: const Key('barcodeSavedNote'),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F4EC),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.qr_code_2_rounded,
                      color: AppColors.green,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.barcodeSavedNote(code),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (p != null && p.soldCount > 0 && p.lastSoldAt != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  l10n.soldStats(
                    p.soldCount,
                    relativeDay(l10n, p.lastSoldAt!).toLowerCase(),
                  ),
                  style: const TextStyle(color: AppColors.muted),
                ),
              ),
            field(
              l10n.productName,
              tag: label?.name != null ? l10n.fromLabel : null,
              text(
                _name,
                key: const Key('productName'),
                hint: l10n.productNameHint,
              ),
            ),
            const SizedBox(height: 10),
            pair(
              field(
                l10n.size,
                text(_size, key: const Key('productSize'), hint: l10n.sizeHint),
              ),
              field(
                l10n.category,
                text(_category, key: const Key('productCategory')),
              ),
            ),
            if (suggestions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final s in suggestions)
                      PillButton(
                        key: ValueKey('categoryChip$s'),
                        label: s,
                        height: 30,
                        onPressed: () => setState(() {
                          _category.text = s;
                        }),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Text(l10n.unitLabel, style: _labelStyle),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final u in productUnits)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: PillButton(
                        key: ValueKey('unit$u'),
                        label: unitLabel(l10n, u),
                        height: 32,
                        selected: _unit == u,
                        onPressed: () => setState(() => _unit = u),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            pair(
              field(
                perUnit ? l10n.sellPricePer(unitName) : l10n.sellPrice,
                tag: label?.price != null ? l10n.labelMrp : null,
                AmountField(
                  initial: _sell,
                  symbol: fmt.currency.symbol,
                  onChanged: (v) => setState(() => _sell = v),
                ),
                key: const Key('sellPrice'),
              ),
              field(
                perUnit ? l10n.buyPricePer(unitName) : l10n.buyPrice,
                tag: match?.buyPrice != null ? l10n.lastBill : null,
                AmountField(
                  initial: _buy,
                  symbol: fmt.currency.symbol,
                  onChanged: (v) => setState(() => _buy = v),
                ),
                key: const Key('buyPrice'),
              ),
            ),
            if (margin != null && margin != 0)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  margin > 0
                      ? l10n.profitEach(fmt.format(margin))
                      : l10n.lossEach(fmt.format(-margin)),
                  key: const Key('marginHint'),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: margin > 0 ? AppColors.green : AppColors.red,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            pair(
              field(
                perUnit ? '${l10n.stockNow} ($unitName)' : l10n.stockNow,
                tag: match?.stock != null ? l10n.checkTag : null,
                warn: true,
                text(
                  _stock,
                  key: const Key('productStock'),
                  hint: l10n.stockHint,
                  keyboard: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  formatters: qtyFormat,
                ),
              ),
              field(
                l10n.lowStockAt,
                text(
                  _lowAt,
                  key: const Key('productLowAt'),
                  hint: qtyText(defaultLowStock),
                  keyboard: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  formatters: qtyFormat,
                ),
              ),
            ),
            const SizedBox(height: 12),
            pair(
              field(
                l10n.barcode,
                text(
                  _barcode,
                  key: const Key('productBarcode'),
                  keyboard: TextInputType.number,
                  caps: TextCapitalization.none,
                ),
                error: _barcodeError,
              ),
              field(
                l10n.expiry,
                InkWell(
                  key: const Key('productExpiry'),
                  borderRadius: BorderRadius.circular(13),
                  onTap: _pickExpiry,
                  child: InputDecorator(
                    decoration: InputDecoration(
                      suffixIcon: _expiry == null
                          ? const Icon(Icons.event_outlined, size: 20)
                          : IconButton(
                              tooltip: l10n.close,
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () => setState(() => _expiry = null),
                            ),
                    ),
                    child: Text(
                      _expiry == null
                          ? ''
                          : DateFormat.yMMM(l10n.localeName).format(_expiry!),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            for (final (icon, note) in notes)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, size: 16, color: AppColors.muted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        note,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (p != null && fill == null) ...[
              const SizedBox(height: 20),
              Text(l10n.otherNames, style: _labelStyle),
              Text(
                l10n.otherNamesSub,
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final a in aliases)
                    InputChip(
                      key: ValueKey('alias${a.aliasText}'),
                      label: Text(a.aliasText),
                      onDeleted: () =>
                          ref.read(productRepositoryProvider).removeAlias(a.id),
                    ),
                  ActionChip(
                    key: const Key('addAlias'),
                    avatar: const Icon(Icons.add_rounded, size: 18),
                    label: Text(l10n.addName),
                    onPressed: _addAlias,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, color: AppColors.separator),
              ListTile(
                key: const Key('mergeWith'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.merge_rounded),
                title: Text(l10n.mergeWith),
                subtitle: Text(l10n.mergeWithSub),
                onTap: _merge,
              ),
              ListTile(
                key: const Key('deleteProduct'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.red,
                ),
                title: Text(
                  l10n.deleteProduct,
                  style: const TextStyle(color: AppColors.red),
                ),
                onTap: _delete,
              ),
            ],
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
              if (label != null) ...[
                Expanded(
                  flex: 2,
                  child: BigButton(
                    key: const Key('productRetake'),
                    icon: Icons.photo_camera_outlined,
                    label: l10n.retake,
                    color: Colors.white,
                    foreground: AppColors.ink,
                    border: AppColors.cardBorder,
                    onPressed: () => Navigator.of(context).pop(retakeLabel),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                flex: 3,
                child: BigButton(
                  key: const Key('saveProductButton'),
                  label: l10n.saveProduct,
                  icon: Icons.check_rounded,
                  color: AppColors.indigo,
                  onPressed: _name.text.trim().isEmpty || _saving
                      ? null
                      : _save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The form closes with this when the label is to be scanned again.
const retakeLabel = -1;

const _labelStyle = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w600,
  color: AppColors.muted,
);

/// Search and pick the product to fold into this one.
class _MergePicker extends StatefulWidget {
  const _MergePicker({required this.products, required this.aliases});

  final List<Product> products;
  final Map<int, List<ProductAlias>> aliases;

  @override
  State<_MergePicker> createState() => _MergePickerState();
}

class _MergePickerState extends State<_MergePicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shown = searchProducts(widget.products, widget.aliases, _q);
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(
                l10n.mergeWith,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                key: const Key('mergeSearch'),
                autofocus: false,
                onChanged: (v) => setState(() => _q = v),
                decoration: InputDecoration(
                  hintText: l10n.searchProducts,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final p in shown)
                    ListTile(
                      key: ValueKey('mergePick${p.id}'),
                      title: Text(p.name),
                      subtitle: p.size == null ? null : Text(p.size!),
                      onTap: () => Navigator.pop(context, p),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Add name": owns its controller so it outlives the closing animation.
class _AliasDialog extends StatefulWidget {
  const _AliasDialog();

  @override
  State<_AliasDialog> createState() => _AliasDialogState();
}

class _AliasDialogState extends State<_AliasDialog> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.addName),
      content: TextField(
        key: const Key('aliasField'),
        controller: _c,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const Key('aliasSave'),
          onPressed: () => Navigator.pop(context, _c.text),
          child: Text(l10n.add),
        ),
      ],
    );
  }
}
