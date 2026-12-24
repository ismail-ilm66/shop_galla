import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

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
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/text_prompt.dart';
import '../../../shared/widgets/toast.dart';
import '../../entries/presentation/entry_details_sheet.dart';
import '../../reminders/application/alert_sync.dart';
import '../application/expense_providers.dart';
import 'expense_text.dart';

/// "December" (this year) or "December 2025".
String monthLabel(AppLocalizations l10n, DateTime month) {
  final now = DateTime.now();
  return month.year == now.year
      ? DateFormat.MMMM(l10n.localeName).format(month)
      : DateFormat.yMMMM(l10n.localeName).format(month);
}

/// Shop expenses (brief §7.1 #19): the month's total vs last month,
/// categories, bills coming up with "Paid", Add expense.
class ShopExpensesView extends ConsumerWidget {
  const ShopExpensesView({super.key, required this.month});

  /// First day of the month shown.
  final DateTime month;

  static const _palette = [
    AppColors.indigo,
    Color(0xFF5B6BC0),
    AppColors.saffron,
    Color(0xFFE07A3C),
    Color(0xFF9AA3C9),
    Color(0xFFC9CEE3),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final now = DateTime.now();
    final isThisMonth = month.year == now.year && month.month == now.month;
    final data = ref.watch(expenseMonthProvider(month)).value;
    final prevMonth = DateTime(month.year, month.month - 1);
    final prev = ref.watch(expenseMonthProvider(prevMonth)).value;
    final categories =
        ref.watch(expenseCategoriesProvider).value ?? const <ExpenseCategory>[];
    final bills = ref.watch(billsProvider).value ?? const <Reminder>[];
    final by = data?.byCategory ?? const <int?, int>{};
    final sorted = [...categories]
      ..sort((a, b) {
        final d = (by[b.id] ?? 0).compareTo(by[a.id] ?? 0);
        return d != 0 ? d : a.id.compareTo(b.id);
      });
    // Hide Bank charges until a fee lands in it.
    final shown = [
      for (final c in sorted)
        if (c.systemKey != 'bank_charges' || (by[c.id] ?? 0) > 0) c,
    ];
    final total = data?.total ?? 0;
    final t = fmt.parts(total);
    final spent = [
      for (final c in sorted)
        if ((by[c.id] ?? 0) > 0) by[c.id]!,
      if ((by[null] ?? 0) > 0) by[null]!,
    ];

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            AppCard(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isThisMonth
                              ? l10n.spentThisMonth
                              : l10n.spentIn(monthLabel(l10n, month)),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                      Text(
                        l10n.monthAmount(
                          DateFormat.MMM(l10n.localeName).format(prevMonth),
                          fmt.format(prev?.total ?? 0),
                        ),
                        key: const Key('lastMonthSpent'),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                  AmountText(
                    key: const Key('monthSpent'),
                    symbol: t.symbol,
                    number: t.number,
                    size: 26,
                    symbolSize: 19,
                    color: AppColors.ink,
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: SizedBox(
                      height: 8,
                      child: total == 0
                          ? const ColoredBox(
                              color: AppColors.segmentTrack,
                              child: SizedBox.expand(),
                            )
                          : Row(
                              children: [
                                for (var i = 0; i < spent.length; i++) ...[
                                  if (i > 0) const SizedBox(width: 2),
                                  Expanded(
                                    flex: (spent[i] * 1000 ~/ total).clamp(
                                      1,
                                      1000,
                                    ),
                                    child: ColoredBox(
                                      color:
                                          _palette[i < _palette.length
                                              ? i
                                              : _palette.length - 1],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: GridView(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  // Fits icon + name + amount, also at 1.3× text.
                  mainAxisExtent: 84,
                ),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final c in shown)
                    _CategoryTile(
                      key: ValueKey('expenseCategory${c.id}'),
                      icon: expenseIcon(c.icon),
                      name: categoryLabel(l10n, c),
                      amount: fmt.format(by[c.id] ?? 0),
                      onTap: () => _showCategory(context, ref, c),
                    ),
                  _CategoryTile(
                    key: const Key('addCategoryTile'),
                    icon: Icons.add_rounded,
                    name: l10n.add,
                    amount: l10n.category,
                    dashed: true,
                    onTap: () => _addCategory(context, ref),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.billsComingUp,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    key: const Key('addBillButton'),
                    onPressed: () => showAddBill(context, ref),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(
                      l10n.addBill,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (bills.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  l10n.noBills,
                  style: const TextStyle(color: AppColors.muted),
                ),
              )
            else
              AppCard(
                child: Column(
                  children: [
                    for (var i = 0; i < bills.length; i++) ...[
                      if (i > 0)
                        const Divider(
                          height: 1,
                          indent: 62,
                          color: AppColors.separator,
                        ),
                      _BillRow(
                        bill: bills[i],
                        fmt: fmt,
                        onPaid: () => payBill(context, bills[i], categories),
                        onRemove: () => ref
                            .read(reminderRepositoryProvider)
                            .remove(bills[i].id),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
        PositionedDirectional(
          end: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            key: const Key('addExpenseButton'),
            heroTag: null,
            backgroundColor: AppColors.saffron,
            foregroundColor: AppColors.onSaffron,
            onPressed: () => context.push(Routes.cashEntry(EntryKind.expense)),
            icon: const Icon(Icons.add_rounded),
            label: Text(
              l10n.addExpense,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  /// Paying a bill: the expense form, filled in from the bill; the
  /// category is guessed from the bill's name ("Electricity bill").
  Future<void> _addCategory(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final name = await showTextPrompt(
      context,
      title: l10n.newCategory,
      hint: l10n.categoryNameHint,
      maxLength: 30,
      fieldKey: const Key('newCategoryName'),
      saveKey: const Key('saveCategory'),
    );
    if (name == null) return;
    await ref
        .read(shopRepositoryProvider)
        .addCategory(businessId: ref.read(businessIdProvider), name: name);
  }

  void _showCategory(BuildContext context, WidgetRef ref, ExpenseCategory c) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _CategorySheet(category: c, month: month),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    super.key,
    required this.icon,
    required this.name,
    required this.amount,
    required this.onTap,
    this.dashed = false,
  });

  final IconData icon;
  final String name;
  final String amount;
  final VoidCallback onTap;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: dashed ? Colors.transparent : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: dashed ? AppColors.dashed : AppColors.cardBorder,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: AppColors.indigo),
              const SizedBox(height: 3),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  amount,
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({
    required this.bill,
    required this.fmt,
    required this.onPaid,
    required this.onRemove,
  });

  final Reminder bill;
  final MoneyFormat fmt;
  final VoidCallback onPaid;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = dayOf(DateTime.now());
    final overdue = dayOf(bill.dueAt).isBefore(today);
    final due = shortDate(l10n, bill.dueAt);
    final amount = bill.amount;
    return InkWell(
      onLongPress: () async {
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.removeBill),
            content: Text(bill.title ?? ''),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.delete),
              ),
            ],
          ),
        );
        if (ok ?? false) onRemove();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1D6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 20,
                color: AppColors.amber,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bill.title ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    overdue ? l10n.billOverdue(due) : l10n.dueOn(due),
                    style: TextStyle(
                      fontSize: 12,
                      color: overdue ? AppColors.red : AppColors.muted,
                      fontWeight: overdue ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            if (amount != null) ...[
              Text(
                fmt.format(amount),
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.red,
                ),
              ),
              const SizedBox(width: 10),
            ],
            FilledButton.tonal(
              key: ValueKey('billPaid${bill.id}'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFEEF0FA),
                foregroundColor: AppColors.indigo,
                minimumSize: const Size(0, 34),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: onPaid,
              child: Text(
                l10n.paid,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategorySheet extends ConsumerWidget {
  const _CategorySheet({required this.category, required this.month});

  final ExpenseCategory category;
  final DateTime month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final entries =
        ref
            .watch(
              categoryEntriesProvider((categoryId: category.id, month: month)),
            )
            .value ??
        const <Entry>[];
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                '${categoryLabel(l10n, category)} · ${monthLabel(l10n, month)}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            if (entries.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Text(
                  l10n.noExpensesMonth,
                  style: const TextStyle(color: AppColors.muted),
                ),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final e in entries)
                      ListTile(
                        title: Text(
                          (e.note?.trim().isNotEmpty ?? false)
                              ? e.note!
                              : categoryLabel(l10n, category),
                        ),
                        subtitle: Text(shortDate(l10n, e.date)),
                        trailing: Text(
                          fmt.format(e.amount),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.red,
                          ),
                        ),
                        onTap: () => showEntryDetails(context, e.id),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// Add a bill to be reminded of: name, amount, due date, every month.
Future<void> showAddBill(BuildContext context, WidgetRef ref) async {
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: const _AddBillSheet(),
    ),
  );
}

class _AddBillSheet extends ConsumerStatefulWidget {
  const _AddBillSheet();

  @override
  ConsumerState<_AddBillSheet> createState() => _AddBillSheetState();
}

class _AddBillSheetState extends ConsumerState<_AddBillSheet> {
  final _name = TextEditingController();
  int? _amount;
  DateTime _due = dayOf(DateTime.now()).add(const Duration(days: 7));
  bool _monthly = true;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final now = dayOf(DateTime.now());
    final d = await showDatePicker(
      context: context,
      initialDate: _due,
      firstDate: now.subtract(const Duration(days: 60)),
      lastDate: now.add(const Duration(days: 365 * 2)),
    );
    if (d != null) setState(() => _due = d);
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final name = _name.text.trim();
    if (name.isEmpty) {
      showToast(context, l10n.enterName);
      return;
    }
    await ref
        .read(reminderRepositoryProvider)
        .add(
          businessId: ref.read(businessIdProvider),
          type: ReminderType.bill,
          title: name,
          amount: _amount,
          // 9 AM on the day (the morning summary time).
          dueAt: DateTime(_due.year, _due.month, _due.day, 9),
          repeat: _monthly ? ReminderRepeat.monthly : ReminderRepeat.none,
        );
    await askNotificationsOnce(ref);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.addBill, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 14),
            TextField(
              key: const Key('billName'),
              controller: _name,
              autofocus: true,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.billName,
                hintText: l10n.billNameHint,
                counterText: '',
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: AmountField(
                    key: const Key('billAmount'),
                    symbol: fmt.currency.symbol,
                    onChanged: (v) => _amount = v,
                  ),
                ),
                const SizedBox(width: 10),
                PillButton(
                  icon: Icons.event_outlined,
                  label: l10n.dueOn(monthDay(l10n, _due)),
                  onPressed: _pickDue,
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _monthly,
              onChanged: (v) => setState(() => _monthly = v),
              title: Text(l10n.everyMonth),
            ),
            const SizedBox(height: 6),
            BigButton(
              key: const Key('saveBillButton'),
              label: l10n.save,
              icon: Icons.check_rounded,
              color: AppColors.indigo,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

/// "Paid" on a bill: Add expense, filled in from the bill (category
/// guessed from its name); saving marks the bill done.
void payBill(
  BuildContext context,
  Reminder bill,
  List<ExpenseCategory> categories,
) {
  final title = (bill.title ?? '').toLowerCase();
  final l10n = context.l10n;
  final guess = categories.where((c) {
    final names = {c.name.toLowerCase(), categoryLabel(l10n, c).toLowerCase()};
    return c.systemKey == null &&
        names.any((n) => n.isNotEmpty && title.contains(n));
  }).firstOrNull;
  context.push(
    Routes.cashEntry(
      EntryKind.expense,
      amount: bill.amount,
      note: bill.title,
      categoryId: guess?.id,
      billId: bill.id,
    ),
  );
}
