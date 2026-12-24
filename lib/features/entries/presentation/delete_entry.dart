import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatters.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/effects.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/buttons.dart';
import '../../security/application/sensitive_guard.dart';
import 'entry_text.dart';

/// Delete confirm (brief §7.8 #36): balance before / after, Trash for 30
/// days, PIN when App lock is on; then a snackbar with Undo (#37).
/// Returns true when the entry was deleted.
Future<bool> deleteEntryFlow(
  BuildContext context,
  WidgetRef ref,
  Entry entry,
) async {
  final db = ref.read(databaseProvider);
  final party = entry.partyId == null
      ? null
      : await (db.select(
          db.parties,
        )..where((p) => p.id.equals(entry.partyId!))).getSingleOrNull();
  if (!context.mounted) return false;
  final guard = ref.read(sensitiveGuardProvider);
  final ok = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    builder: (context) =>
        _DeleteSheet(entry: entry, party: party, lockOn: guard.lockOn),
  );
  if (ok != true || !context.mounted) return false;
  if (!await guard.confirm(context)) return false;
  if (!context.mounted) return false;

  final l10n = context.l10n;
  final fmt = ref.read(moneyFormatProvider);
  final ledger = ref.read(ledgerRepositoryProvider);
  final messenger = ScaffoldMessenger.of(context);
  final ids = await ledger.deleteEntry(entry.id);
  final restoredText = l10n.entryRestored;
  final after = party == null
      ? null
      : party.balance - Effects.party(entry.kind, entry.amount);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        // Flutter keeps a snackbar with an action up until tapped unless
        // told otherwise; Undo here lasts only its window.
        persist: false,
        duration: const Duration(seconds: 5),
        content: Text(
          party == null
              ? l10n.entryDeleted
              : l10n.entryDeletedBalance(
                  party.name.split(RegExp(r'\s+')).first,
                  fmt.format(after!),
                ),
        ),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () async {
            await ledger.restoreEntries(ids);
            messenger.showSnackBar(SnackBar(content: Text(restoredText)));
          },
        ),
      ),
    );
  return true;
}

class _DeleteSheet extends ConsumerWidget {
  const _DeleteSheet({
    required this.entry,
    required this.party,
    required this.lockOn,
  });

  final Entry entry;
  final Party? party;
  final bool lockOn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final p = party;
    final summary = [
      '${kindVerb(l10n, entry.kind)} ${fmt.format(entry.amount)}',
      if (entry.note?.trim().isNotEmpty ?? false) entry.note!.trim(),
      monthDay(l10n, entry.date),
    ].join(' · ');
    Widget line(String label, int v, {bool strong = false}) {
      final parts = fmt.parts(v);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
            AmountText(
              sign: parts.sign,
              symbol: parts.symbol,
              number: parts.number,
              size: strong ? 17 : 15,
              symbolSize: strong ? 12 : 11,
            ),
          ],
        ),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.deleteEntryTitle,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(summary, style: const TextStyle(color: AppColors.muted)),
            if (p != null)
              Container(
                margin: const EdgeInsets.only(top: 14),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  children: [
                    line(
                      l10n.balanceNowOf(p.name.split(RegExp(r'\s+')).first),
                      p.balance,
                    ),
                    const Divider(height: 1, color: AppColors.separator),
                    line(
                      l10n.afterDelete,
                      p.balance - Effects.party(entry.kind, entry.amount),
                      strong: true,
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Text(
              l10n.goesToTrash,
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            if (lockOn) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 16,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.pinNeededToDelete,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: BigButton(
                    label: l10n.cancel,
                    color: Colors.white,
                    foreground: AppColors.ink,
                    border: const Color(0xFFDAD5CA),
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: BigButton(
                    key: const Key('confirmDeleteEntry'),
                    label: l10n.delete,
                    icon: Icons.delete_outline_rounded,
                    color: AppColors.red,
                    onPressed: () => Navigator.pop(context, true),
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
