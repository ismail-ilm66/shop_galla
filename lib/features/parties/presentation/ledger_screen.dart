import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../core/domain/party_kind.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/money_format.dart';
import '../../../core/region/phone.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/kind_widgets.dart';
import '../../../shared/widgets/party_avatar.dart';
import '../../../shared/widgets/toast.dart';
import '../application/party_providers.dart';
import '../data/ledger_queries.dart';

/// Customer ledger (brief §7.2 #2) and Supplier ledger (#3): band header,
/// balance card with collect/pay-by date, actions, two-column entry list
/// with a running balance, paged 50 rows at a time.
class LedgerScreen extends ConsumerStatefulWidget {
  const LedgerScreen({super.key, required this.partyId});

  final int partyId;

  static const pageSize = 50;

  @override
  ConsumerState<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends ConsumerState<LedgerScreen> {
  int _limit = LedgerScreen.pageSize;
  LedgerPage? _last;
  bool _leaving = false;

  bool _onScroll(ScrollNotification n) {
    final page = _last;
    if (page != null &&
        page.hasMore &&
        page.rows.length >= _limit &&
        n.metrics.extentAfter < 600) {
      setState(() => _limit += LedgerScreen.pageSize);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final party = ref.watch(partyProvider(widget.partyId));
    final p = party.value;
    if (p == null) {
      if (party.hasValue && !_leaving) {
        // Deleted while open (or a stale link): go back.
        _leaving = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && context.canPop()) context.pop();
        });
      }
      return const Scaffold(body: SizedBox.shrink());
    }
    final page =
        ref
            .watch(ledgerProvider((partyId: widget.partyId, limit: _limit)))
            .value ??
        _last;
    _last = page;
    final kind = p.kind;
    final l10n = context.l10n;

