import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:pdf/pdf.dart';

/// Lays out and paints [widget] outside the app's tree, [width] logical
/// pixels wide and as tall as it needs, at [scale] × (adapted from
/// Kharcha's image PDF). The widget must be ready on the first frame:
/// decode images beforehand.
Future<ui.Image> renderOffscreen(
  Widget widget, {
  required ui.FlutterView view,
  double width = 360,
  double scale = 3,
}) async {
  final boundary = RenderRepaintBoundary();
  final renderView = RenderView(
    view: view,
    child: RenderPositionedBox(
      alignment: Alignment.topLeft,
      widthFactor: 1,
      heightFactor: 1,
      child: boundary,
    ),
    configuration: ViewConfiguration(
      logicalConstraints: BoxConstraints(
        minWidth: width,
        maxWidth: width,
        maxHeight: 4000,
      ),
      physicalConstraints: BoxConstraints(
        minWidth: width * scale,
        maxWidth: width * scale,
        maxHeight: 4000 * scale,
      ),
      devicePixelRatio: scale,
    ),
  );
  final pipeline = PipelineOwner()..rootNode = renderView;
  renderView.prepareInitialFrame();
  final buildOwner = BuildOwner(focusManager: FocusManager());
  final root = RenderObjectToWidgetAdapter<RenderBox>(
    container: boundary,
    child: widget,
  ).attachToRenderTree(buildOwner);
  try {
    buildOwner
      ..buildScope(root)
      ..finalizeTree();
    pipeline
      ..flushLayout()
      ..flushCompositingBits()
      ..flushPaint();
    return await boundary.toImage(pixelRatio: scale);
  } finally {
    buildOwner.focusManager.dispose();
  }
}

/// PNG bytes of [image] (encoded off the UI thread by the engine).
Future<Uint8List> pngBytes(ui.Image image) async {
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

/// A one-page PDF the size of [image] ([scale] pixels per point). Packing
/// and compressing the pixels runs in an isolate.
Future<Uint8List> imageToPdf(ui.Image image, {double scale = 3}) async {
  final rgba = (await image.toByteData(
    format: ui.ImageByteFormat.rawRgba,
  ))!.buffer.asUint8List();
  final w = image.width;
  final h = image.height;
  return Isolate.run(() => _pdf(rgba, w, h, scale));
}

Future<Uint8List> _pdf(Uint8List rgba, int w, int h, double scale) {
  final rgb = Uint8List(w * h * 3);
  for (var i = 0, j = 0; i < rgba.length; i += 4, j += 3) {
    rgb[j] = rgba[i];
    rgb[j + 1] = rgba[i + 1];
    rgb[j + 2] = rgba[i + 2];
  }
  final doc = PdfDocument();
  // Registers itself with the document.
  PdfInfo(doc, creator: 'Galla', producer: 'Galla');
  final format = PdfPageFormat(w / scale, h / scale);
  final page = PdfPage(doc, pageFormat: format);
  page.getGraphics().drawImage(
    PdfImage(doc, image: rgb, width: w, height: h, alpha: false),
    0,
    0,
    format.width,
    format.height,
  );
  return doc.save();
}

/// A4 in PDF points; statement pages are laid out at this logical size.
const Size a4 = Size(595.28, 841.89);

/// Paints each of [pages] at A4 (Flutter's own text engine, so Urdu,
/// Hindi and Bengali shape as in the app) and packs them as one PDF in an
/// isolate (adapted from Kharcha's image PDF). Pages must paint their
/// own background and be ready on the first frame.
Future<Uint8List> pagesToPdf(
  List<Widget> pages, {
  required ui.FlutterView view,
  double scale = 2,
  String? title,
}) async {
  final rendered = <(int, int, Uint8List)>[];
  for (final page in pages) {
    final image = await renderOffscreen(
      SizedBox.fromSize(size: a4, child: page),
      view: view,
      width: a4.width,
      scale: scale,
    );
    final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    rendered.add((image.width, image.height, rgba!.buffer.asUint8List()));
    image.dispose();
  }
  return Isolate.run(() => _pages(rendered, title));
}

Future<Uint8List> _pages(List<(int, int, Uint8List)> pages, String? title) {
  final doc = PdfDocument();
  // Registers itself with the document.
  PdfInfo(doc, title: title, creator: 'Galla', producer: 'Galla');
  for (final (w, h, rgba) in pages) {
    final rgb = Uint8List(w * h * 3);
    for (var i = 0, j = 0; i < rgba.length; i += 4, j += 3) {
      rgb[j] = rgba[i];
      rgb[j + 1] = rgba[i + 1];
      rgb[j + 2] = rgba[i + 2];
    }
    final page = PdfPage(doc, pageFormat: PdfPageFormat.a4);
    page.getGraphics().drawImage(
      PdfImage(doc, image: rgb, width: w, height: h, alpha: false),
      0,
      0,
      PdfPageFormat.a4.width,
      PdfPageFormat.a4.height,
    );
  }
  return doc.save();
}
