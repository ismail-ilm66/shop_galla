import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/region/banks.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/amount_field.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/discard_guard.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../../../shared/widgets/segmented_tabs.dart';
import '../../../shared/widgets/toast.dart';

/// Add account + opening balance (brief §7.8 #33): type, bank, name, last
/// 4 digits, opening balance "as of" a date, show on slips.
class AddAccountScreen extends ConsumerStatefulWidget {
  const AddAccountScreen({super.key});

  @override
  ConsumerState<AddAccountScreen> createState() => _AddAccountScreenState();
}

class _AddAccountScreenState extends ConsumerState<AddAccountScreen> {
  static const _types = [
    AccountType.cash,
    AccountType.bank,
    AccountType.wallet,
    AccountType.other,
  ];

  AccountType _type = AccountType.bank;
  String? _provider;
  final _name = TextEditingController();
  final _last4 = TextEditingController();
  int? _opening;
  DateTime _asOf = dayOf(DateTime.now());
  bool _showOnSlips = false;
  bool _saving = false;
  bool _nameTouched = false;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
    _last4.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _last4.dispose();
    super.dispose();
  }

  void _pickProvider(String name) {
    setState(() {
      _provider = name;
      // Fill the name until the user types their own.
      if (!_nameTouched) _name.text = name;
    });
  }

  Future<void> _typeBank() async {
    final l10n = context.l10n;
    final c = TextEditingController();
    final v = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.typeBankName),
        content: TextField(
          controller: c,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, c.text),
            child: Text(l10n.done),
          ),
        ],
      ),
    );
    c.dispose();
    if (v != null && v.trim().isNotEmpty) _pickProvider(v.trim());
  }

  Future<void> _pickAsOf() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _asOf,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked != null) setState(() => _asOf = picked);
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final name = _name.text.trim();
    if (name.isEmpty) {
      showToast(context, l10n.enterName);
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);
    final last4 = _last4.text.trim();
    await ref
        .read(shopRepositoryProvider)
        .addAccount(
          businessId: ref.read(businessIdProvider),
          type: _type,
          name: name,
          bankName: _provider,
          last4: last4.length == 4 ? last4 : null,
          openingBalance: _opening ?? 0,
          openingDate: _asOf,
          showOnSlips: _showOnSlips,
        );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final iso = ref.watch(appPrefsProvider.select((p) => p.country.iso));
    final providers = switch (_type) {
      AccountType.bank => Banks.banksFor(iso),
      AccountType.wallet => Banks.walletsFor(iso),
      _ => const <String>[],
    };
    final showProviders =
        _type == AccountType.bank || _type == AccountType.wallet;
    final last4 = _last4.text.trim();
    final slipName = [
      if (_name.text.trim().isNotEmpty) _name.text.trim(),
      if (last4.length == 4) '****$last4',
    ].join(' ');
    final dirty = _name.text.trim().isNotEmpty || (_opening ?? 0) > 0;
    final typeLabels = [
      l10n.typeCash,
      l10n.typeBank,
      l10n.typeWallet,
      l10n.typeOther,
    ];

    return DiscardGuard(
      entry: false,
      dirty: dirty && !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.addAccount),
              Text(
                l10n.cashBankWalletSub,
                style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: SegmentedTabs(
                labels: typeLabels,
                selected: _types.indexOf(_type),
                onChanged: (i) => setState(() {
                  _type = _types[i];
                  _provider = null;
                  if (!_nameTouched) {
                    _name.text = _type == AccountType.cash ? l10n.typeCash : '';
                  }
                }),
              ),
            ),
            if (showProviders) ...[
              _label(_type == AccountType.bank ? l10n.typeBank : l10n.wallet),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final b in providers)
                      ChoiceChip(
                        label: Text(b),
                        selected: _provider == b,
                        showCheckmark: false,
                        selectedColor: AppColors.indigo,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: _provider == b ? Colors.white : AppColors.ink,
                        ),
                        onSelected: (_) => _pickProvider(b),
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.add_rounded, size: 18),
                      label: Text(
                        _provider != null && !providers.contains(_provider)
                            ? _provider!
                            : (_type == AccountType.bank
                                  ? l10n.moreBanks
                                  : l10n.typeOther),
                      ),
                      onPressed: _typeBank,
                    ),
                  ],
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: LabeledField(
                      fieldKey: const Key('accountName'),
                      label: l10n.accountName,
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      maxLength: 40,
                      padding: EdgeInsets.zero,
                      onChanged: (_) => _nameTouched = true,
                    ),
                  ),
                  if (_type != AccountType.cash) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: LabeledField(
                        fieldKey: const Key('accountLast4'),
                        label: l10n.last4,
                        controller: _last4,
                        hint: '4417',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            _label(l10n.openingBalance),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                l10n.moneyInItNow,
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: AmountField(
                      key: const Key('accountOpening'),
                      symbol: fmt.currency.symbol,
                      onChanged: (v) => setState(() => _opening = v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  PillButton(
                    icon: Icons.calendar_today_outlined,
                    label: l10n.asOf(shortDate(l10n, _asOf)),
                    onPressed: _pickAsOf,
                  ),
                ],
              ),
            ),
            if (_type != AccountType.cash)
              SwitchListTile(
                contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                value: _showOnSlips,
                onChanged: (v) => setState(() => _showOnSlips = v),
                title: Text(l10n.showOnSlips),
                subtitle: slipName.isEmpty
                    ? null
                    : Text(l10n.slipPreview(slipName)),
              ),
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF0FA),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.indigo,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.openingNotIncome,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.indigo,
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
          child: BigButton(
            key: const Key('saveAccountButton'),
            label: l10n.saveAccount,
            icon: Icons.check_rounded,
            color: AppColors.indigo,
            onPressed: _saving ? null : _save,
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: AppColors.muted,
      ),
    ),
  );
}
