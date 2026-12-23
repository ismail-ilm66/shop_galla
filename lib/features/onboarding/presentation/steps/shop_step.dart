import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/prefs.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/region/phone.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/form_widgets.dart';
import 'onb_scaffold.dart';

class ShopInput {
  const ShopInput({required this.name, this.phone, this.type});

  final String name;
  final String? phone;
  final String? type;
}

/// Shop types offered on "What do you sell?". Stored by key.
const shopTypes = <String, IconData>{
  'general': Icons.storefront_rounded,
  'wholesale': Icons.warehouse_rounded,
  'medical': Icons.medication_rounded,
  'mobile': Icons.smartphone_rounded,
  'bakery': Icons.bakery_dining_rounded,
  'clothes': Icons.checkroom_rounded,
  'hardware': Icons.hardware_rounded,
  'other': Icons.category_rounded,
};

String shopTypeLabel(AppLocalizations l10n, String key) => switch (key) {
  'general' => l10n.shopTypeGeneral,
  'wholesale' => l10n.shopTypeWholesale,
  'medical' => l10n.shopTypeMedical,
  'mobile' => l10n.shopTypeMobile,
  'bakery' => l10n.shopTypeBakery,
  'clothes' => l10n.shopTypeClothes,
  'hardware' => l10n.shopTypeHardware,
  _ => l10n.shopTypeOther,
};

/// Step 3: shop name, phone, and type.
class ShopStep extends ConsumerStatefulWidget {
  const ShopStep({super.key, required this.onNext});

  final Future<void> Function(ShopInput input) onNext;

  @override
  ConsumerState<ShopStep> createState() => _ShopStepState();
}

class _ShopStepState extends ConsumerState<ShopStep> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  String _type = 'general';
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit({bool skip = false}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final dial = ref.read(appPrefsProvider).country.dialCode;
    await widget.onNext(
      skip
          ? const ShopInput(name: '')
          : ShopInput(
              name: _name.text,
              phone: Phone.toE164(_phone.text, dial),
              type: _type,
            ),
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return OnbScaffold(
      step: 2,
      title: l10n.aboutYourShop,
      subtitle: l10n.printedOnSlips,
      onSkip: () => _submit(skip: true),
      onNext: _busy ? null : _submit,
      children: [
        const SizedBox(height: 8),
        LabeledField(
          label: l10n.shopName,
          controller: _name,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          maxLength: 60,
        ),
        LabeledField(
          label: l10n.shopPhoneOptional,
          controller: _phone,
          hint: '0300 1234567',
          keyboardType: TextInputType.phone,
          maxLength: 20,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
          child: Text(
            l10n.whatDoYouSell,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: LayoutBuilder(
            builder: (context, c) {
              final w = (c.maxWidth - 3 * 8) / 4;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final MapEntry(key: key, value: icon)
                      in shopTypes.entries)
                    SizedBox(
                      width: w,
                      child: _TypeTile(
                        icon: icon,
                        label: shopTypeLabel(l10n, key),
                        selected: _type == key,
                        onTap: () => setState(() => _type = key),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
          child: Text(
            l10n.shopTypeHint,
            style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
          ),
        ),
      ],
    );
  }
}

class _TypeTile extends StatelessWidget {
  const _TypeTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.indigo : AppColors.ink;
    return Material(
      color: selected ? const Color(0xFFEEF0FA) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? AppColors.indigo : AppColors.fieldBorder,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 66),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: fg, size: 22),
                const SizedBox(height: 5),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
