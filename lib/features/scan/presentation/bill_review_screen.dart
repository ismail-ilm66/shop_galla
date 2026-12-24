import 'dart:async';

import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../core/domain/party_kind.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/money_format.dart';
import '../../../core/money/qty.dart';
import '../../../core/photos/photo_store.dart';
import '../../../core/region/phone.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/amount_field.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/bill_photo.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/party_avatar.dart';
import '../../bill/presentation/customer_picker.dart';
import '../../entries/application/saved_entry.dart';
import '../../products/application/product_providers.dart';
import '../application/pending_bills.dart';
import '../application/save_scanned_bill.dart';
import '../data/bill_parser.dart';
import '../data/bill_reader.dart';
import 'hand_bill_screen.dart';

class BillReviewArgs {
  const BillReviewArgs({
    required this.photo,
    this.supplier = true,
    this.partyId,
  });

  final StoredPhoto photo;
  final bool supplier;
  final int? partyId;
}

/// Returned when the shopkeeper wants another photo.
const retakeResult = 'retake';

/// Bill auto-filled (brief §7.3 #12 and §9.1, canvas BillReview): the photo
/// shows at once, the bill is read once in the background and the fields
/// fill in. Not readable, or slower than 3.5 s → the Handwritten bill
/// screen with the same photo. Every field can be fixed by tapping it.
class BillReviewScreen extends ConsumerStatefulWidget {
  const BillReviewScreen({super.key, required this.args});

  final BillReviewArgs args;

  @override
  ConsumerState<BillReviewScreen> createState() => _BillReviewScreenState();
}

class _BillReviewScreenState extends ConsumerState<BillReviewScreen> {
  late final PhotoStore _photos;
  ParsedBill? _bill;
  Party? _party;
  int _total = 0;
  int _paid = 0;
  List<ParsedItem> _items = const [];
  int _newProducts = 0;

  /// The photo now belongs to a saved entry or to the next screen.
  bool _kept = false;
  bool _saving = false;

  bool get _supplier => widget.args.supplier;

  @override
  void initState() {
    super.initState();
    _photos = ref.read(photoStoreProvider);
    unawaited(_read());
  }

  @override
  void dispose() {
    if (!_kept) unawaited(_photos.delete(widget.args.photo));
    super.dispose();
  }

  Future<void> _read() async {
    final photo = await _photos.file(widget.args.photo.photo);
    final own = ref.read(currentBusinessProvider).value?.name;
    final bill = await readBill(
      ref.read(textReaderProvider),
      photo.path,
      ownShop: own,
    );
    if (!mounted) return;
    if (bill == null) {
      _kept = true;
      context.pushReplacement(
        Routes.handBill,
        extra: HandBillArgs(
          photo: widget.args.photo,
          partyId: widget.args.partyId,
          kind: _supplier ? HandKind.supplier : HandKind.customer,
          unreadable: true,
        ),
      );
      return;
    }
    final db = ref.read(databaseProvider);
    final biz = ref.read(businessIdProvider);
    final kind = _supplier ? PartyKind.supplier : PartyKind.customer;
    final parties =
        await (db.select(db.parties)..where(
              (p) =>
                  p.businessId.equals(biz) &
                  p.kind.equalsValue(kind) &
                  p.deletedAt.isNull(),
            ))
            .get();
    final dial = ref.read(appPrefsProvider).country.dialCode;
    final fixed = widget.args.partyId;
    final party = fixed != null
        ? parties.where((p) => p.id == fixed).firstOrNull
        : matchParty(
            parties,
            _supplier ? bill.shop : bill.buyer,
            !_supplier || bill.phone == null
                ? null
                : Phone.toE164(bill.phone!, dial),
          );
    final products = ref.read(productsProvider).value ?? const <Product>[];
    final aliases = ref.read(productAliasesProvider).value ?? const {};
    if (!mounted) return;
    setState(() {
      _bill = bill;
      _party = party;
      _total = bill.total!;
      _paid = bill.paid ?? 0;
      _items = bill.items;
      _newProducts = bill.items
          .where((i) => matchProduct(products, aliases, i) == null)
          .length;
    });
  }

  String? get _partyName =>
      _party?.name ?? (_supplier ? _bill?.shop : _bill?.buyer);

  Future<void> _pickParty() async {
    final p = await pickParty(
      context,
      _supplier ? PartyKind.supplier : PartyKind.customer,
    );
    if (p != null) setState(() => _party = p);
  }

