import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/money_format.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/amount_field.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/discard_guard.dart';
import '../../../shared/widgets/segmented_tabs.dart';
import '../../../shared/widgets/toast.dart';
import '../application/accounts_providers.dart';
import 'account_text.dart';

enum _Mode { cashToBank, bankToCash, bankToBank }

/// Move money (brief §7.8 #31): Cash → Bank, Bank → Cash, Bank → Bank /
/// Wallet, with before → after on both sides, amount, bank fee, date.
/// Saved as one transfer pair; a fee becomes a "Bank charges" expense.
class MoveMoneyScreen extends ConsumerStatefulWidget {
  const MoveMoneyScreen({
    super.key,
    this.fromId,
    this.toId,
    this.fromCash = false,
    this.toCash = false,
  });

  final int? fromId;
  final int? toId;
  final bool fromCash;
  final bool toCash;

  @override
  ConsumerState<MoveMoneyScreen> createState() => _MoveMoneyScreenState();
}

class _MoveMoneyScreenState extends ConsumerState<MoveMoneyScreen> {
  _Mode _mode = _Mode.cashToBank;
  int? _from;
  int? _to;
  int? _amount;
  int? _fee;
  DateTime _date = DateTime.now();
  bool _saving = false;
  bool _seeded = false;

  static bool _isCash(Account a) => a.type == AccountType.cash;

  /// Sets the mode and both sides from the route's presets, once the
  /// accounts are known.
  void _seed(List<Account> accounts) {
    if (_seeded || accounts.isEmpty) return;
    _seeded = true;
    Account? byId(int? id) =>
        id == null ? null : accounts.where((a) => a.id == id).firstOrNull;
    final from = byId(widget.fromId);
    final to = byId(widget.toId);
    if (widget.fromCash || (to != null && from == null && !_isCash(to))) {
      _mode = _Mode.cashToBank;
    } else if (widget.toCash || (from != null && _isCash(from))) {
      _mode = from != null && _isCash(from)
          ? _Mode.cashToBank
          : _Mode.bankToCash;
    } else if (from != null) {
      _mode = _Mode.bankToBank;
    }
    _from = from?.id;
    _to = to?.id;
    _fillSides(accounts);
  }

  /// Keeps both sides valid for the mode, picking sensible defaults.
  void _fillSides(List<Account> accounts) {
    final cash = accounts.where(_isCash).toList();
    final other = accounts.where((a) => !_isCash(a)).toList();
    bool ok(int? id, List<Account> from) =>
        id != null && from.any((a) => a.id == id);
    final (fromList, toList) = _lists(accounts);
    if (!ok(_from, fromList)) {
      _from = switch (_mode) {
        _Mode.cashToBank => cash.firstOrNull?.id,
        _ => other.firstOrNull?.id,
      };
    }
    if (!ok(_to, toList) || _to == _from) {
      _to = toList.where((a) => a.id != _from).firstOrNull?.id;
    }
  }

  (List<Account>, List<Account>) _lists(List<Account> accounts) {
    final cash = accounts.where(_isCash).toList();
    final other = accounts.where((a) => !_isCash(a)).toList();
    return switch (_mode) {
      _Mode.cashToBank => (cash, other),
      _Mode.bankToCash => (other, cash),
      _Mode.bankToBank => (other, other),
    };
  }

