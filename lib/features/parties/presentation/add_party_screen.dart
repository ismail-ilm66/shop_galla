import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../core/domain/party_kind.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/platform/contact_picker.dart';
import '../../../core/region/phone.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/amount_field.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/discard_guard.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../../../shared/widgets/toast.dart';
import '../application/party_providers.dart';

/// Add customer + limit (brief §7.8 #28), Add supplier, and Edit.
class AddPartyScreen extends ConsumerStatefulWidget {
  const AddPartyScreen({super.key, required this.kind, this.editId});

  final PartyKind kind;

  /// Set to edit an existing party.
  final int? editId;

  @override
  ConsumerState<AddPartyScreen> createState() => _AddPartyScreenState();
}

class _AddPartyScreenState extends ConsumerState<AddPartyScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  int? _opening;
  bool _openingIsDue = true;
  int? _limit;
  PartyTag _tag = PartyTag.none;
  bool _loaded = false;
  bool _saving = false;
  final Key _openingKey = UniqueKey();

  static const _limitPresets = [200000, 500000, 1000000];

  PartyKind? _loadedKind;

  bool get _editing => widget.editId != null;
  PartyKind get _kind => _loadedKind ?? widget.kind;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
    if (!_editing) _loaded = true;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _load(Party p) {
    if (_loaded) return;
    _loaded = true;
    _loadedKind = p.kind;
    _name.text = p.name;
    final dial = ref.read(appPrefsProvider).country.dialCode;
    _phone.text = p.phone == null ? '' : Phone.display(p.phone!, dial);
    _limit = p.creditLimit;
    _tag = p.tag;
  }

  Future<void> _pickContact() async {
    final c = await ref.read(contactPickerProvider).pick();
    if (c == null || !mounted) return;
    setState(() {
      if (c.name.isNotEmpty) _name.text = c.name;
      _phone.text = c.phone ?? '';
    });
    if (c.phone == null) showToast(context, context.l10n.contactNoNumber);
  }

  Future<int?> _askLimit() async {
    final l10n = context.l10n;
    int? value;
    final fmt = ref.read(moneyFormatProvider);
    return showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.creditLimit),
        content: AmountField(
          autofocus: true,
          symbol: fmt.currency.symbol,
          onChanged: (v) => value = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, value),
            child: Text(l10n.done),
          ),
        ],
      ),
    );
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
    final prefs = ref.read(appPrefsProvider);
    final shop = ref.read(shopRepositoryProvider);
    final phone = Phone.toE164(_phone.text, prefs.country.dialCode);
    final limit = _kind.isCustomer ? _limit : null;
    try {
      if (_editing) {
        await shop.updateParty(
          widget.editId!,
          PartiesCompanion(
            name: Value(name),
            phone: Value(phone),
            creditLimit: Value(limit),
            tag: Value(_tag),
          ),
        );
        if (mounted) context.pop();
        return;
      }
      final opening = (_opening ?? 0) * (_openingIsDue ? 1 : -1);
      final id = await shop.addParty(
        businessId: ref.read(businessIdProvider),
        kind: _kind,
        name: name,
        phone: phone,
        tag: _tag,
        creditLimit: limit,
        openingBalance: opening,
      );
      if (mounted) context.pushReplacement(Routes.party(id));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final isCustomer = _kind.isCustomer;
    if (_editing) {
      final p = ref.watch(partyProvider(widget.editId!)).value;
      if (p != null) _load(p);
    }
    final title = _editing
        ? (isCustomer ? l10n.editCustomer : l10n.editSupplier)
        : (isCustomer ? l10n.addCustomer : l10n.addSupplier);

    Widget pill(String label, bool on, VoidCallback onTap, {Color? onColor}) =>
        Expanded(
          child: Material(
            color: on ? (onColor ?? AppColors.indigo) : Colors.white,
            shape: StadiumBorder(
              side: BorderSide(
                color: on
                    ? (onColor ?? AppColors.indigo)
                    : AppColors.fieldBorder,
              ),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onTap,
              child: SizedBox(
                height: 40,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: on ? Colors.white : AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

    final customLimit = _limit != null && !_limitPresets.contains(_limit);

    return DiscardGuard(
      entry: false,
      dirty: !_editing && _name.text.trim().isNotEmpty && !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            if (!_editing)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                child: Material(
                  color: const Color(0xFFEEF0FA),
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: _pickContact,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              Icons.contacts_rounded,
                              color: AppColors.indigo,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.pickFromContacts,
                                  style: const TextStyle(
                                    color: AppColors.indigo,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  l10n.nameFillsItself,
                                  style: const TextStyle(
                                    color: AppColors.indigo,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.indigo,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            LabeledField(
              fieldKey: const Key('partyName'),
              label: l10n.name,
              controller: _name,
              autofocus: !_editing,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              maxLength: 60,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            ),
            LabeledField(
              fieldKey: const Key('partyPhone'),
              label: l10n.mobileNumber,
              controller: _phone,
              hint: '0300 1234567',
              keyboardType: TextInputType.phone,
              maxLength: 20,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            ),
            if (!_editing) ...[
              _label(l10n.oldBalanceOptional),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AmountField(
                  key: _openingKey,
                  symbol: fmt.currency.symbol,
                  onChanged: (v) => setState(() => _opening = v),
                ),
              ),
              if ((_opening ?? 0) > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      pill(
                        l10n.theyOweYou,
                        _openingIsDue,
                        () => setState(() => _openingIsDue = true),
                        onColor: AppColors.red,
                      ),
                      const SizedBox(width: 8),
                      pill(
                        l10n.youOweThem,
                        !_openingIsDue,
                        () => setState(() => _openingIsDue = false),
                        onColor: AppColors.green,
                      ),
                    ],
                  ),
                ),
            ],
            if (isCustomer) ...[
              _label(l10n.creditLimit),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    pill(l10n.none, _limit == null, () {
                      setState(() => _limit = null);
                    }),
                    for (final v in _limitPresets) ...[
                      const SizedBox(width: 8),
                      pill(fmt.number(v), _limit == v, () {
                        setState(() => _limit = v);
                      }),
                    ],
                    const SizedBox(width: 8),
                    pill(
                      customLimit ? fmt.number(_limit!) : l10n.other,
                      customLimit,
                      () async {
                        final v = await _askLimit();
                        if (v != null && v > 0) setState(() => _limit = v);
                      },
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                child: Text(
                  l10n.limitWarnHint,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ),
              _label(l10n.tag),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (t, label) in [
                      (PartyTag.regular, l10n.tagRegular),
                      (PartyTag.goodPayer, l10n.tagGoodPayer),
                      (PartyTag.latePayer, l10n.tagLatePayer),
                    ])
                      ChoiceChip(
                        label: Text(label),
                        selected: _tag == t,
                        showCheckmark: false,
                        selectedColor: t == PartyTag.goodPayer
                            ? const Color(0xFFE3F3EB)
                            : AppColors.indigo,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: _tag != t
                              ? AppColors.ink
                              : t == PartyTag.goodPayer
                              ? AppColors.green
                              : Colors.white,
                        ),
                        onSelected: (_) => setState(
                          () => _tag = _tag == t ? PartyTag.none : t,
                        ),
                      ),
                  ],
                ),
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
          child: BigButton(
            key: const Key('savePartyButton'),
            label: _editing
                ? l10n.save
                : (isCustomer ? l10n.saveCustomer : l10n.saveSupplier),
            icon: Icons.check_rounded,
            color: AppColors.indigo,
            onPressed: _saving ? null : _save,
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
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
