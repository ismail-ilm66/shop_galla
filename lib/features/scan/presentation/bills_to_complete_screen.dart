import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/router.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/money_format.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/bill_photo.dart';
import '../../entries/application/entry_providers.dart';
import '../../entries/presentation/entry_text.dart';
import '../application/pending_bills.dart';
import 'scan_flow.dart';

/// Bills to complete (brief §7.3 #14, canvas ToComplete): everything saved
/// with total + photo, newest first, each with "Add details".
class BillsToCompleteScreen extends ConsumerWidget {
  const BillsToCompleteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final bills = ref.watch(pendingBillsProvider).value ?? const <Entry>[];
    final names = ref.watch(partyNamesProvider).value ?? const {};

    String when(Entry e) {
      final day = relativeDay(l10n, e.date);
      return dayOf(DateTime.now()).difference(dayOf(e.date)).inDays < 2
          ? '$day, ${timeOfDay(l10n, e.date)}'
          : day;
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        toolbarHeight: 64,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              bills.isEmpty
                  ? l10n.billsToComplete
                  : l10n.billsToCompleteCount(bills.length),
            ),
            Text(
              l10n.billsToCompleteSub,
              maxLines: 2,
              style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('billsScan'),
            tooltip: l10n.scanBill,
            icon: const Icon(Icons.document_scanner_outlined),
            onPressed: () => startScan(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE7F4EE),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_outlined,
                  size: 20,
                  color: AppColors.green,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.balancesAlreadyRight,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF0D5B3C),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (bills.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 40, 32, 0),
              child: Text(
                l10n.noBillsWaiting,
                key: const Key('noBillsWaiting'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted),
              ),
            )
          else
            AppCard(
              child: Column(
                children: [
                  for (final (i, e) in bills.indexed) ...[
                    if (i > 0)
                      const Divider(
                        height: 1,
                        indent: 14,
                        color: AppColors.separator,
                      ),
                    _BillRow(
                      key: ValueKey('pendingBill${e.id}'),
                      entry: e,
                      title: e.partyId == null
                          ? l10n.cashSale
                          : (names[e.partyId] ?? ''),
                      subtitle: e.partyId == null
                          ? when(e)
                          : '${kindVerb(l10n, e.kind)} · ${when(e)}',
                      fmt: fmt,
                      onTap: () => context.push(Routes.completeBill(e.id)),
                    ),
                  ],
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.notifications_none_rounded,
                  size: 16,
                  color: AppColors.muted,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    l10n.remindAt9,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({
    super.key,
    required this.entry,
    required this.title,
    required this.subtitle,
    required this.fmt,
    required this.onTap,
  });

  final Entry entry;
  final String title;
  final String subtitle;
  final MoneyFormat fmt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final e = entry;
    final moneyIn = e.kind == EntryKind.cashIn || e.kind == EntryKind.got;
    final parts = fmt.parts(e.amount);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          children: [
            if (e.thumbPath != null || e.photoPath != null)
              BillThumb(
                path: e.thumbPath ?? e.photoPath!,
                size: 48,
                onTap: () => showBillPhoto(context, e.photoPath!),
              )
            else
              const SizedBox.square(
                dimension: 48,
                child: Icon(
                  Icons.receipt_long_outlined,
                  color: AppColors.muted,
                ),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AmountText(
                  symbol: parts.symbol,
                  number: parts.number,
                  size: 15,
                  symbolSize: 11,
                  color: moneyIn ? AppColors.green : AppColors.red,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.addDetails,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.indigo,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
