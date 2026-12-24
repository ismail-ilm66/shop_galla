import 'dart:async';
import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'bill_parser.dart';

/// Text with positions from a photo; tests replace it.
typedef TextReader = Future<List<OcrLine>> Function(String path);

final textReaderProvider = Provider<TextReader>((ref) => readWithMlKit);

/// ML Kit on-device text recognition (Latin), run once on the still
/// (brief §4.2 #5).
Future<List<OcrLine>> readWithMlKit(String path) async {
  final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  try {
    final text = await recognizer.processImage(InputImage.fromFilePath(path));
    return [
      for (final b in text.blocks)
        for (final l in b.lines)
          OcrLine(
            l.text,
            l.boundingBox.left,
            l.boundingBox.top,
            l.boundingBox.right,
            l.boundingBox.bottom,
          ),
    ];
  } finally {
    await recognizer.close();
  }
}

/// How long reading may take before the Handwritten bill screen opens
/// instead (brief §4.2 #6).
const readLimit = Duration(milliseconds: 3500);

/// Reads and parses the bill (parsing in an isolate). Null when it could
/// not be read with confidence or took too long.
Future<ParsedBill?> readBill(
  TextReader read,
  String path, {
  String? ownShop,
  Duration limit = readLimit,
}) async {
  try {
    final bill = await () async {
      final lines = await read(path);
      return Isolate.run(() => parseBill(lines, ownShop: ownShop));
    }().timeout(limit);
    return bill.confident ? bill : null;
  } on Object {
    return null;
  }
}
