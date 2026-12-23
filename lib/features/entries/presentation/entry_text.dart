import '../../../core/l10n/l10n.dart';
import '../../../data/db/app_database.dart';

/// "You gave", "You got", "Bought maal", "Paid"…
String kindVerb(AppLocalizations l10n, EntryKind k) => switch (k) {
  EntryKind.gave => l10n.youGave,
  EntryKind.got => l10n.youGot,
  EntryKind.bought => l10n.boughtMaal,
  EntryKind.paid => l10n.paid,
  EntryKind.opening => l10n.openingBalance,
  EntryKind.cashIn => l10n.youGot,
  EntryKind.cashOut => l10n.youGave,
  EntryKind.expense => l10n.paid,
  EntryKind.transferOut || EntryKind.transferIn => l10n.move,
};

/// "YOU GAVE · UDHAAR", "YOU GOT · PAYMENT", "BOUGHT", "PAID".
String kindHeadline(AppLocalizations l10n, EntryKind k) => switch (k) {
  EntryKind.gave => '${l10n.youGaveCol} · ${l10n.creditCaps}',
  EntryKind.got => '${l10n.youGotCol} · ${l10n.paymentCaps}',
  EntryKind.bought => '${l10n.boughtCol} · ${l10n.creditCaps}',
  EntryKind.paid => '${l10n.paidCol} · ${l10n.paymentCaps}',
  EntryKind.opening => l10n.openingCaps,
  _ => kindVerb(l10n, k).toUpperCase(),
};

/// The line shown for an entry in lists: note, items, or a default.
String entryTitle(
  AppLocalizations l10n,
  Entry e, {
  String? items,
  String? account,
}) {
  final note = e.note?.trim();
  if (note != null && note.isNotEmpty) return note;
  if (items != null && items.isNotEmpty) return items;
  return switch (e.kind) {
    EntryKind.got => account == null ? l10n.payment : l10n.paymentVia(account),
    EntryKind.paid => account == null ? l10n.paid : l10n.paidVia(account),
    _ => kindVerb(l10n, e.kind),
  };
}

String sourceLabel(AppLocalizations l10n, EntrySource s) => switch (s) {
  EntrySource.quick => l10n.sourceQuick,
  EntrySource.voice => l10n.sourceVoice,
  EntrySource.scan => l10n.sourceScan,
  EntrySource.manual => l10n.sourceManual,
  EntrySource.import => l10n.sourceImport,
  EntrySource.list => l10n.sourceList,
};
