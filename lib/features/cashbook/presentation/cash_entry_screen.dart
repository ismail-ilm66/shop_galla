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
import '../../expenses/application/expense_providers.dart';
import '../../expenses/presentation/expense_text.dart';
import '../application/cash_providers.dart';

/// Cash in / Cash out from the Cash book. Cash in can be a cash sale
/// (counts in sales and profit); cash out with a category is saved as a
/// shop expense, without one as plain cash out.
class CashEntryScreen extends ConsumerStatefulWidget {
  const CashEntryScreen({super.key, required this.kind});

  /// [EntryKind.cashIn] or [EntryKind.cashOut].
  final EntryKind kind;

  @override
  ConsumerState<CashEntryScreen> createState() => _CashEntryScreenState();
}

class _CashEntryScreenState extends ConsumerState<CashEntryScreen> {
  CalcBuffer _calc = const CalcBuffer();
  final _note = TextEditingController();
  final _noteFocus = FocusNode();
  DateTime _date = DateTime.now();
  bool _sale = true;
  int? _categoryId;
  bool _saving = false;

  bool get _in => widget.kind == EntryKind.cashIn;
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

  Future<void> _save(Account cash) async {
    if (_saving || _amount <= 0) return;
    setState(() => _saving = true);
    final note = _note.text.trim();
    final kind = _in
        ? EntryKind.cashIn
        : (_categoryId == null ? EntryKind.cashOut : EntryKind.expense);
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
            accountId: cash.id,
            categoryId: _in ? null : _categoryId,
            isSale: _in && _sale,
          ),
        );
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
    if (cash == null) return const Scaffold(body: SizedBox.shrink());
    final categories =
        ref.watch(expenseCategoriesProvider).value ?? const <ExpenseCategory>[];
    final amount = _amount;
    final after = cash.balance + (_in ? amount : -amount);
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
              Text(_in ? l10n.cashIn : l10n.cashOut),
              Text(
                cash.name,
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
                    footer: '${l10n.cashInHandNow}: ${fmt.format(after)}',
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
                        l10n.whatFor,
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
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: PillButton(
                        icon: Icons.calendar_today_outlined,
                        label: today
                            ? l10n.todayWithDate(monthDay(l10n, _date))
                            : shortDate(l10n, _date),
                        onPressed: _pickDate,
                      ),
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
                  onPressed: amount > 0 && !_saving ? () => _save(cash) : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
