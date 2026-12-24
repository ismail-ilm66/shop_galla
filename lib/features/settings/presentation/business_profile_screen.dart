import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/region/phone.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/discard_guard.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../../../shared/widgets/toast.dart';
import '../../onboarding/presentation/steps/shop_step.dart';

/// More → Business profile: the shop's name, phone, address and type, as
/// printed on slips and PDFs.
class BusinessProfileScreen extends ConsumerStatefulWidget {
  const BusinessProfileScreen({super.key});

  @override
  ConsumerState<BusinessProfileScreen> createState() =>
      _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends ConsumerState<BusinessProfileScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  String _type = 'general';
  Business? _loaded;
  bool _dirty = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  void _load(Business b) {
    if (_loaded != null) return;
    _loaded = b;
    final dial = ref.read(appPrefsProvider).country.dialCode;
    _name.text = b.name;
    _phone.text = b.phone == null ? '' : Phone.display(b.phone!, dial);
    _address.text = b.address ?? '';
    _type = b.type ?? 'general';
  }

  Future<void> _save() async {
    final b = _loaded;
    final name = _name.text.trim();
    if (b == null || name.isEmpty) return;
    final dial = ref.read(appPrefsProvider).country.dialCode;
    final address = _address.text.trim();
    await ref
        .read(shopRepositoryProvider)
        .updateBusiness(
          b.id,
          BusinessesCompanion(
            name: Value(name),
            phone: Value(Phone.toE164(_phone.text, dial)),
            address: Value(address.isEmpty ? null : address),
            type: Value(_type),
          ),
        );
    if (!mounted) return;
    setState(() => _dirty = false);
    showToast(context, context.l10n.saved);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final business = ref.watch(currentBusinessProvider).value;
    if (business != null) _load(business);
    void touched(_) {
      if (!_dirty) setState(() => _dirty = true);
    }

    return DiscardGuard(
      dirty: _dirty,
      entry: false,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.businessProfile)),
        body: business == null
            ? const SizedBox.shrink()
            : ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                    child: Text(
                      l10n.printedOnSlipsShort,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ),
                  LabeledField(
                    fieldKey: const Key('profileName'),
                    label: l10n.shopName,
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    maxLength: 60,
                    onChanged: touched,
                  ),
                  LabeledField(
                    fieldKey: const Key('profilePhone'),
                    label: l10n.shopPhoneOptional,
                    controller: _phone,
                    hint: '0300 1234567',
                    keyboardType: TextInputType.phone,
                    maxLength: 20,
                    onChanged: touched,
                  ),
                  LabeledField(
                    fieldKey: const Key('profileAddress'),
                    label: l10n.address,
                    controller: _address,
                    maxLength: 120,
                    onChanged: touched,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                    child: Text(
                      l10n.whatDoYouSell,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final MapEntry(key: key, value: icon)
                            in shopTypes.entries)
                          ChoiceChip(
                            key: ValueKey('profileType_$key'),
                            avatar: Icon(icon, size: 18),
                            label: Text(shopTypeLabel(l10n, key)),
                            selected: _type == key,
                            showCheckmark: false,
                            onSelected: (_) => setState(() {
                              _type = key;
                              _dirty = true;
                            }),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SizedBox(
              height: 52,
              child: FilledButton(
                key: const Key('profileSave'),
                onPressed: _dirty && _name.text.trim().isNotEmpty
                    ? _save
                    : null,
                child: Text(l10n.save),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
