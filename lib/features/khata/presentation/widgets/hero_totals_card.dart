import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/formatters.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/amount_text.dart';
import '../../application/khata_providers.dart';

/// Indigo "You'll get / You'll give" card with the 30+ days overdue strip.
class HeroTotalsCard extends ConsumerWidget {
  const HeroTotalsCard({super.key, this.onOverdueTap});

  final VoidCallback? onOverdueTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final t = ref.watch(khataTotalsProvider).value;
    final overdue = ref.watch(customerDuesByAgeProvider).value?.over30 ?? 0;

    Widget column(String title, int amount, String sub, Color color) {
      final p = fmt.parts(amount);
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.75),
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: AmountText(
                symbol: p.symbol,
                number: p.number,
                size: 26,
                symbolSize: 17,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment(-0.6, -1),
          end: Alignment(0.6, 1),
          colors: [
            AppColors.indigoLight,
            AppColors.indigo,
            AppColors.indigoDark,
          ],
          stops: [0, 0.55, 1],
        ),
      ),
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              children: [
                column(
                  l10n.youWillGet,
                  t?.toGet ?? 0,
                  l10n.fromCustomers(t?.customersOwing ?? 0),
                  AppColors.heroGet,
                ),
                Container(
                  width: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  color: Colors.white.withValues(alpha: 0.18),
                ),
                column(
                  l10n.youWillGive,
                  t?.toGive ?? 0,
                  l10n.toSuppliers(t?.suppliersOwed ?? 0),
                  AppColors.heroGive,
                ),
              ],
            ),
          ),
          if (overdue > 0) ...[
            const SizedBox(height: 14),
            Material(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: onOverdueTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 18,
                        color: AppColors.saffron,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.overdue30(fmt.format(overdue)),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
