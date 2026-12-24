import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/camera/camera_pane.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/toast.dart';
import '../data/bill_parser.dart' show OcrLine;
import '../data/bill_reader.dart';
import '../data/code_reader.dart';
import '../data/label_parser.dart';
import 'scan_chrome.dart';

/// What the product camera found.
class ProductScan {
  const ProductScan({this.barcode, this.label});

  final String? barcode;
  final ParsedLabel? label;
}

/// Scan product label (brief §7.13 #39, canvas ScanProduct): Label +
/// barcode or Barcode only. Barcodes are looked for in the live picture
/// (at most 3 frames a second) and the stream stops at the first one; in
/// Barcode mode that closes the screen. The label is read once, from the
/// still, when the shutter is pressed.
class ScanProductScreen extends ConsumerStatefulWidget {
  const ScanProductScreen({super.key, this.barcodeOnly = false});

  final bool barcodeOnly;

  @override
  ConsumerState<ScanProductScreen> createState() => _ScanProductScreenState();
}

class _ScanProductScreenState extends ConsumerState<ScanProductScreen> {
  final _camera = GlobalKey<CameraPaneState>();
  late final CodeReader _reader;
  late bool _barcodeOnly = widget.barcodeOnly;
  String? _code;
  String? _still;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _reader = ref.read(codeReaderProvider)();
  }

  @override
  void dispose() {
    unawaited(_reader.close());
    super.dispose();
  }

  Future<void> _frame(CameraImage image, CameraDescription camera) async {
    if (_code != null || _busy) return;
    final code = await _reader.fromFrame(image, camera);
    if (code == null || !mounted || _code != null) return;
    _found(code);
  }

  void _found(String code) {
    unawaited(HapticFeedback.mediumImpact());
    unawaited(_camera.currentState?.stopFrames());
    setState(() => _code = code);
    if (_barcodeOnly) Navigator.of(context).pop(ProductScan(barcode: code));
  }

  Future<void> _shoot() async {
    if (_busy) return;
    unawaited(HapticFeedback.mediumImpact());
    final shot = await _camera.currentState?.takePicture();
    if (shot == null || !mounted) return;
    await _readStill(shot.path, temp: true);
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
    await _readStill(picked.path, temp: false);
  }

  /// Barcode (if not seen yet) and label from one still photo.
  Future<void> _readStill(String path, {required bool temp}) async {
    setState(() {
      _still = path;
      _busy = true;
    });
    final textReader = ref.read(textReaderProvider);
    var code = _code;
    ParsedLabel? label;
    // Barcode and label side by side, the label within the time limit.
    final codeRead = code != null ? Future.value(code) : _reader.fromFile(path);
    try {
      if (!_barcodeOnly) {
        final lines = await textReader(path).timeout(readLimit);
        final l = await _parse(lines);
        label = l.isEmpty ? null : l;
      }
    } on Object {
      // Too slow or unreadable: the shopkeeper types the rest.
    }
    code = await codeRead;
    if (temp) {
      try {
        await File(path).delete();
      } on FileSystemException {
        // The camera's cache file is gone already.
      }
    }
    if (!mounted) return;
    if (_barcodeOnly && code == null) {
      showToast(context, context.l10n.noBarcodeFound);
      setState(() {
        _still = null;
        _busy = false;
      });
      return;
    }
    Navigator.of(context).pop(ProductScan(barcode: code, label: label));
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
    final code = _code;
    final hint = code != null
        ? l10n.barcodeFoundTakeLabel
        : _barcodeOnly
        ? l10n.pointAtBarcode
        : l10n.fitLabelHint;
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
                                key: const Key('scanLabelMode'),
                                label: l10n.labelAndBarcode,
                                selected: !_barcodeOnly,
                                onTap: () =>
                                    setState(() => _barcodeOnly = false),
                              ),
                              const SizedBox(width: 4),
                              ScanSegment(
                                key: const Key('scanBarcodeMode'),
                                label: l10n.barcode,
                                selected: _barcodeOnly,
                                onTap: () {
                                  setState(() => _barcodeOnly = true);
                                  if (code != null) _found(code);
                                },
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
                                  onFrame: _frame,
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
                    color: code != null ? AppColors.green : scanGlass,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (code != null) ...[
                          const Icon(
                            Icons.check_circle_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            hint,
                            key: const Key('scanProductHint'),
                            style: TextStyle(
                              color: code != null
                                  ? Colors.white
                                  : const Color(0xFFD3D7EA),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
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
                      onTap: () =>
                          Navigator.of(context).pop(ProductScan(barcode: code)),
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

/// Parses in an isolate; top level so the closure carries only the lines.
Future<ParsedLabel> _parse(List<OcrLine> lines) =>
    Isolate.run(() => parseLabel(lines));
