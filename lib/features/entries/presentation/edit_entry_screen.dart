import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/calculator.dart';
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
import '../../../shared/widgets/segmented_tabs.dart';
import '../../../shared/widgets/toast.dart';
import '../../parties/application/party_providers.dart';
import '../application/entry_providers.dart';
import '../application/entry_rules.dart';
import 'entry_text.dart';
import 'over_limit_sheet.dart';

/// Edit entry (brief §7.8 #35): new vs old amount, gave/got switch, live
/// balance change, "Send updated slip". Every change is logged.
class EditEntryScreen extends ConsumerStatefulWidget {
  const EditEntryScreen({super.key, required this.entryId});

  final int entryId;

  @override
  ConsumerState<EditEntryScreen> createState() => _EditEntryScreenState();
}

class _EditEntryScreenState extends ConsumerState<EditEntryScreen> {
  Entry? _orig;
  CalcBuffer _calc = const CalcBuffer();
  late EntryKind _kind;
  late DateTime _date;
  String? _note;
  bool _sendSlip = true;
  bool _saving = false;

  void _load(Entry e, Party? p) {
    if (_orig != null) return;
    _orig = e;
    _calc = CalcBuffer.fromMinor(e.amount);
    _kind = e.kind;
    _date = e.date;
    _note = e.note;
    _sendSlip = p?.phone != null;
  }

  int get _amount => _calc.evaluate() ?? 0;

