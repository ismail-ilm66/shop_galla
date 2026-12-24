import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../core/domain/party_kind.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/amount_field.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/segmented_tabs.dart';
import '../../../shared/widgets/toast.dart';
import '../application/alert_sync.dart';

final _partiesProvider = FutureProvider.autoDispose
    .family<List<Party>, PartyKind>((ref, kind) {
      final db = ref.watch(databaseProvider);
      final biz = ref.watch(businessIdProvider);
      return (db.select(db.parties)
            ..where(
              (p) =>
                  p.businessId.equals(biz) &
                  p.kind.equalsValue(kind) &
                  p.deletedAt.isNull(),
            )
            ..orderBy([(p) => OrderingTerm.asc(p.name)]))
          .get();
    });

/// Add reminder: Collect / Pay (a customer or supplier), Bill, To-do; a
/// date and how often. True when one was saved.
Future<bool> showAddReminder(BuildContext context) async =>
    await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: const _AddReminderSheet(),
      ),
    ) ??
    false;

class _AddReminderSheet extends ConsumerStatefulWidget {
  const _AddReminderSheet();

  @override
  ConsumerState<_AddReminderSheet> createState() => _AddReminderSheetState();
}

class _AddReminderSheetState extends ConsumerState<_AddReminderSheet> {
  static const _types = [
    ReminderType.collect,
    ReminderType.pay,
    ReminderType.bill,
    ReminderType.todo,
  ];

  final _title = TextEditingController();
  ReminderType _type = ReminderType.collect;
  int? _partyId;
  int? _amount;
  DateTime _date = dayOf(DateTime.now()).add(const Duration(days: 1));
  ReminderRepeat _repeat = ReminderRepeat.none;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  bool get _forParty =>
      _type == ReminderType.collect || _type == ReminderType.pay;

  Future<void> _pickDate() async {
    final now = dayOf(DateTime.now());
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 2)),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final title = _title.text.trim();
    if (_forParty && _partyId == null) {
      showToast(context, l10n.chooseParty);
      return;
    }
    if (!_forParty && title.isEmpty) {
      showToast(context, l10n.enterName);
      return;
    }
    final (h, m) = ref.read(appPrefsProvider).alertTime;
    await ref
        .read(reminderRepositoryProvider)
        .add(
          businessId: ref.read(businessIdProvider),
          type: _type,
          partyId: _forParty ? _partyId : null,
          title: _forParty ? null : title,
          amount: _type == ReminderType.bill ? _amount : null,
          dueAt: DateTime(_date.year, _date.month, _date.day, h, m),
          repeat: _repeat,
        );
    await askNotificationsOnce(ref);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final kind = _type == ReminderType.pay
        ? PartyKind.supplier
        : PartyKind.customer;
    final parties = _forParty
        ? ref.watch(_partiesProvider(kind)).value ?? const <Party>[]
        : const <Party>[];
    final repeats = [
      (ReminderRepeat.none, l10n.noRepeat),
      (ReminderRepeat.daily, l10n.everyDay),
      (ReminderRepeat.weekly, l10n.everyWeek),
      (ReminderRepeat.monthly, l10n.everyMonth),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.addReminder,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 14),
            SegmentedTabs(
              key: const Key('reminderType'),
              labels: [
                l10n.filterCollect,
                l10n.filterPay,
                l10n.filterBills,
                l10n.filterTodo,
              ],
              selected: _types.indexOf(_type),
              onChanged: (i) => setState(() {
                _type = _types[i];
                _partyId = null;
              }),
            ),
            const SizedBox(height: 14),
            if (_forParty)
              DropdownButtonFormField<int>(
                key: ValueKey('reminderParty$kind'),
                initialValue: _partyId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: kind.isCustomer ? l10n.customer : l10n.supplier,
                ),
                items: [
                  for (final p in parties)
                    DropdownMenuItem(
                      value: p.id,
                      child: Text(
                        p.balance > 0
                            ? '${p.name} · ${fmt.format(p.balance)}'
                            : p.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _partyId = v),
              )
            else
              TextField(
                key: const Key('reminderTitle'),
                controller: _title,
                maxLength: 60,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: _type == ReminderType.bill
                      ? l10n.billName
                      : l10n.whatToDo,
                  hintText: _type == ReminderType.bill
                      ? l10n.billNameHint
                      : l10n.whatToDoHint,
                  counterText: '',
                ),
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                if (_type == ReminderType.bill) ...[
                  Expanded(
                    child: AmountField(
                      key: const Key('reminderAmount'),
                      symbol: fmt.currency.symbol,
                      onChanged: (v) => _amount = v,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                PillButton(
                  key: const Key('reminderDate'),
                  icon: Icons.event_outlined,
                  label: shortDate(l10n, _date),
                  onPressed: _pickDate,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              l10n.repeatLabel,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (r, label) in repeats)
                  PillButton(
                    key: ValueKey('reminderRepeat${r.name}'),
                    label: label,
                    highlighted: _repeat == r,
                    onPressed: () => setState(() => _repeat = r),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            BigButton(
              key: const Key('saveReminderButton'),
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
