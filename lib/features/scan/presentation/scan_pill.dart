import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/photos/photo_store.dart';
import '../../../shared/widgets/bill_photo.dart';
import '../../../shared/widgets/buttons.dart';
import 'scan_bill_screen.dart';

enum _PhotoAction { zoom, retake, remove }

/// "Scan bill" on an entry form: takes a bill photo for the entry, then
/// offers Zoom / Retake / Remove. Replaced or removed photos are deleted.
class ScanPill extends ConsumerWidget {
  const ScanPill({
    super.key,
    required this.photo,
    required this.supplier,
    required this.onChanged,
    this.height = 36,
  });

  final StoredPhoto? photo;
  final bool supplier;
  final ValueChanged<StoredPhoto?> onChanged;
  final double height;

  Future<void> _scan(BuildContext context, WidgetRef ref) async {
    final r = await context.push<ScanResult>(
      Routes.scan(supplier: supplier, fixed: true),
    );
    final got = r?.photo;
    if (got == null) return;
    final old = photo;
    if (old != null) await ref.read(photoStoreProvider).delete(old);
    onChanged(got);
  }

  Future<void> _menu(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final p = photo!;
    final a = await showModalBottomSheet<_PhotoAction>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: BillThumb(path: p.thumb, size: 44),
              title: Text(l10n.billPhoto),
            ),
            ListTile(
              key: const Key('photoZoom'),
              leading: const Icon(Icons.zoom_in_rounded),
              title: Text(l10n.zoom),
              onTap: () => Navigator.pop(context, _PhotoAction.zoom),
            ),
            ListTile(
              key: const Key('photoRetake'),
              leading: const Icon(Icons.document_scanner_outlined),
              title: Text(l10n.scanBill),
              onTap: () => Navigator.pop(context, _PhotoAction.retake),
            ),
            ListTile(
              key: const Key('photoRemove'),
              leading: const Icon(Icons.delete_outline_rounded),
              title: Text(l10n.removePhoto),
              onTap: () => Navigator.pop(context, _PhotoAction.remove),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    switch (a) {
      case null:
        return;
      case _PhotoAction.zoom:
        await showBillPhoto(context, p.photo);
      case _PhotoAction.retake:
        await _scan(context, ref);
      case _PhotoAction.remove:
        await ref.read(photoStoreProvider).delete(p);
        onChanged(null);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = photo;
    return PillButton(
      key: const Key('scanBillPill'),
      icon: p == null
          ? Icons.document_scanner_outlined
          : Icons.receipt_long_rounded,
      label: p == null ? l10n.scanBill : l10n.billPhoto,
      highlighted: p != null,
      height: height,
      onPressed: () => p == null ? _scan(context, ref) : _menu(context, ref),
    );
  }
}
