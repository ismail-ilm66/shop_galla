import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import 'frame_throttle.dart';

/// Why there is no preview.
enum CameraTrouble { denied, missing, failed }

/// The camera, by the brief's rules (§4.2): opened only when this is shown,
/// `ResolutionPreset.high` (never max), no audio, closed on pop and when
/// the app goes to the background, reopened on return. With [onFrame] the
/// stream is read at most 3 frames a second and frames are dropped while
/// one is being handled.
class CameraPane extends StatefulWidget {
  const CameraPane({
    super.key,
    this.onFrame,
    this.onTrouble,
    this.troubleBuilder,
  });

  /// Live frames (barcodes); return when done with the frame.
  final Future<void> Function(CameraImage image, CameraDescription camera)?
  onFrame;

  final ValueChanged<CameraTrouble>? onTrouble;

  /// Shown instead of the preview when the camera cannot open.
  final Widget Function(BuildContext context, CameraTrouble trouble)?
  troubleBuilder;

  /// Lists cameras; tests replace it.
  @visibleForTesting
  static Future<List<CameraDescription>> Function() cameras = availableCameras;

  @override
  State<CameraPane> createState() => CameraPaneState();
}

class CameraPaneState extends State<CameraPane> with WidgetsBindingObserver {
  CameraController? _controller;
  CameraTrouble? _trouble;
  bool _torch = false;
  bool _opening = false;
  bool _streaming = false;
  final _throttle = FrameThrottle();

  bool get ready => _controller?.value.isInitialized ?? false;
  bool get torch => _torch;
  CameraTrouble? get trouble => _trouble;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_open());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_close());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.inactive ||
          AppLifecycleState.paused ||
          AppLifecycleState.hidden:
        unawaited(_close());
      case AppLifecycleState.resumed:
        if (_controller == null) unawaited(_open());
      case AppLifecycleState.detached:
        break;
    }
  }

  /// Tries again (e.g. after the permission was refused once).
  Future<void> retry() => _open();

  Future<void> _open() async {
    if (_opening || _controller != null) return;
    _opening = true;
    try {
      final List<CameraDescription> all;
      try {
        all = await CameraPane.cameras();
      } on Object {
        _fail(CameraTrouble.missing);
        return;
      }
      if (all.isEmpty) {
        _fail(CameraTrouble.missing);
        return;
      }
      final back = all.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => all.first,
      );
      final c = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: widget.onFrame == null
            ? null
            : (Platform.isAndroid
                  ? ImageFormatGroup.nv21
                  : ImageFormatGroup.bgra8888),
      );
      try {
        await c.initialize();
      } on CameraException catch (e) {
        await c.dispose();
        _fail(
          e.code.contains('Denied') || e.code.contains('denied')
              ? CameraTrouble.denied
              : CameraTrouble.failed,
        );
        return;
      }
      if (!mounted) {
        await c.dispose();
        return;
      }
      _controller = c;
      _trouble = null;
      try {
        await c.setFlashMode(_torch ? FlashMode.torch : FlashMode.off);
      } on CameraException {
        _torch = false;
      }
      setState(() {});
      await _startStream();
    } finally {
      _opening = false;
    }
  }

  void _fail(CameraTrouble t) {
    if (!mounted) return;
    setState(() => _trouble = t);
    widget.onTrouble?.call(t);
  }

  Future<void> _startStream() async {
    final c = _controller;
    final onFrame = widget.onFrame;
    if (c == null || onFrame == null || _streaming) return;
    _streaming = true;
    await c.startImageStream(
      (image) => _throttle.run(() => onFrame(image, c.description)),
    );
  }

  /// Stops reading frames (a code was found).
  Future<void> stopFrames() async {
    final c = _controller;
    if (c == null || !_streaming) return;
    _streaming = false;
    try {
      await c.stopImageStream();
    } on CameraException {
      // Already stopped.
    }
  }

  Future<void> _close() async {
    final c = _controller;
    if (c == null) return;
    _controller = null;
    _streaming = false;
    if (mounted) setState(() {});
    await c.dispose();
  }

  /// Turns the light on or off; false when this camera has none.
  Future<bool> setTorch(bool on) async {
    final c = _controller;
    if (c == null) return false;
    try {
      await c.setFlashMode(on ? FlashMode.torch : FlashMode.off);
      setState(() => _torch = on);
      return true;
    } on CameraException {
      return false;
    }
  }

  /// A still photo; null when the camera is not ready.
  Future<XFile?> takePicture() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized || c.value.isTakingPicture) {
      return null;
    }
    await stopFrames();
    try {
      return await c.takePicture();
    } on CameraException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    if (c != null && c.value.isInitialized) {
      final size = c.value.previewSize;
      return ClipRect(
        child: SizedBox.expand(
          child: size == null
              ? CameraPreview(c)
              : FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    // previewSize is landscape; the phone is held upright.
                    width: size.height,
                    height: size.width,
                    child: CameraPreview(c),
                  ),
                ),
        ),
      );
    }
    final t = _trouble;
    if (t != null && widget.troubleBuilder != null) {
      return widget.troubleBuilder!(context, t);
    }
    return const ColoredBox(color: Colors.black, child: SizedBox.expand());
  }
}
