import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/calculator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/entry_draft.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/calc_amount_card.dart';
import '../../../shared/widgets/calc_keypad.dart';
import '../../../shared/widgets/discard_guard.dart';
import '../../entries/application/saved_entry.dart';
import '../../accounts/application/accounts_providers.dart';
import '../../accounts/presentation/account_text.dart';
import '../../expenses/application/expense_providers.dart';
import '../../expenses/presentation/expense_text.dart';
import '../application/cash_providers.dart';

/// Cash in / Cash out from the Cash book, and Add expense. Cash in can be
/// a cash sale (counts in sales and profit); cash out with a category is
/// saved as a shop expense, without one as plain cash out. Add expense
/// may be paid from any account and can pay a bill ([billId]).
class CashEntryScreen extends ConsumerStatefulWidget {
  const CashEntryScreen({
    super.key,
    required this.kind,
    this.categoryId,
    this.amount,
    this.note,
    this.billId,
  });

  /// [EntryKind.cashIn], [EntryKind.cashOut] or [EntryKind.expense].
  final EntryKind kind;
  final int? categoryId;
  final int? amount;
  final String? note;

  /// The bill this expense pays: marked done (or moved on) after saving.
  final int? billId;

  @override
  ConsumerState<CashEntryScreen> createState() => _CashEntryScreenState();
}

class _CashEntryScreenState extends ConsumerState<CashEntryScreen> {
  late CalcBuffer _calc = widget.amount == null
      ? const CalcBuffer()
      : CalcBuffer.fromMinor(widget.amount!);
  late final _note = TextEditingController(text: widget.note);
  final _noteFocus = FocusNode();
  DateTime _date = DateTime.now();
  bool _sale = true;
  late int? _categoryId = widget.categoryId;
  int? _accountId;
  bool _saving = false;

  bool get _in => widget.kind == EntryKind.cashIn;
  bool get _expense => widget.kind == EntryKind.expense;
  Color get _color => _in ? AppColors.green : AppColors.red;
  int get _amount => _calc.evaluate() ?? 0;

  @override
  void initState() {
    super.initState();
    _note.addListener(() => setState(() {}));
    _noteFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _note.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  void _onKey(String k) {
    HapticFeedback.selectionClick();
    setState(() => _calc = _calc.press(k));
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked == null) return;
    final t = DateTime.now();
    setState(
      () => _date = DateTime(
        picked.year,
        picked.month,
        picked.day,
        t.hour,
        t.minute,
        t.second,
      ),
    );
  }

