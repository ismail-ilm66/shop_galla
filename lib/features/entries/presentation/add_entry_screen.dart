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
import '../../../core/money/money_format.dart';
import '../../../core/platform/whatsapp.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/effects.dart';
import '../../../data/repositories/entry_draft.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/calc_keypad.dart';
import '../../../shared/widgets/discard_guard.dart';
import '../../../shared/widgets/kind_widgets.dart';
import '../../../shared/widgets/toast.dart';
import '../../accounts/application/accounts_providers.dart';
import '../../parties/application/party_providers.dart';
import '../application/entry_rules.dart';
import '../application/saved_entry.dart';
import 'over_limit_sheet.dart';

/// Add entry (detailed, brief §7.1 #3): amount with + − × =, items/note,
/// date, scan bill, due date (udhaar) or "Paid via" (payments), and the
/// Over-limit warning before saving udhaar past the limit.
class AddEntryScreen extends ConsumerStatefulWidget {
  const AddEntryScreen({super.key, required this.partyId, required this.kind});

  final int partyId;

  /// gave / got (customer) or bought / paid (supplier).
  final EntryKind kind;

  @override
  ConsumerState<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends ConsumerState<AddEntryScreen> {
  CalcBuffer _calc = const CalcBuffer();
  final _note = TextEditingController();
  final _noteFocus = FocusNode();
  DateTime _date = DateTime.now();
  DateTime? _due;
  int? _accountId;
  bool _saving = false;

  EntryKind get _kind => widget.kind;
  bool get _raises => EntryRules.raisesBalance(_kind);
  Color get _color => _raises ? AppColors.red : AppColors.green;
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
    // Keep the time of day so same-day entries stay in typing order.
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

  Future<void> _pickDue() async {
    final now = dayOf(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _due ?? now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 2)),
      cancelText: _due == null ? null : context.l10n.removeDate,
    );
    setState(() => _due = picked);
  }

  Future<void> _pickAccount(List<Account> accounts) async {
    final l10n = context.l10n;
    final id = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l10n.paidViaTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final a in accounts)
              ListTile(
                leading: Icon(_accountIcon(a.type), color: AppColors.indigo),
                title: Text(a.name),
                trailing: a.id == _accountId
                    ? const Icon(Icons.check_rounded, color: AppColors.indigo)
                    : null,
                onTap: () => Navigator.pop(context, a.id),
              ),
          ],
        ),
      ),
    );
    if (id != null) setState(() => _accountId = id);
  }

  Future<void> _save(Party party, List<Account> accounts) async {
    final l10n = context.l10n;
    var amount = _amount;
    if (amount <= 0) {
      showToast(context, l10n.enterAmount);
      return;
    }
    if (_saving) return;
    if (EntryRules.overLimit(party, _kind, amount)) {
      final choice = await showOverLimitSheet(
        context,
        party: party,
        amount: amount,
      );
      if (!mounted) return;
      switch (choice) {
        case null:
          return;
        case AskToPayFirst():
          await _askToPay(party);
          return;
        case GiveUpToLimit(:final amount) when amount > 0:
          setState(() => _calc = CalcBuffer.fromMinor(amount));
        case GiveAnyway() || GiveUpToLimit():
          break;
      }
      amount = _amount;
    }
    setState(() => _saving = true);
    final accountId = EntryRules.usesAccount(_kind)
        ? (_accountId ?? _defaultAccount(accounts)?.id)
        : null;
    final note = _note.text.trim();
    final int id;
    try {
      id = await ref
          .read(ledgerRepositoryProvider)
          .addEntry(
            EntryDraft(
              businessId: party.businessId,
              partyId: party.id,
              kind: _kind,
              amount: amount,
              date: _date,
              note: note.isEmpty ? null : note,
              dueDate: _raises ? _due : null,
              accountId: accountId,
              source: EntrySource.manual,
            ),
          );
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      rethrow;
    }
    final saved = await SavedEntry.load(
      ref.read(databaseProvider),
      id,
      againLocation: Routes.addEntry(party.id, _kind),
    );
    if (!mounted) return;
    // The form is replaced, so Back from the success screen never
    // re-opens it with the old amount (brief §7.12).
    context.pushReplacement(Routes.saved, extra: saved);
  }

  Future<void> _askToPay(Party party) async {
    final l10n = context.l10n;
    final phone = party.phone;
    if (phone == null) {
      showToast(context, l10n.noPhoneNumber);
      return;
    }
    final shop = ref.read(currentBusinessProvider).value?.name ?? '';
    final fmt = ref.read(moneyFormatProvider);
    final ok = await openWhatsAppChat(
      phone,
      text: l10n.reminderMessage(party.name, shop, fmt.format(party.balance)),
    );
    if (!ok && mounted) showToast(context, l10n.whatsappNotInstalled);
  }

  static Account? _defaultAccount(List<Account> accounts) =>
      accounts.where((a) => a.type == AccountType.cash).firstOrNull ??
      accounts.firstOrNull;

  static IconData _accountIcon(AccountType t) => switch (t) {
    AccountType.cash => Icons.payments_outlined,
    AccountType.bank => Icons.account_balance_outlined,
    AccountType.wallet => Icons.account_balance_wallet_outlined,
    AccountType.other => Icons.savings_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final party = ref.watch(partyProvider(widget.partyId)).value;
    if (party == null) return const Scaffold(body: SizedBox.shrink());
    final fmt = ref.watch(moneyFormatProvider);
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    final (title, subtitle) = switch (_kind) {
      EntryKind.gave => (l10n.youGaveTo(party.name), l10n.addsToTheirDue),
      EntryKind.got => (l10n.youGotFrom(party.name), l10n.lowersTheirDue),
      EntryKind.bought => (l10n.boughtFrom(party.name), l10n.addsToYourDue),
      _ => (l10n.paidTo(party.name), l10n.lowersYourDue),
    };
    final amount = _amount;
    final dirty = amount > 0 || _note.text.trim().isNotEmpty;
    final today = dayOf(DateTime.now()) == dayOf(_date);
    final account = EntryRules.usesAccount(_kind)
        ? (accounts.where((a) => a.id == _accountId).firstOrNull ??
              _defaultAccount(accounts))
        : null;
    final keypadVisible = !_noteFocus.hasFocus;

    return DiscardGuard(
      dirty: dirty && !_saving,
      child: Scaffold(
        body: Column(
          children: [
            PartyBand(
              kind: party.kind,
              child: Row(
                children: [
                  IconButton(
                    tooltip: l10n.close,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            KindChip(
                              kind: party.kind,
                              label: party.kind.isCustomer
                                  ? l10n.customerLabel
                                  : l10n.supplierLabel,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 12),
                children: [
                  _AmountCard(
                    calc: _calc,
                    color: _color,
                    fmt: fmt,
                    newBalance: _newBalanceText(l10n, fmt, party, amount),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.itemsOrNote,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          key: const Key('entryNote'),
                          controller: _note,
                          focusNode: _noteFocus,
                          maxLength: 200,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(counterText: ''),
                          onSubmitted: (_) => _noteFocus.unfocus(),
                        ),
                      ],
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
                        PillButton(
                          icon: Icons.document_scanner_outlined,
                          label: l10n.scanBill,
                          onPressed: () => showToast(context, l10n.comingSoon),
                        ),
                        if (_raises)
                          PillButton(
                            key: const Key('dueDatePill'),
                            icon: Icons.event_outlined,
                            label: _due == null
                                ? l10n.dueDate
                                : l10n.dueOn(monthDay(l10n, _due!)),
                            highlighted: _due != null,
                            onPressed: _pickDue,
                          ),
                        if (account != null)
                          PillButton(
                            key: const Key('paidViaPill'),
                            icon: _accountIcon(account.type),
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
                  key: const Key('saveEntryButton'),
                  label: l10n.saveEntry,
                  icon: Icons.check_rounded,
                  color: _color,
                  onPressed: amount > 0 && !_saving
                      ? () => _save(party, accounts)
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _newBalanceText(
    AppLocalizations l10n,
    MoneyFormat fmt,
    Party party,
    int amount,
  ) {
    final b = party.balance + Effects.party(_kind, amount);
    if (b == 0) return l10n.newBalanceSettled;
    if (b < 0) return l10n.newBalanceAdvance(fmt.format(-b));
    return party.kind.isCustomer
        ? l10n.newBalanceDue(fmt.format(b))
        : l10n.newBalanceToPay(fmt.format(b));
  }
}

/// The big amount with a blinking caret; shows the expression and its
/// result while + − × are in use.
class _AmountCard extends StatelessWidget {
  const _AmountCard({
    required this.calc,
    required this.color,
    required this.fmt,
    required this.newBalance,
  });

  final CalcBuffer calc;
  final Color color;
  final MoneyFormat fmt;
  final String newBalance;

  /// Groups the whole part of each number: "12000+300" → "12,000+300".
  String _pretty(String text) => text.replaceAllMapped(
    RegExp(r'(^|[+−×])(\d+)'),
    (m) =>
        '${m[1]}${MoneyFormat.group(m[2]!, lakh: fmt.currency.lakhGrouping)}',
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = calc.evaluate() ?? 0;
    final shown = calc.isEmpty ? '0' : _spaced(_pretty(calc.text));
    final style = TextStyle(
      fontFamily: AppFonts.display,
      fontFamilyFallback: AppFonts.fallback,
      fontFeatures: AppFonts.tabular,
      fontWeight: FontWeight.w700,
      color: calc.isEmpty ? AppColors.muted : AppColors.ink,
    );
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.amount,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Directionality(
            textDirection: TextDirection.ltr,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '${fmt.currency.symbol} ',
                    style: style.copyWith(fontSize: 22, color: AppColors.muted),
                  ),
                  Text(
                    shown,
                    key: const Key('amountDisplay'),
                    style: style.copyWith(fontSize: 40),
                  ),
                  _Caret(color: color, tick: calc.text),
                ],
              ),
            ),
          ),
          if (calc.hasOperator)
            Text(
              '= ${fmt.format(value)}',
              style: style.copyWith(fontSize: 16, color: color),
            ),
          const SizedBox(height: 2),
          Text(
            newBalance,
            style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }

  static String _spaced(String s) =>
      s.replaceAllMapped(RegExp('[+−×]'), (m) => ' ${m[0]} ');
}

/// Blinks for a few seconds after each key, then stays solid (also keeps
/// the screen idle for battery and for tests).
class _Caret extends StatefulWidget {
  const _Caret({required this.color, required this.tick});

  final Color color;

  /// Changes on every key press to restart the blink.
  final String tick;

  @override
  State<_Caret> createState() => _CaretState();
}

class _CaretState extends State<_Caret> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..addStatusListener((_) => setState(() {}));

  void _blink() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _c
      ..value = 0
      ..repeat(count: 5);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _blink();
  }

  @override
  void didUpdateWidget(_Caret old) {
    super.didUpdateWidget(old);
    if (old.tick != widget.tick) _blink();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Opacity(
        opacity: !_c.isAnimating || _c.value < 0.5 ? 1 : 0,
        child: Container(
          width: 2,
          height: 34,
          margin: const EdgeInsets.only(left: 3),
          color: widget.color,
        ),
      ),
    );
  }
}
