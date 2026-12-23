import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/router.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/money_format.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/buttons.dart';
import '../application/accounts_providers.dart';
import '../data/account_queries.dart';
import 'account_text.dart';

/// Bank & wallets: total money, each account, today's moves.
class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    final moves = ref.watch(todaysMovesProvider).value ?? const [];
    final total = accounts.fold<int>(0, (s, a) => s + a.balance);
    final t = fmt.parts(total);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.bankAndWallets),
            Text(
              l10n.whereMoneyIs,
              style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.indigoLight, AppColors.indigoDark],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.totalMoney,
                  style: const TextStyle(color: Color(0xFFC3C9E6)),
                ),
                const SizedBox(height: 4),
                AmountText(
                  key: const Key('totalMoney'),
                  sign: t.sign,
                  symbol: t.symbol,
                  number: t.number,
                  size: 32,
                  symbolSize: 18,
                  color: Colors.white,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.cashBankWallets,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFFC3C9E6),
                  ),
                ),
              ],
            ),
          ),
          AppCard(
            margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < accounts.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      indent: 70,
                      color: AppColors.separator,
                    ),
                  _AccountTile(account: accounts[i], fmt: fmt),
                ],
              ],
            ),
          ),
          SectionLabel(
            l10n.todaysMoves,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          ),
          if (moves.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                l10n.noMovesToday,
                style: const TextStyle(color: AppColors.muted),
              ),
            )
          else
            AppCard(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < moves.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, color: AppColors.separator),
                    MoveTile(line: moves[i], fmt: fmt),
                  ],
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.cardBorder)),
        ),
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Row(
          children: [
            Expanded(
              child: BigButton(
                key: const Key('addAccountButton'),
                label: l10n.addAccount,
                icon: Icons.add_rounded,
                color: Colors.white,
                foreground: AppColors.ink,
                border: const Color(0xFFDAD5CA),
                onPressed: () => context.push(Routes.addAccount),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: BigButton(
                key: const Key('moveMoneyButton'),
                label: l10n.moveMoney,
                icon: Icons.swap_horiz_rounded,
                color: AppColors.indigo,
                onPressed: () => context.push(Routes.moveMoney()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({required this.account, required this.fmt});

  final Account account;
  final MoneyFormat fmt;

  @override
  Widget build(BuildContext context) {
    final p = fmt.parts(account.balance);
    return InkWell(
      onTap: () => context.push(Routes.account(account.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF0FA),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(accountIcon(account.type), color: AppColors.indigo),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (account.type != AccountType.cash)
                    Text(
                      accountSubtitle(context.l10n, account),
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
            AmountText(
              sign: p.sign,
              symbol: p.symbol,
              number: p.number,
              size: 16,
              symbolSize: 11,
              color: account.balance < 0 ? AppColors.red : AppColors.ink,
            ),
          ],
        ),
      ),
    );
  }
}

/// One money move: title, account · time, signed amount.
class MoveTile extends StatelessWidget {
  const MoveTile({
    super.key,
    required this.line,
    required this.fmt,
    this.inStatement = false,
  });

  final AccountLine line;
  final MoneyFormat fmt;
  final bool inStatement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (title, subtitle) = accountLineText(
      l10n,
      fmt,
      line,
      inStatement: inStatement,
    );
    final transfer =
        line.entry.kind == EntryKind.transferOut ||
        line.entry.kind == EntryKind.transferIn;
    // Outside a statement a transfer is neither in nor out: no sign.
    final signed = inStatement || !transfer;
    final p = fmt.parts(signed ? line.delta : line.delta.abs(), signed: signed);
    final color = !signed
        ? AppColors.ink
        : (line.delta >= 0 ? AppColors.green : AppColors.red);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
                sign: p.sign,
                symbol: p.symbol,
                number: p.number,
                size: 15,
                symbolSize: 11,
                color: color,
              ),
              if (line.running != null)
                Text(
                  l10n.balanceShort(fmt.format(line.running!)),
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.muted,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