  Future<void> _pickAccount(List<Account> accounts) async {
    final l10n = context.l10n;
    final fmt = ref.read(moneyFormatProvider);
    final id = await showModalBottomSheet<int>(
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
            for (final a in accounts)
              ListTile(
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
    if (id != null) setState(() => _accountId = id);
  }

  Future<void> _save(Account account, List<ExpenseCategory> cats) async {
    if (_saving || _amount <= 0) return;
    setState(() => _saving = true);
    final note = _note.text.trim();
    // An expense always has a category: "Other" when none was picked.
    final category = _in
        ? null
        : (_categoryId ??
              (_expense
                  ? cats
                        .where((c) => c.name == 'Other' && c.systemKey == null)
                        .firstOrNull
                        ?.id
                  : null));
    final kind = _in
        ? EntryKind.cashIn
        : (_expense || category != null
              ? EntryKind.expense
              : EntryKind.cashOut);
    final db = ref.read(databaseProvider);
    final id = await ref
        .read(ledgerRepositoryProvider)
        .addEntry(
          EntryDraft(
            businessId: ref.read(businessIdProvider),
            kind: kind,
            amount: _amount,
            date: _date,
            note: note.isEmpty ? null : note,
            accountId: account.id,
            categoryId: category,
            isSale: _in && _sale,
          ),
        );
    final bill = widget.billId;
    if (bill != null) await ref.read(reminderRepositoryProvider).done(bill);
    final saved = await SavedEntry.load(
      db,
      id,
      againLocation: Routes.cashEntry(widget.kind),
    );
    if (!mounted) return;
    context.pushReplacement(Routes.saved, extra: saved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final cash = ref.watch(cashAccountProvider);
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    final account =
        accounts.where((a) => a.id == _accountId).firstOrNull ?? cash;
    if (account == null) return const Scaffold(body: SizedBox.shrink());
    final categories =
        ref.watch(expenseCategoriesProvider).value ?? const <ExpenseCategory>[];
    final amount = _amount;
    final after = account.balance + (_in ? amount : -amount);
    final today = dayOf(DateTime.now()) == dayOf(_date);
    final keypadVisible = !_noteFocus.hasFocus;

    return DiscardGuard(
      dirty: (amount > 0 || _note.text.trim().isNotEmpty) && !_saving,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: l10n.close,
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.maybePop(context),
          ),
          titleSpacing: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _expense ? l10n.addExpense : (_in ? l10n.cashIn : l10n.cashOut),
              ),
              Text(
                account.name,
                style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 12),
                children: [
                  CalcAmountCard(
                    calc: _calc,
                    color: _color,
                    fmt: fmt,
                    footer:
                        '${account.type == AccountType.cash ? l10n.cashInHandNow : account.name}: '
                        '${fmt.format(after)}',
                  ),
                  if (_in)
                    SwitchListTile(
                      key: const Key('cashSaleSwitch'),
                      contentPadding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                      value: _sale,
                      onChanged: (v) => setState(() => _sale = v),
                      title: Text(
                        l10n.cashSale,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(l10n.cashSaleSub),
                    )
                  else ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                      child: Text(
                        _expense ? l10n.category : l10n.whatFor,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          for (final c in categories)
                            if (c.systemKey != 'bank_charges')
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 8,
                                ),
                                child: ChoiceChip(
                                  key: ValueKey('cashCategory${c.id}'),
                                  avatar: Icon(
                                    expenseIcon(c.icon),
                                    size: 18,
                                    color: _categoryId == c.id
                                        ? Colors.white
                                        : AppColors.indigo,
                                  ),
                                  label: Text(categoryLabel(l10n, c)),
                                  selected: _categoryId == c.id,
                                  showCheckmark: false,
                                  selectedColor: AppColors.indigo,
                                  labelStyle: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: _categoryId == c.id
                                        ? Colors.white
                                        : AppColors.ink,
                                  ),
                                  onSelected: (on) => setState(
                                    () => _categoryId = on ? c.id : null,
                                  ),
                                ),
                              ),
                        ],
                      ),
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: TextField(
                      key: const Key('cashNote'),
                      controller: _note,
                      focusNode: _noteFocus,
                      maxLength: 200,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        counterText: '',
                        hintText:
                            '${l10n.note} · '
                            '${_in ? l10n.cashInHint : l10n.cashOutHint}',
                      ),
                      onSubmitted: (_) => _noteFocus.unfocus(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        PillButton(
                          icon: Icons.calendar_today_outlined,
                          label: today
                              ? l10n.todayWithDate(monthDay(l10n, _date))
                              : shortDate(l10n, _date),
                          onPressed: _pickDate,
                        ),
                        if (_expense)
                          PillButton(
                            key: const Key('expenseAccountPill'),
                            icon: accountIcon(account.type),
                            label: l10n.viaAccount(account.name),
                            onPressed: () => _pickAccount(accounts),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 150),
              child: keypadVisible
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                      child: CalcKeypad(calculator: true, onKey: _onKey),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: BigButton(
                  key: const Key('saveCashButton'),
                  label: l10n.saveEntry,
                  icon: Icons.check_rounded,
                  color: _color,
                  onPressed: amount > 0 && !_saving
                      ? () => _save(account, categories)
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
