import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatters.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/ledger_repository.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/party_avatar.dart';
import '../../../shared/widgets/toast.dart';
import '../application/entry_providers.dart';
import '../application/entry_rules.dart';
import 'entry_details_sheet.dart';
import 'entry_text.dart';

/// Trash (brief §7.8 #37): deleted entries for 30 days, then removed for
/// good. Restore puts the money back on the party and account.
class TrashScreen extends ConsumerWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final rows = ref.watch(trashProvider).value;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.trash),
            Text(
              l10n.trashSub,
              style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
            ),
          ],
        ),
      ),
      body: rows == null
          ? const SizedBox.shrink()
          : rows.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.delete_outline_rounded,
                    size: 48,
                    color: AppColors.dashed,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.trashEmpty,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: rows.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) => _TrashTile(row: rows[i]),
            ),
    );
  }
}

class _TrashTile extends ConsumerWidget {
  const _TrashTile({required this.row});

  final TrashRow row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final e = row.entry;
    final deletedAt = e.deletedAt!;
    final left =
        LedgerRepository.trashDays -
        dayOf(DateTime.now()).difference(dayOf(deletedAt)).inDays;
    final name = row.partyName ?? row.accountName ?? '';
    final title =
        '${kindVerb(l10n, e.kind)} · '
        '${entryTitle(l10n, e, account: row.accountName)}';
    final p = fmt.parts(e.amount);
    final color = e.kind == EntryKind.opening
        ? AppColors.ink
        : (EntryRules.raisesBalance(e.kind) ? AppColors.red : AppColors.green);
    final when = dayOf(deletedAt) == dayOf(DateTime.now())
        ? '${l10n.today}, ${timeOfDay(l10n, deletedAt)}'
        : monthDay(l10n, deletedAt);
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.cardBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => showEntryDetails(context, e.id),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              PartyAvatar(name: name.isEmpty ? '?' : name),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$when · ${l10n.daysLeft(left < 0 ? 0 : left)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AmountText(
                    symbol: p.symbol,
                    number: p.number,
                    size: 15,
                    symbolSize: 11,
                    color: color,
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton(
                    key: ValueKey('restore${e.id}'),
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      foregroundColor: AppColors.indigo,
                      side: const BorderSide(color: AppColors.fieldBorder),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () async {
                      await ref.read(ledgerRepositoryProvider).restoreEntries([
                        e.id,
                      ]);
                      if (context.mounted) {
                        showToast(context, l10n.entryRestored);
                      }
                    },
                    child: Text(l10n.restore),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
