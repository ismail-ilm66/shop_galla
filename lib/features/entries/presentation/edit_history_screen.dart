import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatters.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/money_format.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/entry_draft.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/kind_widgets.dart';
import '../../../shared/widgets/toast.dart';
import '../application/entry_providers.dart';
import 'entry_text.dart';

/// Edit history log (brief §7.8 #38): every change, cannot be erased,
/// "Restore old amount" (the restore itself is logged too).
class EditHistoryScreen extends ConsumerWidget {
  const EditHistoryScreen({super.key, required this.entryId});

  final int entryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final e = ref.watch(entryProvider(entryId)).value;
    final history =
        ref.watch(entryHistoryProvider(entryId)).value ?? const <EntryChange>[];
    final names = ref.watch(partyNamesProvider).value ?? const {};
    if (e == null) return const Scaffold(body: SizedBox.shrink());
    final partyName = e.partyId == null ? null : names[e.partyId];
    final party = e.partyId == null
        ? null
        : ref.watch(_partyAnyProvider(e.partyId!)).value;
    final edits = history
        .where((c) => c.field != 'deleted' && c.field != 'restored')
        .map((c) => c.changedAt)
        .toSet()
        .length;
    final amountChanges = history.where((h) => h.field == 'amount').toList();
    // Newest change first: its old value is the amount to go back to.
    final restoreTo = amountChanges.isEmpty
        ? null
        : int.tryParse(amountChanges.first.oldValue ?? '');
    final created = _created(l10n, fmt, history, e);
    final amount = fmt.parts(e.amount);

    return Scaffold(
      body: Column(
        children: [
          if (party != null)
            PartyBand(
              kind: party.kind,
              child: Row(
                children: [
                  const BackButton(),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.editHistory,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            KindChip(
                              kind: party.kind,
                              label: party.kind.isCustomer
                                  ? l10n.customerLabel
                                  : l10n.supplierLabel,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                '${party.name} · ${monthDay(l10n, e.date)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            AppBar(title: Text(l10n.editHistory)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                AppCard(
                  margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.currentAmount,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.muted,
                        ),
                      ),
                      AmountText(
                        symbol: amount.symbol,
                        number: amount.number,
                        size: 30,
                        symbolSize: 18,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.changedTimes(edits),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                SectionLabel(
                  l10n.logCaps,
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                ),
                AppCard(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      for (final h in history) ...[
                        _LogTile(
                          title: _title(l10n, h.field),
                          detail: _detail(l10n, fmt, h, names),
                          when:
                              '${monthDay(l10n, h.changedAt)}, '
                              '${timeOfDay(l10n, h.changedAt)}'
                              '${h.device == 'phone' ? ' · ${l10n.onThisPhone}' : ''}',
                        ),
                        const Divider(height: 1, color: AppColors.separator),
                      ],
                      _LogTile(
                        title: l10n.entryCreated,
                        detail: created,
                        when:
                            '${monthDay(l10n, e.createdAt)}, '
                            '${timeOfDay(l10n, e.createdAt)} · '
                            '${sourceLabel(l10n, e.source)}',
                        first: true,
                      ),
                    ],
                  ),
                ),
                if (partyName != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Text(
                      l10n.editLogInStatement(
                        partyName.split(RegExp(r'\s+')).first,
                      ),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (restoreTo != null && restoreTo != e.amount && e.deletedAt == null)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: BigButton(
                  key: const Key('restoreOldAmount'),
                  label: l10n.restoreAmount(fmt.format(restoreTo)),
                  icon: Icons.restore_rounded,
                  color: AppColors.indigo,
                  onPressed: () async {
                    await ref
                        .read(ledgerRepositoryProvider)
                        .updateEntry(
                          e.id,
                          EntryDraft.fromEntry(e).copyWith(amount: restoreTo),
                        );
                    if (context.mounted) {
                      showToast(context, l10n.changesSaved);
                    }
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// "You gave Rs 1,000 · Atta 10kg": the entry as first saved, rebuilt
  /// from the oldest value of each logged field.
  static String _created(
    AppLocalizations l10n,
    MoneyFormat fmt,
    List<EntryChange> history,
    Entry e,
  ) {
    // History is newest first, so the last change of a field holds the
    // value it had when the entry was created.
    String? orig(String field, String? current) {
      final c = history.where((h) => h.field == field).lastOrNull;
      return c == null ? current : c.oldValue;
    }

    final kind = EntryKind.values.byName(orig('kind', e.kind.name)!);
    final amount =
        int.tryParse(orig('amount', '${e.amount}') ?? '') ?? e.amount;
    final note = orig('note', e.note)?.trim();
    return [
      '${kindVerb(l10n, kind)} ${fmt.format(amount)}',
      if (note != null && note.isNotEmpty) note,
    ].join(' · ');
  }

  String _title(AppLocalizations l10n, String field) => switch (field) {
    'amount' => l10n.amountChanged,
    'note' => l10n.noteChanged,
    'date' => l10n.dateChanged,
    'kind' => l10n.typeChanged,
    'dueDate' => l10n.dueChanged,
    'partyId' => l10n.partyChanged,
    'accountId' => l10n.accountChanged,
    'photoPath' => l10n.photoAdded,
    'deleted' => l10n.movedToTrashLog,
    'restored' => l10n.restoredLog,
    _ => l10n.detailsChanged,
  };

  String? _detail(
    AppLocalizations l10n,
    MoneyFormat fmt,
    EntryChange h,
    Map<int, String> names,
  ) {
    String? show(String? v) {
      if (v == null || v.isEmpty) return null;
      return switch (h.field) {
        'amount' => fmt.format(int.tryParse(v) ?? 0),
        'kind' => kindVerb(l10n, EntryKind.values.byName(v)),
        'date' || 'dueDate' => shortDate(l10n, DateTime.parse(v)),
        'partyId' => names[int.tryParse(v)] ?? v,
        'note' => '“$v”',
        'photoPath' => l10n.photoAttached,
        _ => null,
      };
    }

    if (h.field == 'deleted' || h.field == 'restored') return null;
    if (h.field == 'photoPath') return show(h.newValue);
    final a = show(h.oldValue) ?? '—';
    final b = show(h.newValue) ?? '—';
    return '$a → $b';
  }
}

/// A party even after it was deleted (history must still show it).
final _partyAnyProvider = StreamProvider.autoDispose.family<Party?, int>((
  ref,
  id,
) {
  final db = ref.watch(databaseProvider);
  return (db.select(
    db.parties,
  )..where((p) => p.id.equals(id))).watchSingleOrNull();
});

class _LogTile extends StatelessWidget {
  const _LogTile({
    required this.title,
    required this.when,
    this.detail,
    this.first = false,
  });

  final String title;
  final String? detail;
  final String when;
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 5),
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: first ? AppColors.muted : AppColors.saffron,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (detail != null && detail!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(detail!, style: const TextStyle(fontSize: 14)),
                ],
                const SizedBox(height: 2),
                Text(
                  when,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
