import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../data/db/app_database.dart';
import '../../onboarding/presentation/steps/language_step.dart';

/// More → Language & currency (brief §11): the same choices as onboarding;
/// country and currency also go to the business, which formats money.
class LanguageSettingsScreen extends ConsumerWidget {
  const LanguageSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    ref.listen(
      appPrefsProvider.select(
        (p) => (p[PrefKeys.country], p[PrefKeys.currency]),
      ),
      (_, next) {
        final b = ref.read(currentBusinessProvider).value;
        if (b == null) return;
        unawaited(
          ref
              .read(shopRepositoryProvider)
              .updateBusiness(
                b.id,
                BusinessesCompanion(
                  country: next.$1 == null
                      ? const Value.absent()
                      : Value(next.$1!),
                  currency: next.$2 == null
                      ? const Value.absent()
                      : Value(next.$2!),
                ),
              ),
        );
      },
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.languageAndCurrency)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: const [LanguageCurrencyPicker()],
      ),
    );
  }
}
