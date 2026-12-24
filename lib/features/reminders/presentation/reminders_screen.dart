import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/buttons.dart';
import '../../expenses/application/expense_providers.dart';
import '../../expenses/presentation/shop_expenses_view.dart' show payBill;
import '../application/reminder_items.dart';
import 'add_reminder_sheet.dart';
import 'reminder_settings_sheet.dart';

/// Reminders (brief §7.1 #18): Today (with anything overdue) / This week /
/// Later; Collect, Pay, Bills, To-do; mark done (with Undo); add one.
class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key, this.now});

  /// Test seam for "now".
  final DateTime? now;

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen> {
  /// Null = all.
  ReminderType? _filter;

  Future<void> _done(ReminderItem item) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final row = item.row;
    if (row != null && row.type == ReminderType.bill) {
      final categories =
          ref.read(expenseCategoriesProvider).value ??
          const <ExpenseCategory>[];
      payBill(context, row, categories);
      return;
    }
    Future<void> Function() undo;
    if (item.isLowStock || item.isExpiring || item.isBackup) {
      final key = item.isLowStock
          ? PrefKeys.lowStockSeen
          : item.isExpiring
          ? PrefKeys.expirySeen
          : PrefKeys.backupSeen;
      final prefs = ref.read(appPrefsProvider.notifier);
      final was = ref.read(appPrefsProvider).raw[key];
      await prefs.set(key, dayKey(DateTime.now()));
      undo = () => prefs.set(key, was);
    } else if (row != null) {
      final repo = ref.read(reminderRepositoryProvider);
      await repo.done(row.id);
      undo = () => repo.restore(row);
    } else {
      final shop = ref.read(shopRepositoryProvider);
      final p = item.party!;
      await shop.updateParty(
        p.id,
        const PartiesCompanion(dueDate: Value(null)),
      );
      undo = () =>
          shop.updateParty(p.id, PartiesCompanion(dueDate: Value(p.dueDate)));
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          // Flutter keeps a snackbar with an action up until tapped unless
          // told otherwise; Undo here lasts only its window.
          persist: false,
          content: Text(l10n.markedDone),
          action: SnackBarAction(label: l10n.undo, onPressed: undo),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final prefs = ref.watch(appPrefsProvider);
    ref.watch(expenseCategoriesProvider);
    final all = ref.watch(reminderItemsProvider);
    final now = widget.now ?? DateTime.now();
    final (h, m) = prefs.alertTime;
    final alert = timeOfDay(l10n, DateTime(2000, 1, 1, h, m));

    final items = all == null
        ? null
        : [
            for (final i in all)
              if (_filter == null || i.type == _filter) i,
          ];
    final filters = [
      (null, l10n.filterAllCount(all?.length ?? 0)),
      (ReminderType.collect, l10n.filterCollect),
      (ReminderType.pay, l10n.filterPay),
      (ReminderType.bill, l10n.filterBills),
      (ReminderType.todo, l10n.filterTodo),
    ];
    final sections = <ReminderSection, List<ReminderItem>>{};
    for (final i in items ?? const <ReminderItem>[]) {
      (sections[sectionOf(i.date, now)] ??= []).add(i);
    }
    String sectionTitle(ReminderSection s) => switch (s) {
      ReminderSection.today => l10n.todaySection(shortDate(l10n, now)),
      ReminderSection.week => l10n.thisWeek,
      ReminderSection.later => l10n.laterSection,
    };

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.remindersTitle),
            Text(
              prefs.alertOn ? l10n.phoneAlertAt(alert) : l10n.phoneAlertOff,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.muted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: SquareIconButton(
              key: const Key('reminderSettingsButton'),
              icon: Icons.tune_rounded,
              tooltip: l10n.reminderSettings,
              bordered: true,
              size: 44,
              onPressed: () => showReminderSettings(context),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
              child: Row(
                children: [
                  for (final (i, (type, label)) in filters.indexed)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: PillButton(
                        key: ValueKey('reminderFilter$i'),
                        label: label,
                        selected: _filter == type,
                        onPressed: () => setState(() => _filter = type),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: items == null
                ? const SizedBox.shrink()
                : items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        l10n.noReminders,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: 16),
                    children: [
                      for (final s in ReminderSection.values)
                        if (sections[s] case final list?) ...[
                          SectionLabel(sectionTitle(s).toUpperCase()),
                          AppCard(
                            child: Column(
                              children: [
                                for (final (i, item) in list.indexed) ...[
                                  if (i > 0)
                                    const Divider(
                                      height: 1,
                                      indent: 66,
                                      color: AppColors.separator,
                                    ),
                                  _Row(
                                    item: item,
                                    now: now,
                                    onDone: () => _done(item),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                    ],
                  ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: BigButton(
            key: const Key('addReminderButton'),
            label: l10n.addReminder,
            icon: Icons.add_rounded,
            color: AppColors.indigo,
            onPressed: () => showAddReminder(context),
          ),
        ),
      ),
    );
  }
}

class _Row extends ConsumerWidget {
  const _Row({required this.item, required this.now, required this.onDone});

  final ReminderItem item;
  final DateTime now;
  final VoidCallback onDone;

  String get _key => item.isBackup
      ? 'backup'
      : item.isLowStock
      ? 'lowStock'
      : item.isExpiring
      ? 'expiring'
      : item.row != null
      ? 'r${item.row!.id}'
      : 'p${item.party!.id}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final (icon, tint, color) = switch (item.type) {
      ReminderType.collect => (
        Icons.south_west_rounded,
        const Color(0xFFE3F3EB),
        AppColors.green,
      ),
      ReminderType.pay => (
        Icons.north_east_rounded,
        const Color(0xFFFCEDEC),
        AppColors.red,
      ),
      ReminderType.bill => (
        Icons.receipt_long_outlined,
        AppColors.amberTint,
        AppColors.amber,
      ),
      ReminderType.todo when item.isBackup => (
        Icons.cloud_off_rounded,
        AppColors.amberTint,
        AppColors.amber,
      ),
      ReminderType.todo => (
        Icons.checklist_rounded,
        AppColors.keypadOperator,
        AppColors.indigo,
      ),
    };
    final name = item.party?.name.split(RegExp(r'\s+')).first ?? '';
    final title = switch (item.type) {
      ReminderType.collect => l10n.collectFrom(name),
      ReminderType.pay => l10n.payTo(name),
      _ when item.isBackup => l10n.noBackupForDays(item.backupDays!),
      _ when item.isLowStock => l10n.restock(
        item.lowStock.length <= 2
            ? item.lowStock.map((p) => p.name).join(', ')
            : l10n.andMore(
                item.lowStock.take(2).map((p) => p.name).join(', '),
                item.lowStock.length - 2,
              ),
      ),
      _ when item.isExpiring => l10n.checkExpiry(
        item.expiring.length <= 2
            ? item.expiring.map((p) => p.name).join(', ')
            : l10n.andMore(
                item.expiring.take(2).map((p) => p.name).join(', '),
                item.expiring.length - 2,
              ),
      ),
      _ => item.row?.title ?? '',
    };

    final today = dayOf(now);
    final day = dayOf(item.date);
    final overdue = day.isBefore(today);
    final when = overdue
        ? l10n.overdueSince(monthDay(l10n, item.date))
        : item.isPartyDate && item.type == ReminderType.collect
        ? (day == today
              ? l10n.promisedToday
              : l10n.promisedOn(shortDate(l10n, item.date)))
        : day == today
        ? l10n.today
        : l10n.dueOn(shortDate(l10n, item.date));
    final repeat = switch (item.row?.repeat) {
      ReminderRepeat.daily => l10n.everyDay,
      ReminderRepeat.weekly => l10n.everyWeek,
      ReminderRepeat.monthly => l10n.everyMonth,
      _ => null,
    };
    final subtitle = item.isBackup
        ? l10n.backupToKeepSafe
        : item.isLowStock
        ? l10n.lowOnStock(item.lowStock.length)
        : item.isExpiring
        ? l10n.expiringSoon(item.expiring.length)
        : [when, ?repeat].join(' · ');
    final amount = item.amount;

    return InkWell(
      key: ValueKey('reminder$_key'),
      onTap: item.isBackup
          ? () => context.push(Routes.backupSettings)
          : item.isLowStock
          ? () => context.push(Routes.lowStockProducts)
          : item.isExpiring
          ? () => context.push(Routes.product(item.expiring.first.id))
          : item.party == null
          ? null
          : () => context.push(Routes.party(item.party!.id)),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 11, 6, 11),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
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
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: overdue ? AppColors.red : AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            if (amount != null && amount > 0)
              AmountText(
                symbol: fmt.parts(amount).symbol,
                number: fmt.parts(amount).number,
                size: 15,
                symbolSize: 11,
                color: item.type == ReminderType.collect
                    ? AppColors.green
                    : AppColors.red,
              ),
            IconButton(
              key: ValueKey('reminderDone$_key'),
              tooltip: l10n.markDone,
              onPressed: onDone,
              icon: const Icon(
                Icons.check_circle_outline_rounded,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
