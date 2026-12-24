import 'dart:io';
import 'dart:ui' show Size;

import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';

/// Reads product barcodes from live frames or a photo. One per screen;
/// [close] when the screen goes.
abstract class CodeReader {
  Future<String?> fromFrame(CameraImage image, CameraDescription camera);
  Future<String?> fromFile(String path);
  Future<void> close();
}

/// Makes a reader; tests replace it.
final codeReaderProvider = Provider<CodeReader Function()>(
  (ref) => MlKitCodeReader.new,
);

/// ML Kit barcode scanning limited to the codes on shop goods (brief §4.2
/// #7): EAN-13, EAN-8, UPC-A / E, Code-128 and QR.
class MlKitCodeReader implements CodeReader {
  final _scanner = BarcodeScanner(
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upca,
      BarcodeFormat.upce,
      BarcodeFormat.code128,
      BarcodeFormat.qrCode,
    ],
  );

  @override
  Future<String?> fromFrame(CameraImage image, CameraDescription camera) {
    final input = _input(image, camera);
    return input == null ? Future.value() : _read(input);
  }

  @override
  Future<String?> fromFile(String path) => _read(InputImage.fromFilePath(path));

  Future<String?> _read(InputImage input) async {
    try {
      final codes = await _scanner.processImage(input);
      for (final c in codes) {
        final v = c.rawValue?.trim();
        if (v != null && v.isNotEmpty) return v;
      }
    } on Object {
      // A frame that could not be read: wait for the next one.
    }
    return null;
  }

  /// One-plane NV21 (Android) or BGRA (iOS) frames, as the stream gives
  /// them when the pane asks for those formats.
  InputImage? _input(CameraImage image, CameraDescription camera) {
    final rotation = InputImageRotationValue.fromRawValue(
      Platform.isAndroid ? camera.sensorOrientation : 0,
    );
    final format = InputImageFormatValue.fromRawValue(image.format.raw as int);
    if (rotation == null || format == null || image.planes.length != 1) {
      return null;
    }
    final plane = image.planes.first;
    return InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
  }

  @override
  Future<void> close() => _scanner.close();
}
