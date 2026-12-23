import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/money/currency.dart';
import '../../../core/region/country.dart';
import '../../../core/theme/app_colors.dart';

/// Searchable country list in a bottom sheet.
Future<Country?> pickCountry(BuildContext context, Country current) {
  return showModalBottomSheet<Country>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _CountrySheet(current: current),
  );
}

class _CountrySheet extends StatefulWidget {
  const _CountrySheet({required this.current});

  final Country current;

  @override
  State<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<_CountrySheet> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final list = Country.all
        .where((c) => c.name.toLowerCase().contains(_q.toLowerCase()))
        .toList();
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              autofocus: false,
              onChanged: (v) => setState(() => _q = v),
              decoration: InputDecoration(
                hintText: context.l10n.searchCountry,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, i) {
                final c = list[i];
                return ListTile(
                  title: Text(c.name),
                  subtitle: Text('+${c.dialCode} · ${c.currencyCode}'),
                  trailing: c == widget.current
                      ? const Icon(Icons.check_rounded, color: AppColors.indigo)
                      : null,
                  onTap: () => Navigator.pop(context, c),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// All currencies in a bottom sheet.
Future<Currency?> pickCurrency(BuildContext context, Currency current) {
  return showModalBottomSheet<Currency>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.7,
      child: ListView(
        children: [
          for (final c in Currency.known)
            ListTile(
              leading: SizedBox(
                width: 40,
                child: Text(
                  c.symbol,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              title: Text(c.code),
              trailing: c == current
                  ? const Icon(Icons.check_rounded, color: AppColors.indigo)
                  : null,
              onTap: () => Navigator.pop(context, c),
            ),
        ],
      ),
    ),
  );
}
