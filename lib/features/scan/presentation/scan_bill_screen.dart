import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/providers.dart';
import '../../../core/camera/camera_pane.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/photos/photo_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/toast.dart';
import 'scan_chrome.dart';

/// What the camera brought back.
class ScanResult {
  const ScanResult({this.photo, required this.supplier});

  /// Null when the user chose "Type it instead".
  final StoredPhoto? photo;

  /// Supplier bill (true) or customer bill.
  final bool supplier;
}

/// Scan bill (brief §7.3 #11, canvas ScanBill): Supplier / Customer bill,
/// flash, gallery, shutter, type-instead. The camera opens on this screen
/// only and is released when it closes. The photo shows at once while it
/// is saved small in the background; the screen then closes with it.
class ScanBillScreen extends ConsumerStatefulWidget {
  const ScanBillScreen({
    super.key,
    this.supplier = true,
    this.fixedKind = false,
  });

  final bool supplier;

  /// Hide the Supplier / Customer switch (the party is already known).
  final bool fixedKind;

  @override
  ConsumerState<ScanBillScreen> createState() => _ScanBillScreenState();
}

class _ScanBillScreenState extends ConsumerState<ScanBillScreen> {
  final _camera = GlobalKey<CameraPaneState>();
  late bool _supplier = widget.supplier;
  String? _still;
  bool _busy = false;

  Future<void> _keep(String path, {required bool temp}) async {
    setState(() {
      _still = path;
      _busy = true;
    });
    final photo = await ref.read(photoStoreProvider).saveFile(path);
    if (temp) {
      try {
        await File(path).delete();
      } on FileSystemException {
        // The camera's cache file is gone already.
      }
    }
    if (!mounted) return;
    if (photo == null) {
      showToast(context, context.l10n.photoNotRead);
      setState(() {
        _still = null;
        _busy = false;
      });
      return;
    }
    Navigator.of(context).pop(ScanResult(photo: photo, supplier: _supplier));
  }

  Future<void> _shoot() async {
    if (_busy) return;
    unawaited(HapticFeedback.mediumImpact());
    final shot = await _camera.currentState?.takePicture();
    if (shot == null || !mounted) return;
    await _keep(shot.path, temp: true);
  }

  Future<void> _gallery() async {
    if (_busy) return;
    final XFile? picked;
    try {
      picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    } on PlatformException {
      return;
    }
    if (picked == null || !mounted) return;
    await _keep(picked.path, temp: false);
  }

  Future<void> _flash() async {
    final cam = _camera.currentState;
    if (cam == null) return;
    await cam.setTorch(!cam.torch);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final still = _still;
    final torch = _camera.currentState?.torch ?? false;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: scanInk,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                child: Row(
                  children: [
                    ScanRoundButton(
                      key: const Key('scanClose'),
                      icon: Icons.close_rounded,
                      tooltip: l10n.close,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    if (!widget.fixedKind)
                      Flexible(
                        flex: 20,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: scanGlass,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ScanSegment(
                                  key: const Key('scanSupplier'),
                                  label: l10n.supplierBill,
                                  selected: _supplier,
                                  onTap: () => setState(() => _supplier = true),
                                ),
                                const SizedBox(width: 4),
                                ScanSegment(
                                  key: const Key('scanCustomer'),
                                  label: l10n.customerBill,
                                  selected: !_supplier,
                                  onTap: () =>
                                      setState(() => _supplier = false),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    const Spacer(),
                    ScanRoundButton(
                      key: const Key('scanFlash'),
                      icon: torch
                          ? Icons.flash_on_rounded
                          : Icons.flash_off_rounded,
                      tooltip: l10n.flash,
                      onTap: _flash,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned.fill(
                        left: 18,
                        right: 18,
                        top: 18,
                        bottom: 18,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: still != null
                              ? Image.file(
                                  File(still),
                                  key: const Key('scanStill'),
                                  fit: BoxFit.cover,
                                )
                              : CameraPane(
                                  key: _camera,
                                  onTrouble: (_) => setState(() {}),
                                  troubleBuilder: (context, t) => ScanTrouble(
                                    trouble: t,
                                    onRetry: () =>
                                        _camera.currentState?.retry(),
                                  ),
                                ),
                        ),
                      ),
                      const IgnorePointer(child: ScanCorners()),
                      if (_busy)
                        const Center(
                          child: CircularProgressIndicator(color: scanSaffron),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scanGlass,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Text(
                      l10n.fitBillHint,
                      style: const TextStyle(
                        color: Color(0xFFD3D7EA),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(30, 20, 30, 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ScanRoundButton(
                      key: const Key('scanGallery'),
                      icon: Icons.photo_library_outlined,
                      tooltip: l10n.pickFromGallery,
                      size: 52,
                      onTap: _gallery,
                    ),
                    Semantics(
                      button: true,
                      label: l10n.takePhoto,
                      child: GestureDetector(
                        key: const Key('scanShutter'),
                        onTap: _shoot,
                        child: Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 4),
                          ),
                          alignment: Alignment.center,
                          child: Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _busy ? AppColors.muted : scanSaffron,
                            ),
                          ),
                        ),
                      ),
                    ),
                    ScanRoundButton(
                      key: const Key('scanType'),
                      icon: Icons.keyboard_outlined,
                      tooltip: l10n.typeInstead,
                      size: 52,
                      onTap: () => Navigator.of(
                        context,
                      ).pop(ScanResult(supplier: _supplier)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
