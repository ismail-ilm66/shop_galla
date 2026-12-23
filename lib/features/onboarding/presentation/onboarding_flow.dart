import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/l10n.dart';

/// First-launch flow. (Placeholder until M1: creates the shop and goes Home.)
class OnboardingFlow extends ConsumerWidget {
  const OnboardingFlow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: FilledButton(
          onPressed: () async {
            final prefs = ref.read(appPrefsProvider.notifier);
            final id = await ref
                .read(shopRepositoryProvider)
                .createBusiness(name: 'My shop');
            await prefs.set(PrefKeys.businessId, '$id');
            await prefs.setFlag(PrefKeys.onboarded, true);
          },
          child: Text(context.l10n.next),
        ),
      ),
    );
  }
}
