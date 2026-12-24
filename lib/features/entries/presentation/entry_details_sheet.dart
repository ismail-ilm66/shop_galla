import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../core/domain/party_kind.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/entry_draft.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/bill_photo.dart';
import '../../../shared/widgets/toast.dart';
import '../../parties/application/party_providers.dart';
import '../../parties/presentation/party_picker_sheet.dart';
import '../application/entry_providers.dart';
import '../application/entry_rules.dart';
import 'delete_entry.dart';
import 'entry_text.dart';

/// Entry details (brief §7.8 #34): tap any entry to see it, with Edit /
/// Share slip / Move / Delete. Entries in Trash offer Restore.
Future<void> showEntryDetails(BuildContext context, int entryId) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.background,
      builder: (context) => EntryDetailsSheet(entryId: entryId),
    );

class EntryDetailsSheet extends ConsumerWidget {
  const EntryDetailsSheet({super.key, required this.entryId});

  final int entryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final e = ref.watch(entryProvider(entryId)).value;
    if (e == null) return const SizedBox(height: 120);
    final party = e.partyId == null
        ? null
        : ref.watch(partyProvider(e.partyId!)).value;
    final account = e.accountId == null
        ? null
        : ref.watch(accountByIdProvider(e.accountId!)).value;
    final history =
        ref.watch(entryHistoryProvider(entryId)).value ?? const <EntryChange>[];
    final edits = _editCount(history);
    final firstAmount = history
        .where((h) => h.field == 'amount')
        .lastOrNull
        ?.oldValue;
    final raises = EntryRules.raisesBalance(e.kind);
    final color = e.kind == EntryKind.opening
        ? AppColors.ink
        : (raises ? AppColors.red : AppColors.green);
    final amount = fmt.parts(e.amount);
    final deleted = e.deletedAt != null;

    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 104,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13.5, color: AppColors.muted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    final rows = <Widget>[
      if (party != null)
        row(party.kind.isCustomer ? l10n.customer : l10n.supplier, party.name),
      if (e.note?.trim().isNotEmpty ?? false) row(l10n.items, e.note!.trim()),
      row(l10n.date, '${shortDate(l10n, e.date)} · ${timeOfDay(l10n, e.date)}'),
      if (e.dueDate != null) row(l10n.dueBy, shortDate(l10n, e.dueDate!)),
      if (account != null) row(l10n.account, account.name),
      if (e.photoPath != null)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            children: [
              SizedBox(
                width: 104,
                child: Text(
                  l10n.billPhoto,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.muted,
                  ),
                ),
              ),
              BillThumb(
                key: const Key('entryPhoto'),
                path: e.thumbPath ?? e.photoPath!,
                size: 64,
                onTap: () => showBillPhoto(context, e.photoPath!),
              ),
              const SizedBox(width: 10),
              Text(
                l10n.zoom,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.indigo,
                ),
              ),
            ],
          ),
        ),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              kindHeadline(l10n, e.kind),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            AmountText(
              symbol: amount.symbol,
              number: amount.number,
              size: 34,
              symbolSize: 20,
              color: color,
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.separator),
              rows[i],
            ],
            const SizedBox(height: 6),
            Material(
              color: AppColors.saffronTint,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                key: const Key('entryHistoryLink'),
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  Navigator.pop(context);
                  context.push(Routes.entryHistory(entryId));
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.history_rounded,
                        size: 18,
                        color: Color(0xFF7A4E00),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          edits == 0
                              ? l10n.changedTimes(0)
                              : [
                                  l10n.editedTimes(edits),
                                  if (firstAmount != null)
                                    l10n.amountWas(
                                      fmt.format(int.parse(firstAmount)),
                                    ),
                                ].join(' · '),
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF7A4E00),
                          ),
                        ),
                      ),
                      Text(
                        l10n.history,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.indigo,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (deleted)
              FilledButton.icon(
                key: const Key('restoreEntry'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: AppColors.indigo,
                ),
                onPressed: () async {
                  await ref.read(ledgerRepositoryProvider).restoreEntries([
                    e.id,
                  ]);
                  if (context.mounted) {
                    Navigator.pop(context);
                    showToast(context, l10n.entryRestored);
                  }
                },
                icon: const Icon(Icons.restore_rounded),
                label: Text(l10n.restore),
              )
            else
              Row(
                mainAxisAlignment: party == null
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.spaceBetween,
                children: [
                  // Transfers and account openings have no party: delete only
                  // (a transfer goes with all its sides).
                  if (party != null)
                    _Action(
                      key: const Key('editEntryAction'),
                      icon: Icons.edit_outlined,
                      label: l10n.edit,
                      onTap: () {
                        Navigator.pop(context);
                        context.push(Routes.editEntry(e.id));
                      },
                    ),
                  if (party != null)
                    _Action(
                      icon: Icons.ios_share_rounded,
                      label: l10n.shareSlip,
                      onTap: () {
                        Navigator.pop(context);
                        context.push(Routes.shareEntry(e.id));
                      },
                    ),
                  if (party != null && e.kind != EntryKind.opening)
                    _Action(
                      key: const Key('moveEntryAction'),
                      icon: Icons.swap_horiz_rounded,
                      label: l10n.move,
                      onTap: () => _move(context, ref, e, party.kind),
                    ),
                  _Action(
                    key: const Key('deleteEntryAction'),
                    icon: Icons.delete_outline_rounded,
                    label: l10n.delete,
                    color: AppColors.red,
                    onTap: () async {
                      final nav = Navigator.of(context);
                      final deleted = await deleteEntryFlow(context, ref, e);
                      if (deleted && nav.mounted) nav.pop();
                    },
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// Saves count as edits, not field rows: one save can change several
  /// fields at the same moment.
  static int _editCount(List<EntryChange> h) => h
      .where((c) => c.field != 'deleted' && c.field != 'restored')
      .map((c) => c.changedAt)
      .toSet()
      .length;

  Future<void> _move(
    BuildContext context,
    WidgetRef ref,
    Entry e,
    PartyKind kind,
  ) async {
    final l10n = context.l10n;
    final to = await showPartyPicker(context, kind);
    if (to == null || to.id == e.partyId || !context.mounted) return;
    await ref
        .read(ledgerRepositoryProvider)
        .updateEntry(e.id, EntryDraft.fromEntry(e).copyWith(partyId: to.id));
    if (!context.mounted) return;
    Navigator.pop(context);
    showToast(context, l10n.movedTo(to.name));
  }
}

class _Action extends StatelessWidget {
  const _Action({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.indigo,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.fieldBorder),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color == AppColors.red ? AppColors.red : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
