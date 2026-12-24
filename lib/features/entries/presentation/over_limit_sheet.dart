import 'package:drift/drift.dart' show Variable;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatters.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/money_format.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/buttons.dart';
import '../application/entry_rules.dart';

/// What the shopkeeper chose on the Over-limit warning (brief §7.8 #29).
sealed class OverLimitChoice {
  const OverLimitChoice();
}

class GiveAnyway extends OverLimitChoice {
  const GiveAnyway();
}

class AskToPayFirst extends OverLimitChoice {
  const AskToPayFirst();
}

class GiveUpToLimit extends OverLimitChoice {
  const GiveUpToLimit(this.amount);
  final int amount;
}

/// Shows the warning; null when dismissed.
Future<OverLimitChoice?> showOverLimitSheet(
  BuildContext context, {
  required Party party,
  required int amount,
  bool allowPartial = true,
}) => showModalBottomSheet<OverLimitChoice>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: AppColors.background,
  useRootNavigator: true,
  builder: (context) =>
      _OverLimitSheet(party: party, amount: amount, allowPartial: allowPartial),
);

final _lastPaymentProvider = FutureProvider.autoDispose.family<DateTime?, int>((
  ref,
  partyId,
) async {
  final db = ref.watch(databaseProvider);
  final row = await db
      .customSelect(
        'SELECT MAX(date) AS d FROM entries WHERE party_id = ? AND '
        "kind = 'got' AND deleted_at IS NULL",
        variables: [Variable.withInt(partyId)],
        readsFrom: {db.entries},
      )
      .getSingle();
  return row.readNullable<DateTime>('d');
});

class _OverLimitSheet extends ConsumerWidget {
  const _OverLimitSheet({
    required this.party,
    required this.amount,
    required this.allowPartial,
  });

  final Party party;
  final int amount;

  /// "Give only up to the limit" (not for a bill of fixed items).
  final bool allowPartial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final room = EntryRules.roomUnderLimit(party);
    final tag = switch (party.tag) {
      PartyTag.regular => l10n.tagRegular,
      PartyTag.goodPayer => l10n.tagGoodPayer,
      PartyTag.latePayer => l10n.tagLatePayer,
      PartyTag.none => null,
    };
    final last = ref.watch(_lastPaymentProvider(party.id));
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCEDEC),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.red,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.overCreditLimit,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        tag == null ? party.name : '${party.name} · $tag',
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            AppCard(
              margin: const EdgeInsets.only(top: 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: [
                  _line(fmt, l10n.alreadyDue, party.balance),
                  const Divider(height: 1, color: AppColors.separator),
                  _line(fmt, l10n.thisEntry, amount),
                  const Divider(height: 1, color: AppColors.separator),
                  _line(
                    fmt,
                    l10n.newBalance,
                    party.balance + amount,
                    strong: true,
                  ),
                  const Divider(height: 1, color: AppColors.separator),
                  _line(fmt, l10n.theirLimit, party.creditLimit ?? 0),
                ],
              ),
            ),
            if (last.hasValue)
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.saffronTint,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFF2D9A6)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: Color(0xFF7A4E00),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        last.value == null
                            ? l10n.noPaymentYet
                            : l10n.lastPaymentDaysAgo(
                                dayOf(
                                  DateTime.now(),
                                ).difference(dayOf(last.value!)).inDays,
                              ),
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF7A4E00),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: BigButton(
                    key: const Key('giveAnyway'),
                    label: l10n.giveAnyway,
                    color: Colors.white,
                    foreground: AppColors.ink,
                    border: const Color(0xFFDAD5CA),
                    onPressed: () => Navigator.pop(context, const GiveAnyway()),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: BigButton(
                    key: const Key('askToPayFirst'),
                    label: l10n.askToPayFirst,
                    color: const Color(0xFF25D366),
                    foreground: const Color(0xFF073B1E),
                    onPressed: () =>
                        Navigator.pop(context, const AskToPayFirst()),
                  ),
                ),
              ],
            ),
            if (allowPartial && room > 0 && room < amount)
              TextButton(
                key: const Key('giveUpToLimit'),
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  foregroundColor: AppColors.indigo,
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onPressed: () => Navigator.pop(context, GiveUpToLimit(room)),
                child: Text(l10n.giveOnlyUpTo(fmt.format(room))),
              ),
          ],
        ),
      ),
    );
  }

  Widget _line(MoneyFormat fmt, String label, int v, {bool strong = false}) {
    final p = fmt.parts(v);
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
            sign: p.sign,
            symbol: p.symbol,
            number: p.number,
            size: strong ? 18 : 15,
            symbolSize: strong ? 13 : 11,
            color: strong ? AppColors.red : AppColors.ink,
          ),
        ],
      ),
    );
  }
}