  Future<void> _pick(List<Account> options, {required bool from}) async {
    final l10n = context.l10n;
    final fmt = ref.read(moneyFormatProvider);
    final picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l10n.chooseAccount,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            for (final a in options)
              ListTile(
                key: ValueKey('pickAccount${a.id}'),
                leading: Icon(accountIcon(a.type), color: AppColors.indigo),
                title: Text(a.name),
                trailing: Text(fmt.format(a.balance)),
                onTap: () => Navigator.pop(context, a.id),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (picked == null) return;
    setState(() {
      if (from) {
        _from = picked;
        if (_to == picked) _to = null;
      } else {
        _to = picked;
        if (_from == picked) _from = null;
      }
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (d == null) return;
    setState(() {
      _date = dayOf(d) == dayOf(now)
          ? now
          : DateTime(d.year, d.month, d.day, 12);
    });
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final amount = _amount ?? 0;
    if (amount <= 0) {
      showToast(context, l10n.enterAmount);
      return;
    }
    final from = _from;
    final to = _to;
    if (from == null || to == null || from == to) {
      showToast(context, l10n.pickTwoAccounts);
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);
    final businessId = ref.read(businessIdProvider);
    final fee = _fee ?? 0;
    final shop = ref.read(shopRepositoryProvider);
    final category = fee > 0
        ? await shop.systemCategory(businessId, 'bank_charges')
        : null;
    await ref
        .read(ledgerRepositoryProvider)
        .addTransfer(
          businessId: businessId,
          fromAccountId: from,
          toAccountId: to,
          amount: amount,
          fee: fee,
          feeCategoryId: category?.id,
          date: _date,
        );
    if (!mounted) return;
    showToast(context, l10n.moneyMoved);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    _seed(accounts);
    final (fromList, toList) = _lists(accounts);
    Account? byId(int? id) =>
        id == null ? null : accounts.where((a) => a.id == id).firstOrNull;
    final from = byId(_from);
    final to = byId(_to);
    final amount = _amount ?? 0;
    final fee = _fee ?? 0;
    final total = accounts.fold<int>(0, (s, a) => s + a.balance);
    final noBank = accounts.every(_isCash);

    return DiscardGuard(
      entry: false,
      dirty: amount > 0 && !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.moveMoney),
              Text(
                l10n.moveMoneySub,
                style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
        body: noBank && accounts.isNotEmpty
            ? _NoBank(onAdd: () => context.pushReplacement(Routes.addAccount))
            : ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: SegmentedTabs(
                      labels: [
                        l10n.cashToBank,
                        l10n.bankToCash,
                        l10n.bankToBank,
                      ],
                      selected: _mode.index,
                      onChanged: (i) => setState(() {
                        _mode = _Mode.values[i];
                        _fillSides(accounts);
                      }),
                    ),
                  ),
                  _Side(
                    key: const Key('moveFrom'),
                    label: l10n.fromCaps,
                    account: from,
                    after: from == null ? null : from.balance - amount - fee,
                    fmt: fmt,
                    onTap: () => _pick(fromList, from: true),
                  ),
                  const Center(
                    child: Icon(
                      Icons.south_rounded,
                      color: AppColors.muted,
                      size: 22,
                    ),
                  ),
                  _Side(
                    key: const Key('moveTo'),
                    label: l10n.toCaps,
                    account: to,
                    after: to == null ? null : to.balance + amount,
                    fmt: fmt,
                    onTap: () => _pick(
                      toList.where((a) => a.id != _from).toList(),
                      from: false,
                    ),
                  ),
                  if (from != null && amount + fee > from.balance)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                      child: Text(
                        l10n.onlyHas(from.name, fmt.format(from.balance)),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.amber,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  _label(l10n.amount),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AmountField(
                      key: const Key('moveAmount'),
                      symbol: fmt.currency.symbol,
                      autofocus: true,
                      onChanged: (v) => setState(() => _amount = v),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: _label(
                            l10n.bankFeeOptional,
                            padding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _label(l10n.date, padding: EdgeInsets.zero),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: AmountField(
                            key: const Key('moveFee'),
                            symbol: fmt.currency.symbol,
                            onChanged: (v) => setState(() => _fee = v),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PillButton(
                            icon: Icons.calendar_today_outlined,
                            label: relativeDay(l10n, _date),
                            onPressed: _pickDate,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF0FA),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: AppColors.indigo,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            fee > 0
                                ? l10n.feeIsExpense(fmt.format(fee))
                                : l10n.totalStays(fmt.format(total)),
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.indigo,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
        bottomNavigationBar: noBank
            ? null
            : Container(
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
                child: BigButton(
                  key: const Key('moveMoneySave'),
                  label: amount > 0
                      ? l10n.moveAmount(fmt.format(amount))
                      : l10n.moveMoney,
                  icon: Icons.swap_horiz_rounded,
                  color: AppColors.indigo,
                  onPressed: _saving ? null : _save,
                ),
              ),
      ),
    );
  }

  Widget _label(String text, {EdgeInsetsGeometry? padding}) => Padding(
    padding: padding ?? const EdgeInsets.fromLTRB(16, 16, 16, 6),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: AppColors.muted,
      ),
    ),
  );
}

/// FROM / TO card: account, balance before → after.
class _Side extends StatelessWidget {
  const _Side({
    super.key,
    required this.label,
    required this.account,
    required this.after,
    required this.fmt,
    required this.onTap,
  });

  final String label;
  final Account? account;
  final int? after;
  final MoneyFormat fmt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = account;
    return AppCard(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFEEF0FA),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              a == null ? Icons.add_rounded : accountIcon(a.type),
              color: AppColors.indigo,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: AppColors.muted,
                  ),
                ),
                Text(
                  a?.name ?? context.l10n.chooseAccount,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (a != null)
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '${fmt.format(a.balance)} → '),
                        TextSpan(
                          text: fmt.format(after ?? a.balance),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: (after ?? 0) < 0
                                ? AppColors.red
                                : AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                    key: ValueKey('beforeAfter$label'),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
              ],
            ),
          ),
          const Icon(Icons.expand_more_rounded, color: AppColors.muted),
        ],
      ),
    );
  }
}

class _NoBank extends StatelessWidget {
  const _NoBank({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.account_balance_outlined,
              size: 48,
              color: AppColors.muted,
            ),
            const SizedBox(height: 12),
            Text(l10n.addBankFirst, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            BigButton(
              key: const Key('moveAddAccount'),
              label: l10n.addAccount,
              icon: Icons.add_rounded,
              color: AppColors.indigo,
              onPressed: onAdd,
            ),
          ],
        ),
      ),
    );
  }
}
