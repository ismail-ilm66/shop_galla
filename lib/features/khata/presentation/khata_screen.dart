import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/prefs.dart';
import '../../../app/router.dart';
import '../../../core/domain/party_kind.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/segmented_tabs.dart';
import '../application/khata_providers.dart';
import '../data/khata_queries.dart';
import 'widgets/business_switcher.dart';
import 'widgets/hero_totals_card.dart';
import 'widgets/home_tip.dart';
import 'widgets/party_tile.dart';

/// Home · Khata (brief §7.1 #1, §7.3 #9).
class KhataScreen extends ConsumerStatefulWidget {
  const KhataScreen({super.key});

  static const pageSize = 50;

  @override
  ConsumerState<KhataScreen> createState() => _KhataScreenState();
}

class _KhataScreenState extends ConsumerState<KhataScreen> {
  final _search = TextEditingController();
  String _query = '';
  PartySort _sort = PartySort.recent;
  PartyFilter _filter = PartyFilter.all;
  int _limit = KhataScreen.pageSize;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _setKind(PartyKind kind) {
    ref.read(homeKindProvider.notifier).set(kind);
    setState(() => _limit = KhataScreen.pageSize);
  }

  Future<void> _openFilter() async {
    final r = await showFilterSheet(context, _sort, _filter);
    if (r != null) {
      setState(() {
        _sort = r.$1;
        _filter = r.$2;
        _limit = KhataScreen.pageSize;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kind = ref.watch(homeKindProvider);
    final totals = ref.watch(khataTotalsProvider).value;
    final query = (
      kind: kind,
      search: _query,
      sort: _sort,
      filter: _filter,
      limit: _limit,
    );
    final rows = ref.watch(partyListProvider(query)).value;
    final showTip = !ref.watch(
      appPrefsProvider.select((p) => p.flag(PrefKeys.homeTipShown)),
    );
    final hasMore = rows != null && rows.length >= _limit;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                const SliverToBoxAdapter(child: _HomeHeader()),
                SliverToBoxAdapter(
                  child: HeroTotalsCard(
                    onOverdueTap: () => setState(() {
                      _setKind(PartyKind.customer);
                      _sort = PartySort.oldestDue;
                      _filter = PartyFilter.due;
                    }),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: SegmentedTabs(
                      labels: [
                        l10n.customersCount(totals?.customerCount ?? 0),
                        l10n.suppliersCount(totals?.supplierCount ?? 0),
                      ],
                      selected: kind.index,
                      onChanged: (i) => _setKind(PartyKind.values[i]),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: TextField(
                              controller: _search,
                              onChanged: (v) => setState(() {
                                _query = v;
                                _limit = KhataScreen.pageSize;
                              }),
                              textInputAction: TextInputAction.search,
                              decoration: InputDecoration(
                                hintText: kind.isCustomer
                                    ? l10n.searchCustomer
                                    : l10n.searchSupplier,
                                prefixIcon: const Icon(Icons.search_rounded),
                                contentPadding: EdgeInsets.zero,
                                suffixIcon: _query.isEmpty
                                    ? null
                                    : IconButton(
                                        tooltip: l10n.close,
                                        icon: const Icon(Icons.close_rounded),
                                        onPressed: () => setState(() {
                                          _search.clear();
                                          _query = '';
                                        }),
                                      ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SquareIconButton(
                          icon: Icons.tune_rounded,
                          tooltip: l10n.filterAndSort,
                          iconColor:
                              _sort != PartySort.recent ||
                                  _filter != PartyFilter.all
                              ? AppColors.indigo
                              : AppColors.ink,
                          onPressed: _openFilter,
                        ),
                      ],
                    ),
                  ),
                ),
                if (rows == null)
                  const SliverToBoxAdapter(child: SizedBox(height: 200))
                else if (rows.isEmpty)
                  SliverToBoxAdapter(
                    child: _EmptyList(kind: kind, searching: _query.isNotEmpty),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    sliver: DecoratedSliver(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      sliver: SliverList.builder(
                        itemCount: rows.length,
                        itemBuilder: (context, i) {
                          if (hasMore && i == rows.length - 10) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted && _limit <= rows.length) {
                                setState(() => _limit += KhataScreen.pageSize);
                              }
                            });
                          }
                          final row = rows[i];
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (i > 0) const Divider(indent: 70),
                              PartyTile(
                                key: ValueKey(row.party.id),
                                row: row,
                                onTap: () =>
                                    context.push(Routes.party(row.party.id)),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
            if (showTip)
              const PositionedDirectional(
                start: 16,
                end: 16,
                bottom: 88,
                child: HomeTip(),
              ),
            PositionedDirectional(
              start: 16,
              end: 16,
              bottom: 16,
              child: _Dock(kind: kind),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeHeader extends ConsumerWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final business = ref.watch(currentBusinessProvider).value;
    final reminders = ref.watch(dueRemindersCountProvider).value ?? 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => showBusinessSwitcher(context),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.indigo,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.storefront_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.myBusiness,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.muted,
                          ),
                        ),
                        Text(
                          '${business?.name ?? ''} ▾',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(
                            context,
                          ).textTheme.titleLarge?.copyWith(fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          SquareIconButton(
            icon: Icons.notifications_none_rounded,
            tooltip: l10n.remindersToday(reminders),
            badge: reminders,
            onPressed: () => context.push(Routes.reminders),
          ),
        ],
      ),
    );
  }
}

class _Dock extends StatelessWidget {
  const _Dock({required this.kind});

  final PartyKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: AppColors.saffron.withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: BigButton(
              key: const Key('quickEntryButton'),
              label: l10n.quickEntry,
              icon: Icons.bolt_rounded,
              color: AppColors.saffron,
              foreground: AppColors.onSaffron,
              height: 58,
              onPressed: () => context.push(Routes.quickEntry(kind)),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SquareIconButton(
          icon: Icons.mic_rounded,
          tooltip: l10n.speakAnEntry,
          size: 58,
          color: AppColors.indigo,
          iconColor: Colors.white,
          bordered: false,
          onPressed: () => context.push(Routes.voiceEntry),
        ),
        const SizedBox(width: 10),
        SquareIconButton(
          icon: kind.isCustomer
              ? Icons.person_add_alt_1_rounded
              : Icons.add_business_rounded,
          tooltip: kind.isCustomer ? l10n.addCustomer : l10n.addSupplier,
          size: 58,
          onPressed: () => context.push(Routes.addParty(kind)),
        ),
      ],
    );
  }
}

class _EmptyList extends StatelessWidget {
  const _EmptyList({required this.kind, required this.searching});

  final PartyKind kind;
  final bool searching;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = searching
        ? l10n.noMatches
        : kind.isCustomer
        ? l10n.noCustomersYet
        : l10n.noSuppliersYet;
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 48, 32, 0),
      child: Column(
        children: [
          Icon(
            kind.isCustomer
                ? Icons.people_outline_rounded
                : Icons.local_shipping_outlined,
            size: 48,
            color: AppColors.dashed,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          if (!searching) ...[
            const SizedBox(height: 4),
            Text(
              l10n.addFirstPartyHint,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted),
            ),
          ],
        ],
      ),
    );
  }
}
