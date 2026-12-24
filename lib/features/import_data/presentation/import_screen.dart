import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../app/telemetry.dart';
import '../../../core/domain/party_kind.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/platform/contact_picker.dart';
import '../../../core/region/phone.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/discard_guard.dart';
import '../../../shared/widgets/toast.dart';
import '../application/import_table.dart';
import '../application/importer.dart';

/// More → Import from contacts or Excel (brief §7.8 #30): customers and
/// suppliers with their balance due, checked before anything is added.
class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  final _rows = <ImportRow>[];
  PartyKind _kind = PartyKind.customer;
  bool _busy = false;
  int _skipped = 0;

  int get _toAdd => _rows.where((r) => !r.duplicate).length;

  String get _dial => ref.read(appPrefsProvider).country.dialCode;

  Future<void> _recheck() async {
    final db = ref.read(databaseProvider);
    final biz = ref.read(businessIdProvider);
    final existing =
        await (db.select(db.parties)
              ..where((p) => p.businessId.equals(biz) & p.deletedAt.isNull())
              ..orderBy([(p) => OrderingTerm.asc(p.id)]))
            .get();
    markDuplicates(_rows, existing, _dial);
    if (mounted) setState(() {});
  }

  Future<void> _pickContact() async {
    final c = await ref.read(contactPickerProvider).pick();
    if (c == null || c.name.isEmpty) return;
    _rows.add(ImportRow(name: c.name, phone: c.phone, kind: _kind));
    await _recheck();
  }

  Future<void> _pickFile() async {
    final l10n = context.l10n;
    final file = await ref.read(importFilePickerProvider)();
    if (file == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final table = await readImportFile(file, defaultKind: _kind);
      if (!mounted) return;
      if (table.rows.isEmpty) {
        showToast(context, l10n.importNothing);
        return;
      }
      _rows.addAll(table.rows);
      _skipped += table.skipped;
      await _recheck();
    } on Object {
      if (mounted) {
        showToast(
          context,
          l10n.importBadFile,
          duration: const Duration(seconds: 4),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _setKind(PartyKind kind) => setState(() {
    _kind = kind;
    for (final r in _rows) {
      if (!r.kindGiven) r.kind = kind;
    }
  });

  Future<void> _import() async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      final added = await importRows(
        ref.read(databaseProvider),
        ref.read(shopRepositoryProvider),
        businessId: ref.read(businessIdProvider),
        rows: _rows,
        dial: _dial,
      );
      Telemetry.event('import_done', {'count': added});
      if (!mounted) return;
      // Nothing left to lose: let the guard see that before leaving.
      setState(_rows.clear);
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      showToast(context, l10n.importDone(added));
      Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    const head = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.7,
      color: AppColors.muted,
    );

    Widget source({
      required IconData icon,
      required String title,
      required String sub,
      required String action,
      required Key key,
      required VoidCallback onPressed,
    }) => AppCard(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.indigo),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            sub,
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            key: key,
            onPressed: _busy ? null : onPressed,
            child: Text(action),
          ),
        ],
      ),
    );

    return DiscardGuard(
      dirty: _rows.isNotEmpty,
      entry: false,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.importTitle)),
        body: ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          children: [
            source(
              icon: Icons.contacts_outlined,
              title: l10n.importFromContactsTitle,
              sub: l10n.importFromContactsSub,
              action: l10n.pickAContact,
              key: const Key('importPickContact'),
              onPressed: _pickContact,
            ),
            source(
              icon: Icons.table_chart_outlined,
              title: l10n.importFromFileTitle,
              sub: l10n.importFromFileSub,
              action: l10n.chooseFile,
              key: const Key('importChooseFile'),
              onPressed: _pickFile,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(
                children: [
                  Text(l10n.importAddAs),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SegmentedButton<PartyKind>(
                      key: const Key('importKind'),
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: PartyKind.customer,
                          label: Text(l10n.customers),
                        ),
                        ButtonSegment(
                          value: PartyKind.supplier,
                          label: Text(l10n.suppliers),
                        ),
                      ],
                      selected: {_kind},
                      onSelectionChanged: (s) => _setKind(s.first),
                    ),
                  ),
                ],
              ),
            ),
            if (_busy && _rows.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (_rows.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(l10n.importToAdd(_toAdd), style: head),
              ),
              if (_skipped > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Text(
                    l10n.importSkippedRows(_skipped),
                    style: const TextStyle(
                      color: AppColors.amber,
                      fontSize: 13,
                    ),
                  ),
                ),
              AppCard(
                child: Column(
                  children: [
                    for (final (i, r) in _rows.indexed) ...[
                      if (i > 0) const Divider(height: 1),
                      _RowTile(
                        key: ValueKey('importRow$i'),
                        row: r,
                        phone: r.phone == null
                            ? null
                            : switch (Phone.toE164(r.phone!, _dial)) {
                                final e? => Phone.display(e, _dial),
                                null => r.phone,
                              },
                        amount: r.balance == 0
                            ? null
                            : r.balance > 0
                            ? fmt.format(r.balance)
                            : l10n.advanceAmount(fmt.format(-r.balance)),
                        kindLabel: r.kind.isCustomer
                            ? l10n.customer
                            : l10n.supplier,
                        dupLabel: l10n.importAlreadyIn,
                        onRemove: () async {
                          _rows.removeAt(i);
                          await _recheck();
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
        bottomNavigationBar: _toAdd == 0
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: FilledButton(
                    key: const Key('importAdd'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                    ),
                    onPressed: _busy ? null : _import,
                    child: Text(l10n.importAddCount(_toAdd)),
                  ),
                ),
              ),
      ),
    );
  }
}

class _RowTile extends StatelessWidget {
  const _RowTile({
    super.key,
    required this.row,
    required this.phone,
    required this.amount,
    required this.kindLabel,
    required this.dupLabel,
    required this.onRemove,
  });

  final ImportRow row;
  final String? phone;
  final String? amount;
  final String kindLabel;
  final String dupLabel;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final dup = row.duplicate;
    final sub = [kindLabel, ?phone, if (dup) dupLabel].join(' · ');
    return Opacity(
      opacity: dup ? 0.5 : 1,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 4, 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      decoration: dup ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  Text(
                    sub,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            if (amount case final a?)
              Text(
                a,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: row.balance > 0 == row.kind.isCustomer
                      ? AppColors.red
                      : AppColors.green,
                ),
              ),
            IconButton(
              tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
              onPressed: onRemove,
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
