import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/prefs.dart';
import '../../../../app/providers.dart';
import '../../../../core/domain/party_kind.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/platform/contact_picker.dart';
import '../../../../core/region/phone.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/form_widgets.dart';
import '../../../../shared/widgets/toast.dart';
import 'onb_scaffold.dart';

/// Step 5: first customer (contacts, type, import; paper scan is "Coming
/// soon").
class CustomerStep extends ConsumerWidget {
  const CustomerStep({super.key, required this.onDone});

  final Future<void> Function() onDone;

  Future<void> _typeName(BuildContext context, WidgetRef ref) async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _QuickCustomerSheet(),
    );
    if (added ?? false) await onDone();
  }

  Future<void> _fromContacts(BuildContext context, WidgetRef ref) async {
    final c = await ref.read(contactPickerProvider).pick();
    if (c == null || c.name.isEmpty) return;
    final prefs = ref.read(appPrefsProvider);
    await ref
        .read(shopRepositoryProvider)
        .addParty(
          businessId: prefs.businessId!,
          kind: PartyKind.customer,
          name: c.name,
          phone: c.phone == null
              ? null
              : Phone.toE164(c.phone!, prefs.country.dialCode),
        );
    await onDone();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return OnbScaffold(
      step: 4,
      title: l10n.addFirstCustomer,
      subtitle: l10n.addFirstCustomerSub,
      bottom: TextButton(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.muted,
          minimumSize: const Size.fromHeight(48),
        ),
        onPressed: onDone,
        child: Text(l10n.doItLater),
      ),
      children: [
        const SizedBox(height: 20),
        AppCard(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              OptionTile(
                icon: Icons.contacts_rounded,
                title: l10n.pickFromContacts,
                subtitle: l10n.fastestWay,
                onTap: () => _fromContacts(context, ref),
              ),
              const Divider(indent: 72),
              OptionTile(
                icon: Icons.keyboard_rounded,
                title: l10n.typeAName,
                subtitle: l10n.nameAndNumber,
                onTap: () => _typeName(context, ref),
              ),
              const Divider(indent: 72),
              OptionTile(
                icon: Icons.upload_file_rounded,
                title: l10n.importFromExcel,
                subtitle: l10n.bringOldRecord,
                onTap: () => showToast(context, l10n.comingSoon),
              ),
              const Divider(indent: 72),
              OptionTile(
                icon: Icons.document_scanner_rounded,
                title: l10n.scanPaperPage,
                subtitle: l10n.comingSoon,
                enabled: false,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: Row(
            children: [
              const Icon(
                Icons.local_shipping_rounded,
                size: 18,
                color: AppColors.supplierLine,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.suppliersToo,
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickCustomerSheet extends ConsumerStatefulWidget {
  const _QuickCustomerSheet();

  @override
  ConsumerState<_QuickCustomerSheet> createState() =>
      _QuickCustomerSheetState();
}

class _QuickCustomerSheetState extends ConsumerState<_QuickCustomerSheet> {
  final _name = TextEditingController();
  final _phone = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) return;
    final prefs = ref.read(appPrefsProvider);
    await ref
        .read(shopRepositoryProvider)
        .addParty(
          businessId: prefs.businessId!,
          kind: PartyKind.customer,
          name: _name.text,
          phone: Phone.toE164(_phone.text, prefs.country.dialCode),
        );
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabeledField(
            label: l10n.name,
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          ),
          LabeledField(
            label: '${l10n.mobileNumber} (${l10n.optional})',
            controller: _phone,
            keyboardType: TextInputType.phone,
            onSubmitted: (_) => _save(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: FilledButton(onPressed: _save, child: Text(l10n.add)),
          ),
        ],
      ),
    );
  }
}
