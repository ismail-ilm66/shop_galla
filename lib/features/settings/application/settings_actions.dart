import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as im;
import 'package:image_picker/image_picker.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/app_config.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/photos/photo_store.dart';
import '../../../core/share/share_service.dart';
import '../../../data/db/app_database.dart';

/// Rate Galla: the Play Store page (brief §13).
Future<void> rateGalla() async {
  try {
    await InAppReview.instance.openStoreListing();
  } on Object {
    await launchUrl(
      Uri.parse(AppConfig.storeLink),
      mode: LaunchMode.externalApplication,
    );
  }
}

/// Share Galla with a shopkeeper: the store link, on WhatsApp when it is
/// there, else the share sheet.
Future<void> shareGalla(WidgetRef ref, AppLocalizations l10n) => ref
    .read(shareServiceProvider)
    .textToWhatsApp(text: l10n.shareGallaText(AppConfig.storeLink));

/// Send feedback: the email app (when an address is set) or the share
/// sheet, with the app and phone details under the message.
Future<void> sendFeedback(
  AppLocalizations l10n,
  String message, {
  String? version,
}) async {
  final body = [
    message.trim(),
    '',
    '—',
    'Galla ${version ?? ''}'.trim(),
    '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
  ].join('\n');
  if (AppConfig.feedbackEmail.isNotEmpty) {
    final ok = await launchUrl(
      Uri(
        scheme: 'mailto',
        path: AppConfig.feedbackEmail,
        query: _query({'subject': l10n.feedbackSubject, 'body': body}),
      ),
      mode: LaunchMode.externalApplication,
    );
    if (ok) return;
  }
  await SharePlus.instance.share(
    ShareParams(text: body, subject: l10n.feedbackSubject),
  );
}

// mailto wants %20, not '+', between words.
String _query(Map<String, String> q) =>
    q.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');

/// Picks the payment QR from the gallery (null when cancelled).
typedef QrPicker = Future<Uint8List?> Function();

final qrPickerProvider = Provider<QrPicker>(
  (ref) => () async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery);
    return x?.readAsBytes();
  },
);

/// Saves the payment QR next to the photos, by a relative path so a
/// restored backup finds it; a new name each time so the picture shown is
/// never an old cached one. Returns the relative path.
Future<String?> storePaymentQr(
  PhotoStore photos,
  Uint8List bytes, {
  String? old,
  DateTime? now,
}) async {
  final jpg = await Isolate.run(() => _qrJpeg(bytes));
  if (jpg == null) return null;
  final rel = p.join(
    'brand',
    'payment_qr_${(now ?? DateTime.now()).millisecondsSinceEpoch}.jpg',
  );
  final f = await photos.file(rel);
  await f.parent.create(recursive: true);
  await f.writeAsBytes(jpg, flush: true);
  if (old != null && old != rel) await removePaymentQr(photos, old);
  return rel;
}

Future<void> removePaymentQr(PhotoStore photos, String rel) async {
  if (p.isAbsolute(rel)) return;
  final f = await photos.file(rel);
  if (f.existsSync()) await f.delete();
}

/// At most 1000 px: still sharp enough to scan from a slip.
Uint8List? _qrJpeg(Uint8List bytes) {
  final img = im.decodeImage(bytes);
  if (img == null) return null;
  final small = img.width > 1000 || img.height > 1000
      ? im.copyResize(
          img,
          width: img.width >= img.height ? 1000 : null,
          height: img.height > img.width ? 1000 : null,
        )
      : img;
  return im.encodeJpg(small, quality: 92);
}

/// Delete all data: every row and every photo on this phone (brief §13).
/// The settings go too, so the app starts again at onboarding.
Future<void> wipeEverything(AppDatabase db, PhotoStore photos) async {
  await db.wipeAll();
  final root = await photos.root;
  for (final dir in ['photos', 'brand']) {
    final d = Directory(p.join(root.path, dir));
    if (d.existsSync()) await d.delete(recursive: true);
  }
}

/// Riverpod handle for screens.
final wipeEverythingProvider = Provider<Future<void> Function()>(
  (ref) =>
      () => wipeEverything(
        ref.read(databaseProvider),
        ref.read(photoStoreProvider),
      ),
);
