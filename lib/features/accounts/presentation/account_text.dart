import 'package:flutter/material.dart';

import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/money_format.dart';
import '../../../data/db/app_database.dart';
import '../../expenses/presentation/expense_text.dart';
import '../data/account_queries.dart';

IconData accountIcon(AccountType t) => switch (t) {
  AccountType.cash => Icons.payments_outlined,
  AccountType.bank => Icons.account_balance_outlined,
  AccountType.wallet => Icons.account_balance_wallet_outlined,
  AccountType.other => Icons.savings_outlined,
};

/// "Current account · ****4417", "Mobile wallet", "Cash in your galla".
String accountSubtitle(AppLocalizations l10n, Account a) {
  final kind = switch (a.type) {
    AccountType.cash => l10n.cashInGallaSub,
    AccountType.bank => l10n.currentAccount,
    AccountType.wallet => l10n.typeWallet,
    AccountType.other => l10n.typeOther,
  };
  return a.last4 == null ? kind : '$kind · ****${a.last4}';
}

/// Title and subtitle for a money move. [inStatement]: the account is
/// already known, so the subtitle tells the other side instead.
(String, String) accountLineText(
  AppLocalizations l10n,
  MoneyFormat fmt,
  AccountLine l, {
  bool inStatement = false,
}) {
  final e = l.entry;
  final note = e.note?.trim();
  final hasNote = note != null && note.isNotEmpty;
  final party = l.partyName ?? '';
  final title = switch (e.kind) {
    EntryKind.transferOut => l10n.movedToAccount(l.otherAccount ?? ''),
    EntryKind.transferIn => l10n.movedFromAccount(l.otherAccount ?? ''),
    EntryKind.got when l.partyName != null => l10n.partyPaid(party),
    EntryKind.paid when l.partyName != null => l10n.paidParty(party),
    EntryKind.cashIn ||
    EntryKind.got => e.isSale ? l10n.cashSale : (hasNote ? note : l10n.cashIn),
    EntryKind.cashOut || EntryKind.paid => hasNote ? note : l10n.cashOut,
    EntryKind.expense => switch (l.categoryName) {
      final c? => categoryName(l10n, c),
      null => hasNote ? note : l10n.expense,
    },
    EntryKind.opening => l10n.openingBalance,
    EntryKind.gave => l10n.youGave,
    EntryKind.bought => l10n.boughtMaal,
  };
  final time = timeOfDay(l10n, e.date);
  final parts = <String>[];
  switch (e.kind) {
    case EntryKind.transferOut:
      parts.add('${l.accountName} → ${l.otherAccount}');
    case EntryKind.transferIn:
      parts.add('${l.otherAccount} → ${l.accountName}');
    default:
      if (!inStatement && l.accountName != null) parts.add(l.accountName!);
      if (inStatement && l.partyKind != null) {
        parts.add(
          l.partyKind!.isCustomer
              ? l10n.customer.toLowerCase()
              : l10n.supplier.toLowerCase(),
        );
      }
      if (hasNote && (l.partyName != null || e.kind == EntryKind.expense)) {
        parts.add(note);
      }
  }
  final fee = l.fee;
  if (fee != null && fee > 0) parts.add(l10n.feeAmount(fmt.format(fee)));
  if (!inStatement) parts.add(time);
  return (title, parts.join(' · '));
}