  bool get _dirty {
    final o = _orig;
    if (o == null) return false;
    return _amount != o.amount ||
        _kind != o.kind ||
        _date != o.date ||
        (_note ?? '') != (o.note ?? '');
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
    setState(
      () => _date = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _date.hour,
        _date.minute,
        _date.second,
      ),
    );
  }

  Future<void> _editNote() async {
    final l10n = context.l10n;
    final c = TextEditingController(text: _note);
    final v = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.itemsOrNote),
        content: TextField(
          controller: c,
          autofocus: true,
          maxLength: 200,
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, c.text),
            child: Text(l10n.done),
          ),
        ],
      ),
    );
    c.dispose();
    if (v != null) setState(() => _note = v.trim().isEmpty ? null : v.trim());
  }

  /// Party balance after the edit.
  int _after(Party p, Entry o) =>
      p.balance -
      Effects.party(o.kind, o.amount) +
      Effects.party(_kind, _amount);

  Future<void> _save(Entry o, Party? p) async {
    final l10n = context.l10n;
    final amount = _amount;
    if (amount <= 0) {
      showToast(context, l10n.enterAmount);
      return;
    }
    if (_saving) return;
    if (p != null) {
      // Check the limit against the balance without this entry.
      final without = p.copyWith(
        balance: p.balance - Effects.party(o.kind, o.amount),
      );
      if (_after(p, o) > p.balance &&
          EntryRules.overLimit(without, _kind, amount)) {
        final choice = await showOverLimitSheet(
          context,
          party: without,
          amount: amount,
        );
        if (!mounted) return;
        switch (choice) {
          case null || AskToPayFirst():
            return;
          case GiveUpToLimit(:final amount) when amount > 0:
            setState(() => _calc = CalcBuffer.fromMinor(amount));
            return;
          case GiveAnyway() || GiveUpToLimit():
            break;
        }
      }
    }
    setState(() => _saving = true);
    var draft = EntryDraft.fromEntry(o).copyWith(
      kind: _kind,
      amount: _amount,
      date: _date,
      note: _note,
      clearNote: _note == null,
    );
    // A switch between udhaar and payment moves the money through the
    // cash account, or takes it out.
    if (EntryRules.usesAccount(_kind) && o.accountId == null) {
      final cash = await ref
          .read(shopRepositoryProvider)
          .cashAccount(o.businessId);
      draft = draft.copyWith(accountId: cash.id);
    } else if (!EntryRules.usesAccount(_kind) && o.kind != EntryKind.opening) {
      draft = draft.copyWith(clearAccount: true);
    }
    if (!EntryRules.raisesBalance(_kind)) {
      draft = draft.copyWith(clearDueDate: true);
    }
    await ref.read(ledgerRepositoryProvider).updateEntry(o.id, draft);
    if (!mounted) return;
    final send = _sendSlip && p?.phone != null;
    final fmt = ref.read(moneyFormatProvider);
    final shop = ref.read(currentBusinessProvider).value?.name ?? '';
    final text = p == null
        ? null
        : l10n.slipText(
            shop,
            kindVerb(l10n, _kind),
            fmt.format(_amount),
            fmt.format(_after(p, o)),
          );
    showToast(context, l10n.changesSaved);
    context.pop();
    if (send && text != null) await openWhatsAppChat(p!.phone!, text: text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final e = ref.watch(entryProvider(widget.entryId)).value;
    final party = e?.partyId == null
        ? null
        : ref.watch(partyProvider(e!.partyId!)).value;
    if (e == null || (e.partyId != null && party == null)) {
      return const Scaffold(body: SizedBox.shrink());
    }
    _load(e, party);
    final o = _orig!;
    final amount = _amount;
    final changed = amount != o.amount;
    final first = party?.name.split(RegExp(r'\s+')).first ?? '';
    final raises = EntryRules.raisesBalance(_kind);
    final color = _kind == EntryKind.opening
        ? AppColors.indigo
        : (raises ? AppColors.red : AppColors.green);
    final isCustomer = party?.kind.isCustomer ?? true;
    final pair = isCustomer
        ? (EntryKind.gave, EntryKind.got)
        : (EntryKind.bought, EntryKind.paid);
    final canSwitch = o.kind == pair.$1 || o.kind == pair.$2;
    const style = TextStyle(
      fontFamily: AppFonts.display,
      fontFamilyFallback: AppFonts.fallback,
      fontFeatures: AppFonts.tabular,
      fontWeight: FontWeight.w700,
    );

    return DiscardGuard(
      entry: false,
      dirty: _dirty && !_saving,
      child: Scaffold(
        body: Column(
          children: [
            if (party != null)
              PartyBand(
                kind: party.kind,
                child: Row(
                  children: [
                    const BackButton(),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.editEntry,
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
                                label: isCustomer
                                    ? l10n.customerLabel
                                    : l10n.supplierLabel,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '${party.name} · ${monthDay(l10n, o.date)}',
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
              )
            else
              AppBar(title: Text(l10n.editEntry)),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 8),
                children: [
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: color, width: 2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              kindVerb(l10n, _kind),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: color,
                              ),
                            ),
                            if (changed) ...[
                              const Spacer(),
                              Text(
                                '${l10n.was} ',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.muted,
                                ),
                              ),
                              Text(
                                fmt.format(o.amount),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.muted,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text.rich(
                              key: const Key('editAmount'),
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: '${fmt.currency.symbol} ',
                                    style: const TextStyle(
                                      fontSize: 22,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                  TextSpan(
                                    text: _calc.isEmpty
                                        ? '0'
                                        : fmt.number(amount),
                                  ),
                                ],
                              ),
                              style: style.copyWith(fontSize: 40),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (canSwitch)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: SegmentedTabs(
                        labels: [
                          kindVerb(l10n, pair.$1),
                          kindVerb(l10n, pair.$2),
                        ],
                        selected: _kind == pair.$1 ? 0 : 1,
                        selectedColor: _kind == pair.$1
                            ? AppColors.red
                            : AppColors.green,
                        selectedTextColor: Colors.white,
                        onChanged: (i) =>
                            setState(() => _kind = i == 0 ? pair.$1 : pair.$2),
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
                          label: monthDay(l10n, _date),
                          onPressed: _pickDate,
                        ),
                        PillButton(
                          icon: Icons.edit_note_rounded,
                          label: _note ?? l10n.note,
                          highlighted: _note != o.note,
                          onPressed: _editNote,
                        ),
                      ],
                    ),
                  ),
                  if (party != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.partysBalance(first),
                              style: const TextStyle(color: AppColors.muted),
                            ),
                          ),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              '${fmt.format(party.balance)} → '
                              '${fmt.format(_after(party, o))}',
                              key: const Key('editBalancePreview'),
                              style: style.copyWith(fontSize: 15),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: CalcKeypad(onKey: _onKey),
            ),
            if (party?.phone != null)
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                value: _sendSlip,
                onChanged: (v) => setState(() => _sendSlip = v),
                title: Text(
                  l10n.sendUpdatedSlip(first),
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: BigButton(
                  key: const Key('saveEditButton'),
                  label: l10n.saveChanges,
                  icon: Icons.check_rounded,
                  color: AppColors.indigo,
                  onPressed: _dirty && amount > 0 && !_saving
                      ? () => _save(o, party)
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
