import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/money_format.dart';
import '../../../data/db/app_database.dart';
import 'entry_text.dart';

/// "Amount changed": one logged change (Edit history and the statement
/// PDF's edit log).
String historyTitle(AppLocalizations l10n, String field) => switch (field) {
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

/// "Rs 1,000 → Rs 1,200", or null when there is nothing to show.
String? historyDetail(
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