    return Scaffold(
      body: Column(
        children: [
          _Header(party: p),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _BalanceCard(party: p)),
                  SliverToBoxAdapter(child: _Actions(party: p)),
                  SliverToBoxAdapter(child: _ColumnsHeader(kind: kind)),
                  if (page == null)
                    const SliverToBoxAdapter(child: SizedBox(height: 80))
                  else if (page.rows.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(32, 24, 32, 0),
                        child: Text(
                          l10n.noEntriesHint,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: DecoratedSliver(
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        sliver: SliverList.separated(
                          itemCount: page.rows.length,
                          itemBuilder: (context, i) =>
                              _EntryRow(row: page.rows[i], kind: kind),
                          separatorBuilder: (_, _) => const Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.separator,
                          ),
                        ),
                      ),
                    ),
                  if (page?.hasMore ?? false)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
                    ),
                  if (!kind.isCustomer && (page?.rows.isNotEmpty ?? false))
                    SliverToBoxAdapter(child: _MonthSum(party: p)),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomBar(party: p),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.party});

  final Party party;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final kind = party.kind;
    final dial = ref.watch(appPrefsProvider.select((p) => p.country.dialCode));
    return PartyBand(
      kind: kind,
      child: Row(
        children: [
          const BackButton(),
          PartyAvatar(name: party.name, borderColor: kind.line),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  party.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    KindChip(
                      kind: kind,
                      label: kind.isCustomer
                          ? l10n.customerLabel
                          : l10n.supplierLabel,
                    ),
                    const SizedBox(width: 6),
                    if (party.phone != null)
                      Flexible(
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            Phone.display(party.phone!, dial),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: l10n.moreOptions,
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (v) async {
              if (v == 'edit') {
                await context.push(Routes.editParty(party.id));
              } else if (v == 'delete') {
                await _confirmDelete(context, ref);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
              PopupMenuItem(
                value: 'delete',
                child: Text(
                  l10n.delete,
                  style: const TextStyle(color: AppColors.red),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deletePartyTitle(party.name)),
        content: Text(l10n.deletePartyBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    // The ledger pops itself when the party disappears.
    await ref.read(shopRepositoryProvider).deleteParty(party.id);
  }
}

class _BalanceCard extends ConsumerWidget {
  const _BalanceCard({required this.party});

  final Party party;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final b = party.balance;
    final first = party.name.split(RegExp(r'\s+')).first;
    final isCustomer = party.kind.isCustomer;
    final (String label, Color fg, Color bg, Color border) = switch (b) {
      > 0 => (
        isCustomer
            ? l10n.partyWillGiveYou(first)
            : l10n.youWillGiveParty(party.name),
        AppColors.red,
        const Color(0xFFFCEDEC),
        const Color(0xFFF3D3D1),
      ),
      < 0 => (
        isCustomer
            ? l10n.advanceFromParty(first)
            : l10n.advancePaidToParty(party.name),
        AppColors.green,
        const Color(0xFFE3F3EB),
        const Color(0xFFBFE3CF),
      ),
      _ => (
        l10n.settled,
        AppColors.muted,
        AppColors.card,
        AppColors.cardBorder,
      ),
    };
    final amount = fmt.parts(b.abs());
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
          const SizedBox(height: 2),
          AmountText(
            key: const Key('ledgerBalance'),
            symbol: amount.symbol,
            number: amount.number,
            size: 32,
            symbolSize: 20,
            color: fg,
          ),
          if (b > 0) ...[const SizedBox(height: 8), _DueDateRow(party: party)],
        ],
      ),
    );
  }
}

/// "Collect by Wed, Dec 30" / "Pay by …"; tap to pick or clear.
class _DueDateRow extends ConsumerWidget {
  const _DueDateRow({required this.party});

  final Party party;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final due = party.dueDate;
    final isCustomer = party.kind.isCustomer;
    final overdue = due != null && dayOf(due).isBefore(dayOf(DateTime.now()));
    final text = due == null
        ? (isCustomer ? l10n.setCollectDate : l10n.setPayDate)
        : isCustomer
        ? l10n.collectBy(shortDate(l10n, due))
        : l10n.payBy(shortDate(l10n, due));
    final color = overdue ? AppColors.red : const Color(0xFF8A5A00);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => pickDueDate(context, ref, party),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_rounded, size: 16, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: color,
                  decoration: due == null ? TextDecoration.underline : null,
                  decorationColor: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Picks (or clears) the party's collect-by / pay-by date.
Future<void> pickDueDate(
  BuildContext context,
  WidgetRef ref,
  Party party,
) async {
  final l10n = context.l10n;
  final now = DateTime.now();
  final initial = party.dueDate ?? dayOf(now).add(const Duration(days: 7));
  final picked = await showDatePicker(
    context: context,
    initialDate: initial.isBefore(now) ? now : initial,
    firstDate: dayOf(now).subtract(const Duration(days: 365)),
    lastDate: dayOf(now).add(const Duration(days: 365 * 2)),
    cancelText: party.dueDate == null ? l10n.cancel : l10n.removeDate,
  );
  // Cancel on an existing date means "Remove date".
  final Value<DateTime?> value;
  if (picked != null) {
    value = Value(picked);
  } else if (party.dueDate != null) {
    value = const Value(null);
  } else {
    return;
  }
  await ref
      .read(shopRepositoryProvider)
      .updateParty(party.id, PartiesCompanion(dueDate: value));
}

class _Actions extends ConsumerWidget {
  const _Actions({required this.party});

  final Party party;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    void soon() => showToast(context, l10n.comingSoon);
    final isCustomer = party.kind.isCustomer;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (isCustomer)
            _Action(
              icon: Icons.notifications_active_outlined,
              label: l10n.remind,
              onTap: soon,
            )
          else
            _Action(
              icon: Icons.event_outlined,
              label: l10n.payLater,
              onTap: () => pickDueDate(context, ref, party),
            ),
          _Action(
            icon: Icons.description_outlined,
            label: l10n.statement,
            onTap: soon,
          ),
          if (isCustomer)
            _Action(
              icon: Icons.chat_outlined,
              label: l10n.whatsapp,
              onTap: () => _whatsApp(context),
            )
          else
            _Action(
              icon: Icons.document_scanner_outlined,
              label: l10n.scanBill,
              onTap: soon,
            ),
          _Action(
            icon: Icons.call_outlined,
            label: l10n.call,
            onTap: () => _call(context),
          ),
        ],
      ),
    );
  }

  Future<void> _call(BuildContext context) async {
    final phone = party.phone;
    if (phone == null) {
      showToast(context, context.l10n.noPhoneNumber);
      return;
    }
    await launchUrl(Uri(scheme: 'tel', path: phone));
  }

  Future<void> _whatsApp(BuildContext context) async {
    final l10n = context.l10n;
    final phone = party.phone;
    if (phone == null) {
      showToast(context, l10n.noPhoneNumber);
      return;
    }
    final ok = await launchUrl(
      Uri.parse('https://wa.me/${Phone.waDigits(phone)}'),
      mode: LaunchMode.externalNonBrowserApplication,
    ).catchError((_) => false);
    if (!ok && context.mounted) showToast(context, l10n.whatsappNotInstalled);
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.fieldBorder),
                ),
                child: Icon(icon, color: AppColors.indigo, size: 22),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _amountColumn = 84.0;

