import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/prefs.dart';
import '../../../../app/providers.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/form_widgets.dart';
import '../../application/khata_providers.dart';
import '../../data/khata_queries.dart';

Future<void> showBusinessSwitcher(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _BusinessSheet(),
    );

class _BusinessSheet extends ConsumerWidget {
  const _BusinessSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final list = ref.watch(businessesProvider).value ?? const [];
    final current = ref.watch(businessIdProvider);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final b in list)
            ListTile(
              leading: const Icon(Icons.storefront_rounded),
              title: Text(b.name),
              trailing: b.id == current
                  ? const Icon(Icons.check_rounded, color: AppColors.indigo)
                  : null,
              onTap: () async {
                await ref
                    .read(appPrefsProvider.notifier)
                    .set(PrefKeys.businessId, '${b.id}');
                if (context.mounted) Navigator.pop(context);
              },
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.add_business_rounded),
            title: Text(l10n.addBusiness),
            onTap: () async {
              final name = await _askName(context);
              if (name == null || name.trim().isEmpty) return;
              final prefs = ref.read(appPrefsProvider);
              final cur = ref.read(currentBusinessProvider).value;
              final id = await ref
                  .read(shopRepositoryProvider)
                  .createBusiness(
                    name: name,
                    country: prefs.country.iso,
                    currency: cur?.currency ?? prefs.country.currencyCode,
                    language: prefs.language.name,
                  );
              await ref
                  .read(appPrefsProvider.notifier)
                  .set(PrefKeys.businessId, '$id');
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Future<String?> _askName(BuildContext context) {
    final c = TextEditingController();
    final l10n = context.l10n;
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.addBusiness),
        content: LabeledField(
          label: l10n.shopName,
          controller: c,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          padding: EdgeInsets.zero,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, c.text),
            child: Text(l10n.add),
          ),
        ],
      ),
    ).whenComplete(c.dispose);
  }
}

/// Sort + filter for the Home party list.
Future<(PartySort, PartyFilter)?> showFilterSheet(
  BuildContext context,
  PartySort sort,
  PartyFilter filter,
) {
  return showModalBottomSheet<(PartySort, PartyFilter)>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      var s = sort;
      var f = filter;
      return StatefulBuilder(
        builder: (context, setState) {
          String sortLabel(PartySort x) => switch (x) {
            PartySort.recent => l10n.sortRecent,
            PartySort.highest => l10n.sortHighest,
            PartySort.name => l10n.sortName,
            PartySort.oldestDue => l10n.sortOldestDue,
          };
          String filterLabel(PartyFilter x) => switch (x) {
            PartyFilter.all => l10n.filterAll,
            PartyFilter.due => l10n.due,
            PartyFilter.advance => l10n.filterAdvance,
            PartyFilter.settled => l10n.filterSettled,
          };
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.show,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final x in PartyFilter.values)
                        ChoiceChip(
                          label: Text(filterLabel(x)),
                          selected: f == x,
                          onSelected: (_) => setState(() => f = x),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.sortBy,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  RadioGroup<PartySort>(
                    groupValue: s,
                    onChanged: (v) => setState(() => s = v ?? s),
                    child: Column(
                      children: [
                        for (final x in PartySort.values)
                          RadioListTile<PartySort>(
                            contentPadding: EdgeInsets.zero,
                            value: x,
                            title: Text(sortLabel(x)),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context, (s, f)),
                      child: Text(l10n.done),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
