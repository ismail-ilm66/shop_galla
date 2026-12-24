import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../../../shared/widgets/toast.dart';
import '../application/settings_actions.dart';

/// More → Payment QR on slips: the shop's Easypaisa / JazzCash / bank QR,
/// printed on every slip and PDF.
class PaymentQrScreen extends ConsumerStatefulWidget {
  const PaymentQrScreen({super.key});

  @override
  ConsumerState<PaymentQrScreen> createState() => _PaymentQrScreenState();
}

class _PaymentQrScreenState extends ConsumerState<PaymentQrScreen> {
  final _note = TextEditingController();
  bool _noteLoaded = false;
  bool _busy = false;
  File? _file;
  String? _fileFor;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _resolve(String? rel) async {
    if (rel == _fileFor) return;
    _fileFor = rel;
    final f = rel == null ? null : await ref.read(photoStoreProvider).file(rel);
    if (mounted) setState(() => _file = f);
  }

  Future<void> _pick(Business b) async {
    final bytes = await ref.read(qrPickerProvider)();
    if (bytes == null || !mounted) return;
    setState(() => _busy = true);
    final rel = await storePaymentQr(
      ref.read(photoStoreProvider),
      bytes,
      old: b.paymentQrPath,
    );
    if (rel != null) {
      await ref
          .read(shopRepositoryProvider)
          .updateBusiness(b.id, BusinessesCompanion(paymentQrPath: Value(rel)));
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (rel != null) showToast(context, context.l10n.qrSaved);
  }

  Future<void> _remove(Business b) async {
    final rel = b.paymentQrPath;
    if (rel == null) return;
    await ref
        .read(shopRepositoryProvider)
        .updateBusiness(
          b.id,
          const BusinessesCompanion(paymentQrPath: Value(null)),
        );
    await removePaymentQr(ref.read(photoStoreProvider), rel);
  }

  Future<void> _saveNote(Business b) async {
    final t = _note.text.trim();
    await ref
        .read(shopRepositoryProvider)
        .updateBusiness(
          b.id,
          BusinessesCompanion(paymentNote: Value(t.isEmpty ? null : t)),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final b = ref.watch(currentBusinessProvider).value;
    if (b != null && !_noteLoaded) {
      _noteLoaded = true;
      _note.text = b.paymentNote ?? '';
    }
    unawaited(_resolve(b?.paymentQrPath));
    final file = _file;
    final has = b?.paymentQrPath != null && file != null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.paymentQrOnSlips)),
      body: b == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                  child: Text(
                    has ? l10n.qrOnSlipsOn : l10n.addQrHint,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Container(
                    key: const Key('qrPreview'),
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.fieldBorder),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _busy
                        ? const Center(child: CircularProgressIndicator())
                        : has
                        ? Image.file(file, fit: BoxFit.contain)
                        : const Icon(
                            Icons.qr_code_2_rounded,
                            size: 96,
                            color: AppColors.dashed,
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FilledButton.icon(
                        key: const Key('qrPick'),
                        onPressed: _busy ? null : () => _pick(b),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(has ? l10n.changeQr : l10n.pickQrImage),
                      ),
                      if (has) ...[
                        const SizedBox(width: 10),
                        TextButton.icon(
                          key: const Key('qrRemove'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.red,
                          ),
                          onPressed: () => _remove(b),
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: Text(l10n.removeQr),
                        ),
                      ],
                    ],
                  ),
                ),
                LabeledField(
                  fieldKey: const Key('qrNote'),
                  label: l10n.qrLabel,
                  controller: _note,
                  maxLength: 40,
                  onChanged: (_) => unawaited(_saveNote(b)),
                ),
              ],
            ),
    );
  }
}