class _ColumnsHeader extends StatelessWidget {
  const _ColumnsHeader({required this.kind});

  final PartyKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const style = TextStyle(
      fontSize: 11.5,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(30, 16, 30, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.entriesCol,
              style: style.copyWith(color: AppColors.muted),
            ),
          ),
          SizedBox(
            width: _amountColumn,
            child: Text(
              kind.isCustomer ? l10n.youGaveCol : l10n.boughtCol,
              textAlign: TextAlign.end,
              style: style.copyWith(color: AppColors.red),
            ),
          ),
          SizedBox(
            width: _amountColumn,
            child: Text(
              kind.isCustomer ? l10n.youGotCol : l10n.paidCol,
              textAlign: TextAlign.end,
              style: style.copyWith(color: AppColors.green),
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryRow extends ConsumerWidget {
  const _EntryRow({required this.row, required this.kind});

  final LedgerRow row;
  final PartyKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final e = row.entry;
    final delta = switch (e.kind) {
      EntryKind.gave || EntryKind.bought || EntryKind.opening => e.amount,
      EntryKind.got || EntryKind.paid => -e.amount,
      _ => 0,
    };
    final running = row.running;
    final bal = running < 0
        ? '${fmt.format(-running)} ${l10n.advance.toLowerCase()}'
        : fmt.format(running);
    final pending = e.detailsStatus == DetailsStatus.pending;
    final hasBill = e.photoPath != null || e.billNo != null;
    return InkWell(
      onTap: () => context.push(Routes.entry(e.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    monthDay(l10n, e.date),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _title(l10n),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: l10n.balanceShort(bal)),
                        if (pending)
                          TextSpan(
                            text: ' · ${l10n.detailsPending}',
                            style: const TextStyle(
                              color: AppColors.amber,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        else if (hasBill) ...[
                          const TextSpan(text: ' · '),
                          const WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Icon(
                              Icons.receipt_long_outlined,
                              size: 13,
                              color: AppColors.muted,
                            ),
                          ),
                          TextSpan(text: ' ${l10n.billTag}'),
                        ],
                      ],
                    ),
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: _amountColumn,
              child: delta > 0 ? _amount(fmt, delta, AppColors.red) : null,
            ),
            SizedBox(
              width: _amountColumn,
              child: delta < 0 ? _amount(fmt, -delta, AppColors.green) : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _amount(MoneyFormat fmt, int v, Color color) {
    final p = fmt.parts(v);
    return Align(
      alignment: AlignmentDirectional.topEnd,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: AmountText(
          symbol: p.symbol,
          number: p.number,
          size: 15,
          symbolSize: 11,
          color: color,
        ),
      ),
    );
  }

  String _title(AppLocalizations l10n) {
    final e = row.entry;
    final note = e.note?.trim();
    if (note != null && note.isNotEmpty) return note;
    if (row.items != null && row.items!.isNotEmpty) return row.items!;
    final acc = row.accountName;
    return switch (e.kind) {
      EntryKind.got => acc == null ? l10n.payment : l10n.paymentVia(acc),
      EntryKind.paid => acc == null ? l10n.paid : l10n.paidVia(acc),
      EntryKind.bought => l10n.boughtMaal,
      EntryKind.opening => l10n.openingBalance,
      _ => l10n.youGave,
    };
  }
}

class _MonthSum extends ConsumerWidget {
  const _MonthSum({required this.party});

  final Party party;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fmt = ref.watch(moneyFormatProvider);
    final sum =
        ref
            .watch(
              monthSumProvider((partyId: party.id, kind: EntryKind.bought)),
            )
            .value ??
        0;
    final p = fmt.parts(sum);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          Text(
            context.l10n.boughtThisMonth,
            style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
          ),
          const Spacer(),
          AmountText(
            symbol: p.symbol,
            number: p.number,
            size: 14,
            symbolSize: 10,
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.party});

  final Party party;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isCustomer = party.kind.isCustomer;
    return Container(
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
              key: const Key('ledgerOutButton'),
              label: isCustomer ? l10n.youGave : l10n.boughtMaal,
              icon: Icons.arrow_upward_rounded,
              color: AppColors.red,
              onPressed: () => context.push(
                Routes.addEntry(
                  party.id,
                  isCustomer ? EntryKind.gave : EntryKind.bought,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: BigButton(
              key: const Key('ledgerInButton'),
              label: isCustomer ? l10n.youGot : l10n.paid,
              icon: Icons.arrow_downward_rounded,
              color: AppColors.green,
              onPressed: () => context.push(
                Routes.addEntry(
                  party.id,
                  isCustomer ? EntryKind.got : EntryKind.paid,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
