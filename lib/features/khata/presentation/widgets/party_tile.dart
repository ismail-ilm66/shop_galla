import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/formatters.dart';
import '../../../../core/domain/party_kind.dart';
import '../../../../core/l10n/dates.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/db/app_database.dart';
import '../../../../shared/widgets/amount_text.dart';
import '../../../../shared/widgets/party_avatar.dart';
import '../../data/khata_queries.dart';

/// Balance words and colour for a party (brief §9: red = owed, green =
/// advance).
(String, Color) balanceLabel(AppLocalizations l10n, PartyKind kind, int b) {
  if (b > 0) return (kind.isCustomer ? l10n.due : l10n.toPay, AppColors.red);
  if (b < 0) return (l10n.advance, AppColors.green);
  return (l10n.settled, AppColors.muted);
}

class PartyTile extends ConsumerWidget {
  const PartyTile({super.key, required this.row, this.onTap});

  final PartyRow row;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final p = row.party;
    final (label, color) = balanceLabel(l10n, p.kind, p.balance);
    final amount = fmt.parts(p.balance.abs());
    final subtitle = _subtitle(l10n, fmt.format);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            PartyAvatar(name: p.name),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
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
                  symbol: amount.symbol,
                  number: amount.number,
                  color: color,
                  size: 16,
                  symbolSize: 12,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _subtitle(AppLocalizations l10n, String Function(int) money) {
    final kind = row.lastKind;
    final date = row.lastDate;
    if (kind == null || date == null) return l10n.noEntriesYet;
    final a = money(row.lastAmount ?? 0);
    final what = switch (kind) {
      EntryKind.gave => l10n.lastGave(a),
      EntryKind.got => l10n.lastGot(a),
      EntryKind.bought => l10n.lastBought(a),
      EntryKind.paid => l10n.lastPaid(a),
      _ => l10n.openingBalance,
    };
    return '$what · ${relativeDay(l10n, date)}';
  }
}
