import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatters.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/share/offscreen.dart';
import '../../../core/share/share_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/segmented_tabs.dart';
import '../../../shared/widgets/toast.dart';
import '../application/statement_data.dart';
import 'statement_pages.dart';

typedef StatementKey = ({
  int partyId,
  DateTime from,
  DateTime to,
  bool photos,
  String payment,
});

final statementProvider = FutureProvider.autoDispose
    .family<StatementData, StatementKey>(
      (ref, k) => StatementData.load(
        ref.watch(databaseProvider),
        partyId: k.partyId,
        from: k.from,
        to: k.to,
        photos: k.photos,
        paymentVia: (account) => '${k.payment} · $account',
      ),
    );

/// Statement PDF (brief §7.1 #17): date range, A4 preview, bill photos,
/// Save / Share / WhatsApp [name].
class StatementScreen extends ConsumerStatefulWidget {
  const StatementScreen({super.key, required this.partyId, this.now});

  final int partyId;

  /// Test seam for "today".
  final DateTime? now;

  @override
  ConsumerState<StatementScreen> createState() => _StatementScreenState();
}

class _StatementScreenState extends ConsumerState<StatementScreen> {
  int _range = 0;
  DateTimeRange? _custom;
  bool _photos = false;
  bool _busy = false;

  DateTime get _today {
    final n = widget.now ?? DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  (DateTime, DateTime) get _dates {
    final t = _today;
    return switch (_range) {
      0 => (DateTime(t.year, t.month), t),
      1 => (DateTime(t.year, t.month - 2), t),
      _ => (_custom?.start ?? DateTime(t.year, t.month), _custom?.end ?? t),
    };
  }

  StatementKey get _key {
    final (from, to) = _dates;
    return (
      partyId: widget.partyId,
      from: from,
      to: to,
      photos: _photos,
      payment: context.l10n.payment,
    );
  }

  Future<void> _pickCustom() async {
    final (from, to) = _dates;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: _today,
      initialDateRange: DateTimeRange(start: from, end: to),
    );
    if (picked != null) {
      setState(() {
        _custom = picked;
        _range = 2;
      });
    }
  }

  Future<void> _send(StatementData data, _Target target) async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = context.l10n;
    final fmt = ref.read(moneyFormatProvider);
    final share = ref.read(shareServiceProvider);
    final view = View.of(context);
    try {
      final pages = StatementPages(data, l10n, fmt);
      final bytes = await pagesToPdf(
        pages.all,
        view: view,
        title: '${data.party.name} · ${l10n.accountStatement}',
      );
      final name = _fileName(data);
      final text = l10n.statementMessage(
        data.business.name,
        statementPeriod(l10n, data.from, data.to),
        fmt.format(data.closing.abs()),
      );
      switch (target) {
        case _Target.save:
          final ok = await share.save(name: name, bytes: bytes);
          if (ok && mounted) showToast(context, l10n.savedCopy);
        case _Target.other:
          final path = await share.writeFile(name, bytes);
          await share.toOtherApps(
            path: path,
            mime: 'application/pdf',
            text: text,
          );
        case _Target.whatsapp:
          final path = await share.writeFile(name, bytes);
          final ok = await share.toWhatsApp(
            path: path,
            mime: 'application/pdf',
            e164: data.party.phone,
            text: text,
          );
          if (!ok && mounted) showToast(context, l10n.sentToOtherApps);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static String _fileName(StatementData d) {
    final who = d.party.name
        .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    String day(DateTime x) =>
        '${x.year}${x.month.toString().padLeft(2, '0')}'
        '${x.day.toString().padLeft(2, '0')}';
    return 'Statement-$who-${day(d.from)}-${day(d.to)}.pdf';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final async = ref.watch(statementProvider(_key));
    final data = async.value;
    final pages = data == null ? null : StatementPages(data, l10n, fmt);
    final first = data?.party.name.split(RegExp(r'\s+')).first ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.statementPdf),
            if (data != null)
              Text(
                '${data.party.name} · ${l10n.entriesCount(data.lines.length)}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SegmentedTabs(
              key: const Key('statementRange'),
              labels: [l10n.thisMonth, l10n.last3Months, l10n.customRange],
              selected: _range,
              onChanged: (i) {
                if (i == 2) {
                  _pickCustom();
                } else {
                  setState(() => _range = i);
                }
              },
            ),
          ),
          Expanded(
            child: pages == null
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    key: const Key('statementPreview'),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    itemCount: pages.count + 1,
                    itemBuilder: (context, i) {
                      if (i == pages.count) {
                        return _photosSwitch(data!);
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x1A141936),
                                blurRadius: 10,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: AspectRatio(
                              aspectRatio: a4.width / a4.height,
                              child: FittedBox(
                                child: SizedBox.fromSize(
                                  size: a4,
                                  child: pages.page(i),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.cardBorder)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  SquareIconButton(
                    key: const Key('statementSave'),
                    icon: Icons.download_rounded,
                    tooltip: l10n.savePdf,
                    bordered: true,
                    size: 54,
                    onPressed: data == null || _busy
                        ? null
                        : () => _send(data, _Target.save),
                  ),
                  const SizedBox(width: 10),
                  SquareIconButton(
                    key: const Key('statementShare'),
                    icon: Icons.ios_share_rounded,
                    tooltip: l10n.shareOtherApps,
                    bordered: true,
                    size: 54,
                    onPressed: data == null || _busy
                        ? null
                        : () => _send(data, _Target.other),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BigButton(
                      key: const Key('statementWhatsApp'),
                      label: l10n.whatsappName(first),
                      icon: _busy ? null : Icons.chat_rounded,
                      color: const Color(0xFF25D366),
                      foreground: const Color(0xFF073B1E),
                      height: 54,
                      onPressed: data == null || _busy
                          ? null
                          : () => _send(data, _Target.whatsapp),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _photosSwitch(StatementData data) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 0, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.includeBillPhotos,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
          Switch(
            key: const Key('statementPhotos'),
            value: _photos,
            onChanged: data.photoCount == 0 && !_photos
                ? null
                : (v) => setState(() => _photos = v),
          ),
        ],
      ),
    );
  }
}

enum _Target { save, other, whatsapp }