  Future<int?> _askAmount(String title, int initial) {
    var value = initial;
    final symbol = ref.read(moneyFormatProvider).currency.symbol;
    return showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: AmountField(
          key: const Key('reviewAmountField'),
          initial: initial == 0 ? null : initial,
          symbol: symbol,
          autofocus: true,
          onChanged: (v) => value = v ?? 0,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            key: const Key('reviewAmountSave'),
            onPressed: () => Navigator.pop(context, value),
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );
  }

  Future<void> _editItem(int index) async {
    final l10n = context.l10n;
    final item = _items[index];
    final name = TextEditingController(text: item.name);
    var amount = item.amount;
    final symbol = ref.read(moneyFormatProvider).currency.symbol;
    final out = await showDialog<ParsedItem?>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.changeItem),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('reviewItemName'),
              controller: name,
              decoration: InputDecoration(labelText: l10n.itemName),
            ),
            const SizedBox(height: 12),
            AmountField(
              initial: amount,
              symbol: symbol,
              onChanged: (v) => amount = v ?? 0,
            ),
          ],
        ),
        actions: [
          TextButton(
            key: const Key('reviewItemRemove'),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            onPressed: () => Navigator.pop(
              context,
              const ParsedItem(name: '', raw: '', qty: 0, amount: 0),
            ),
            child: Text(l10n.removeLine),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              ParsedItem(
                name: name.text.trim().isEmpty ? item.name : name.text.trim(),
                raw: item.raw,
                qty: item.qty,
                amount: amount,
              ),
            ),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    name.dispose();
    if (out == null) return;
    setState(() {
      final list = [..._items];
      if (out.qty == 0 || out.amount <= 0) {
        list.removeAt(index);
      } else {
        list[index] = out;
      }
      _items = list;
    });
  }

  Future<void> _retake() async {
    await _photos.delete(widget.args.photo);
    _kept = true;
    if (mounted) Navigator.of(context).pop(retakeResult);
  }

  Future<void> _save() async {
    final bill = _bill;
    if (bill == null || _saving) return;
    var party = _party;
    var name = _partyName;
    if (name == null) {
      party = await pickParty(
        context,
        _supplier ? PartyKind.supplier : PartyKind.customer,
      );
      if (party == null || !mounted) return;
      name = party.name;
    }
    setState(() => _saving = true);
    final l10n = context.l10n;
    final db = ref.read(databaseProvider);
    final id =
        await ScannedBillSaver(
          db: db,
          ledger: ref.read(ledgerRepositoryProvider),
          shop: ref.read(shopRepositoryProvider),
          products: ref.read(productRepositoryProvider),
        ).save(
          businessId: ref.read(businessIdProvider),
          supplier: _supplier,
          partyId: party?.id,
          partyName: name,
          phone: _supplier ? bill.phone : null,
          dialCode: ref.read(appPrefsProvider).country.dialCode,
          total: _total,
          paid: _paid,
          items: _items,
          photo: widget.args.photo,
          billNo: bill.invoiceNo,
          billDate: bill.date,
          payBy: bill.payBy,
          now: DateTime.now(),
          paidNote: l10n.paidForBill,
        );
    _kept = true;
    final saved = await SavedEntry.load(db, id, againLocation: Routes.scan());
    if (!mounted) return;
    context.pushReplacement(Routes.saved, extra: saved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final bill = _bill;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.checkBillDetails),
            Text(
              bill == null ? l10n.readingBill : l10n.readFromPhoto,
              style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
            ),
          ],
        ),
      ),
      body: bill == null
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: [
                BillPhotoBox(path: widget.args.photo.photo, height: 360),
                const SizedBox(height: 16),
                const LinearProgressIndicator(
                  key: Key('readingBill'),
                  color: AppColors.indigo,
                  backgroundColor: AppColors.separator,
                ),
              ],
            )
          : _body(context, bill, fmt),
      bottomNavigationBar: bill == null
          ? null
          : Container(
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
                      key: const Key('reviewRetake'),
                      icon: Icons.photo_camera_outlined,
                      label: l10n.retake,
                      color: Colors.white,
                      foreground: AppColors.ink,
                      border: AppColors.cardBorder,
                      onPressed: _saving ? null : _retake,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: BigButton(
                      key: const Key('reviewSave'),
                      icon: Icons.check_rounded,
                      label: l10n.saveAmount(fmt.format(_total - _paid)),
                      color: AppColors.indigo,
                      onPressed: _saving || _total <= 0 ? null : _save,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _body(BuildContext context, ParsedBill bill, MoneyFormat fmt) {
    final l10n = context.l10n;
    final name = _partyName;
    final sum = _items.fold(0, (s, i) => s + i.amount);
    final match =
        _items.isNotEmpty && (sum - _total).abs() <= (_total ~/ 100) + 100;
    final owed = _total - _paid;
    const muted = TextStyle(fontSize: 12.5, color: AppColors.muted);
    Widget amount(int v, {Color? color, double size = 15}) {
      final p = fmt.parts(v);
      return AmountText(
        symbol: p.symbol,
        number: p.number,
        size: size,
        symbolSize: 11,
        color: color ?? AppColors.ink,
      );
    }

    final notes = <(IconData, String)>[
      if (bill.payBy != null && bill.payBy!.isAfter(DateTime.now()))
        (Icons.event_available_outlined, l10n.payByReminderSet),
      if (_newProducts > 0)
        (Icons.inventory_2_outlined, l10n.productsAddedRates(_newProducts)),
      if (_supplier && bill.buyer != null)
        (Icons.visibility_off_outlined, l10n.skippedBuyer(bill.buyer!)),
    ];

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        AppCard(
          child: InkWell(
            key: const Key('reviewParty'),
            onTap: _pickParty,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      PartyAvatar(name: name ?? '?', size: 42),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name ??
                                  (_supplier
                                      ? l10n.pickSupplier
                                      : l10n.pickCustomer),
                              key: const Key('reviewPartyName'),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (_supplier && bill.phone != null)
                              Text(bill.phone!, style: muted),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (bill.invoiceNo != null)
                            Text(l10n.invoiceNo(bill.invoiceNo!), style: muted),
                          if (bill.date != null)
                            Text(shortDate(l10n, bill.date!), style: muted),
                        ],
                      ),
                    ],
                  ),
                  if (_party == null && name != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_add_alt_1_outlined,
                          size: 16,
                          color: AppColors.indigo,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _supplier
                                ? l10n.newSupplierWillSave
                                : l10n.newCustomerWillSave,
                            key: const Key('reviewNewParty'),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.indigo,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (_items.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 7),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.itemsCaps(_items.length), style: _caps),
                Text(l10n.netValueCaps, style: _caps),
              ],
            ),
          ),
          AppCard(
            child: Column(
              children: [
                for (final (i, it) in _items.indexed) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      indent: 14,
                      color: AppColors.separator,
                    ),
                  InkWell(
                    key: ValueKey('reviewItem$i'),
                    onTap: () => _editItem(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  it.name,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  l10n.qtyTimesRate(
                                    qtyText(it.qty),
                                    fmt.number(it.rate),
                                  ),
                                  style: muted,
                                ),
                              ],
                            ),
                          ),
                          amount(it.amount),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        AppCard(
          child: Column(
            children: [
              InkWell(
                key: const Key('reviewTotal'),
                onTap: () async {
                  final v = await _askAmount(l10n.billTotal, _total);
                  if (v != null && v > 0) setState(() => _total = v);
                },
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: l10n.billTotal),
                              if (_items.isNotEmpty)
                                TextSpan(
                                  text:
                                      ' · ${match ? l10n.itemsMatch : l10n.itemsComeTo(fmt.format(sum))}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: match
                                        ? AppColors.green
                                        : AppColors.amber,
                                  ),
                                ),
                            ],
                          ),
                          key: const Key('reviewTotalLabel'),
                        ),
                      ),
                      amount(_total, size: 16),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1, color: AppColors.separator),
              InkWell(
                key: const Key('reviewPaid'),
                onTap: () async {
                  final v = await _askAmount(l10n.paidNow, _paid);
                  if (v != null && v <= _total) setState(() => _paid = v);
                },
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: l10n.paidNow,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (_paid > 0 && _paid == (bill.paid ?? 0))
                                TextSpan(
                                  text: ' · ${l10n.handwrittenCheck}',
                                  style: const TextStyle(
                                    color: AppColors.amber,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      amount(_paid, color: AppColors.green),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1, color: AppColors.separator),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.addToNamesKhata((name ?? '').split(' ').first),
                      ),
                    ),
                    amount(owed, color: AppColors.red, size: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: BillPhotoBox(path: widget.args.photo.photo, height: 120),
        ),
        for (final (icon, text) in notes)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 16, color: AppColors.muted),
                const SizedBox(width: 8),
                Expanded(child: Text(text, style: muted)),
              ],
            ),
          ),
      ],
    );
  }
}

const _caps = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w700,
  letterSpacing: 0.7,
  color: AppColors.muted,
);
