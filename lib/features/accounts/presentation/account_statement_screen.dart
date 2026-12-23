import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/router.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/action_tile.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../../entries/presentation/entry_details_sheet.dart';
import '../application/accounts_providers.dart';
import '../data/account_queries.dart';
import 'account_text.dart';
import 'accounts_screen.dart';

/// Bank account statement (brief §7.8 #32): balance, in / out this month,
/// Deposit / Withdraw / Transfer, entries with running balance.
class AccountStatementScreen extends ConsumerStatefulWidget {
  const AccountStatementScreen({super.key, required this.accountId});

  final int accountId;

  @override
  ConsumerState<AccountStatementScreen> createState() =>
      _AccountStatementScreenState();
}

class _AccountStatementScreenState
    extends ConsumerState<AccountStatementScreen> {
  static const _page = 50;
  int _limit = _page;

  bool _onScroll(ScrollNotification n) {
    final page = ref
        .read(
          accountStatementProvider((
            accountId: widget.accountId,
            limit: _limit,
          )),
        )
        .value;
    if (n.metrics.extentAfter < 600 && (page?.hasMore ?? false)) {
      setState(() => _limit += _page);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final account = ref.watch(accountProvider(widget.accountId)).value;
    if (account == null) return const Scaffold();
    final month =
        ref.watch(accountMonthProvider(widget.accountId)).value ??
        (moneyIn: 0, moneyOut: 0);
    final page = ref
        .watch(
          accountStatementProvider((
            accountId: widget.accountId,
            limit: _limit,
          )),
        )
        .value;
    final lines = page?.lines ?? const <AccountLine>[];
    final b = fmt.parts(account.balance);
    final isCash = account.type == AccountType.cash;

    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month);
    final firstEarlier = lines.indexWhere(
      (l) => l.entry.date.isBefore(monthStart),
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF0FA),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(accountIcon(account.type), color: AppColors.indigo),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    accountSubtitle(l10n, account),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: AppCard(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.balance,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                    AmountText(
                      key: const Key('accountBalance'),
                      sign: b.sign,
                      symbol: b.symbol,
                      number: b.number,
                      size: 30,
                      symbolSize: 16,
                      color: account.balance < 0
                          ? AppColors.red
                          : AppColors.ink,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _MonthFigure(
                            label: l10n.inThisMonth,
                            text: fmt.format(month.moneyIn),
                            color: AppColors.green,
                          ),
                        ),
                        Expanded(
                          child: _MonthFigure(
                            label: l10n.outThisMonth,
                            text: fmt.format(month.moneyOut),
                            color: AppColors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    if (!isCash) ...[
                      ActionTile(
                        key: const Key('accountDeposit'),
                        icon: Icons.south_rounded,
                        label: l10n.deposit,
                        onTap: () => context.push(
                          Routes.moveMoney(to: account.id, fromCash: true),
                        ),
                      ),
                      ActionTile(
                        key: const Key('accountWithdraw'),
                        icon: Icons.north_rounded,
                        label: l10n.withdraw,
                        onTap: () => context.push(
                          Routes.moveMoney(from: account.id, toCash: true),
                        ),
                      ),
                    ],
                    ActionTile(
                      key: const Key('accountTransfer'),
                      icon: Icons.swap_horiz_rounded,
                      label: l10n.transfer,
                      onTap: () =>
                          context.push(Routes.moveMoney(from: account.id)),
                    ),
                  ],
                ),
              ),
            ),
            if (lines.isEmpty && page != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.noAccountEntries,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ),
              ),
            SliverList.builder(
              itemCount: lines.length,
              itemBuilder: (context, i) {
                final l = lines[i];
                final header = i == 0
                    ? (firstEarlier == 0
                          ? l10n.earlierCaps
                          : l10n.thisMonthCaps)
                    : (i == firstEarlier ? l10n.earlierCaps : null);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (header != null)
                      SectionLabel(
                        header,
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                      ),
                    AppCard(
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      onTap: () => showEntryDetails(context, l.entry.id),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: 14,
                              top: 13,
                            ),
                            child: SizedBox(
                              width: 52,
                              child: Text(
                                monthDay(l10n, l.entry.date),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: MoveTile(
                              line: l,
                              fmt: fmt,
                              inStatement: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class _MonthFigure extends StatelessWidget {
  const _MonthFigure({
    required this.label,
    required this.text,
    required this.color,
  });

  final String label;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
