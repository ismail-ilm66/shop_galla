import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../data/db/app_database.dart';
import 'steps/customer_step.dart';
import 'steps/language_step.dart';
import 'steps/secure_step.dart';
import 'steps/shop_step.dart';
import 'steps/welcome_step.dart';

/// First launch (brief §7.11): Welcome → Language & country → Your shop →
/// Lock & backup → First customer → Home with a tip. No signup, no OTP.
/// Back goes to the previous step; on Welcome it leaves the app.
class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({super.key});

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  int _step = 0;

  void _go(int step) => setState(() => _step = step);

  Future<void> _saveShop(ShopInput input) async {
    final prefs = ref.read(appPrefsProvider);
    final notifier = ref.read(appPrefsProvider.notifier);
    final shop = ref.read(shopRepositoryProvider);
    final name = input.name.trim().isEmpty
        ? context.l10n.defaultShopName
        : input.name.trim();
    final country = prefs.country;
    final currency = prefs[PrefKeys.currency] ?? country.currencyCode;
    final existing = prefs.businessId;
    if (existing == null) {
      final id = await shop.createBusiness(
        name: name,
        phone: input.phone,
        type: input.type,
        country: country.iso,
        currency: currency,
        language: prefs.language.name,
      );
      await notifier.set(PrefKeys.businessId, '$id');
    } else {
      await shop.updateBusiness(
        existing,
        BusinessesCompanion(
          name: Value(name),
          phone: Value(input.phone),
          type: Value(input.type),
          country: Value(country.iso),
          currency: Value(currency),
        ),
      );
    }
  }

  Future<void> _finish() async {
    final notifier = ref.read(appPrefsProvider.notifier);
    if (ref.read(appPrefsProvider).businessId == null) {
      await _saveShop(const ShopInput(name: ''));
    }
    await notifier.set(PrefKeys.firstUseAt, DateTime.now().toIso8601String());
    await notifier.setFlag(PrefKeys.homeTipShown, false);
    await notifier.setFlag(PrefKeys.onboarded, true);
  }

  @override
  Widget build(BuildContext context) {
    final steps = <Widget>[
      WelcomeStep(onStart: () => _go(1)),
      LanguageStep(onNext: () => _go(2)),
      ShopStep(
        onNext: (input) async {
          await _saveShop(input);
          _go(3);
        },
      ),
      SecureStep(onNext: () => _go(4)),
      CustomerStep(onDone: _finish),
    ];
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step > 0) _go(_step - 1);
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: KeyedSubtree(key: ValueKey(_step), child: steps[_step]),
      ),
    );
  }
}
