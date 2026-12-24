import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/prefs.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/money/currency.dart';
import '../../../../core/region/country_detector.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../settings/presentation/region_pickers.dart';
import 'onb_scaffold.dart';

/// Step 2: language grid, detected country ("Country: Pakistan · Change")
/// and currency (brief §11).
class LanguageStep extends ConsumerStatefulWidget {
  const LanguageStep({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  ConsumerState<LanguageStep> createState() => _LanguageStepState();
}

class _LanguageStepState extends ConsumerState<LanguageStep> {
  @override
  void initState() {
    super.initState();
    final prefs = ref.read(appPrefsProvider);
    if (!prefs.hasCountry) _detect();
  }

  Future<void> _detect() async {
    final c = await const CountryDetector().detect();
    if (!mounted || ref.read(appPrefsProvider).hasCountry) return;
    final n = ref.read(appPrefsProvider.notifier);
    await n.set(PrefKeys.country, c.iso);
    await n.set(PrefKeys.currency, c.currencyCode);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return OnbScaffold(
      step: 1,
      title: l10n.chooseLanguage,
      subtitle: l10n.changeLaterInSettings,
      onSkip: widget.onNext,
      onNext: widget.onNext,
      children: const [LanguageCurrencyPicker()],
    );
  }
}

/// Language cards, country and currency: onboarding step 2 and
/// Settings → Language & currency.
class LanguageCurrencyPicker extends ConsumerWidget {
  const LanguageCurrencyPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final prefs = ref.watch(appPrefsProvider);
    final notifier = ref.read(appPrefsProvider.notifier);
    final country = prefs.country;
    final currency = Currency.of(
      prefs[PrefKeys.currency] ?? country.currencyCode,
    );
    final pills = <Currency>{
      country.currency,
      Currency.pkr,
      Currency.inr,
      Currency.bdt,
      Currency.of('AED'),
      currency,
    }.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.2,
            children: [
              for (final lang in AppLanguage.values)
                _LanguageCard(
                  language: lang,
                  selected: prefs.language == lang,
                  onTap: () => notifier.set(PrefKeys.language, lang.name),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.fieldBorder),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () async {
                final c = await pickCountry(context, country);
                if (c == null) return;
                await notifier.set(PrefKeys.country, c.iso);
                await notifier.set(PrefKeys.currency, c.currencyCode);
              },
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF0FA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.public_rounded,
                        color: AppColors.indigo,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.countryFoundFromPhone,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.muted,
                            ),
                          ),
                          Text(
                            country.name,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      l10n.change,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.indigo,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Text(
            l10n.currency,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
          child: Text(
            l10n.currencyFromCountry,
            style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in pills)
                ChoiceChip(
                  label: Text(
                    c.symbol == c.code ? c.code : '${c.symbol} ${c.code}',
                  ),
                  selected: c == currency,
                  showCheckmark: false,
                  selectedColor: AppColors.indigo,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: c == currency ? Colors.white : AppColors.ink,
                  ),
                  onSelected: (_) => notifier.set(PrefKeys.currency, c.code),
                ),
              ActionChip(
                label: Text(l10n.more),
                onPressed: () async {
                  final c = await pickCurrency(context, currency);
                  if (c != null) await notifier.set(PrefKeys.currency, c.code);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.language,
    required this.selected,
    required this.onTap,
  });

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  static const _english = {
    AppLanguage.en: 'English',
    AppLanguage.ur: 'Urdu',
    AppLanguage.hi: 'Hindi',
    AppLanguage.bn: 'Bangla',
  };

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected ? AppColors.indigo : AppColors.fieldBorder,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    language.nativeName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    _english[language]!,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const PositionedDirectional(
                top: 8,
                end: 8,
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 20,
                  color: AppColors.indigo,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
