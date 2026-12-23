import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../core/domain/party_kind.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/party_avatar.dart';
import '../../khata/application/khata_providers.dart';
import '../../khata/data/khata_queries.dart';

/// Search all customers (or suppliers) and pick one, or add a new one by
/// name. Returns the picked or added party.
Future<Party?> showPartyPicker(BuildContext context, PartyKind kind) =>
    showModalBottomSheet<Party>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _PartyPicker(kind: kind),
    );

class _PartyPicker extends ConsumerStatefulWidget {
  const _PartyPicker({required this.kind});

  final PartyKind kind;

  @override
  ConsumerState<_PartyPicker> createState() => _PartyPickerState();
}

class _PartyPickerState extends ConsumerState<_PartyPicker> {
  final _search = TextEditingController();
  bool _adding = false;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _add(String name) async {
    if (_adding) return;
    setState(() => _adding = true);
    final db = ref.read(databaseProvider);
    final id = await ref
        .read(shopRepositoryProvider)
        .addParty(
          businessId: ref.read(businessIdProvider),
          kind: widget.kind,
          name: name,
        );
    final p = await (db.select(
      db.parties,
    )..where((x) => x.id.equals(id))).getSingle();
    if (mounted) Navigator.pop(context, p);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = _search.text.trim();
    final rows =
        ref
            .watch(
              partyListProvider((
                kind: widget.kind,
                search: text,
                sort: PartySort.recent,
                filter: PartyFilter.all,
                limit: 40,
              )),
            )
            .value ??
        const <PartyRow>[];
    final exact = rows.any(
      (r) => r.party.name.toLowerCase() == text.toLowerCase(),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                key: const Key('partyPickerSearch'),
                controller: _search,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: widget.kind.isCustomer
                      ? l10n.searchCustomer
                      : l10n.searchSupplier,
                ),
                onSubmitted: (_) {
                  if (text.isNotEmpty && !exact) _add(text);
                },
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  if (text.isNotEmpty && !exact)
                    ListTile(
                      key: const Key('partyPickerAdd'),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.dashed),
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: AppColors.indigo,
                        ),
                      ),
                      title: Text(
                        l10n.addNamed(text),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.indigo,
                        ),
                      ),
                      onTap: () => _add(text),
                    ),
                  for (final r in rows)
                    ListTile(
                      leading: PartyAvatar(name: r.party.name),
                      title: Text(r.party.name),
                      onTap: () => Navigator.pop(context, r.party),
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
