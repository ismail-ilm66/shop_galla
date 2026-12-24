import 'package:drift/drift.dart'
    show BooleanExpressionOperators, NullsOrder, OrderingMode, OrderingTerm;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../core/domain/party_kind.dart';
import '../../../core/l10n/l10n.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/party_avatar.dart';
import '../../products/application/product_providers.dart' show normalizeName;

/// Customers or suppliers, most recent first.
final _partiesProvider = StreamProvider.autoDispose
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
            ..orderBy([
              (p) => OrderingTerm(
                expression: p.lastEntryAt,
                mode: OrderingMode.desc,
                nulls: NullsOrder.last,
              ),
              (p) => OrderingTerm.asc(p.name),
            ]))
          .watch();
    });

/// Search and pick a customer; null when closed.
Future<Party?> pickCustomer(BuildContext context) =>
    pickParty(context, PartyKind.customer);

/// Search and pick a customer or supplier; null when closed.
Future<Party?> pickParty(BuildContext context, PartyKind kind) =>
    showModalBottomSheet<Party>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _CustomerPicker(kind),
    );

class _CustomerPicker extends ConsumerStatefulWidget {
  const _CustomerPicker(this.kind);

  final PartyKind kind;

  @override
  ConsumerState<_CustomerPicker> createState() => _CustomerPickerState();
}

class _CustomerPickerState extends ConsumerState<_CustomerPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final all =
        ref.watch(_partiesProvider(widget.kind)).value ?? const <Party>[];
    final q = normalizeName(_q);
    final digits = _q.replaceAll(RegExp(r'\D'), '');
    final shown = [
      for (final p in all)
        if (q.isEmpty ||
            normalizeName(p.name).contains(q) ||
            (digits.length >= 3 && (p.phone ?? '').contains(digits)))
          p,
    ];
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(
                widget.kind.isCustomer ? l10n.pickCustomer : l10n.pickSupplier,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                key: const Key('customerSearch'),
                onChanged: (v) => setState(() => _q = v),
                decoration: InputDecoration(
                  hintText: widget.kind.isCustomer
                      ? l10n.searchCustomer
                      : l10n.searchSupplier,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final p in shown)
                    ListTile(
                      key: ValueKey('pickCustomer${p.id}'),
                      leading: PartyAvatar(name: p.name, size: 38),
                      title: Text(p.name),
                      subtitle: p.phone == null ? null : Text(p.phone!),
                      onTap: () => Navigator.pop(context, p),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
