import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../platform/whatsapp.dart';

/// Getting slips and statements out of the app (brief §10): WhatsApp
/// straight to one chat, the share sheet, saving a copy, SMS text.
class ShareService {
  static const _channel = MethodChannel('galla/share');

  /// Writes [bytes] to the cache folder the FileProvider exposes.
  Future<String> writeFile(String name, Uint8List bytes) async {
    final dir = Directory(
      p.join((await getTemporaryDirectory()).path, 'share'),
    );
    await dir.create(recursive: true);
    final file = File(p.join(dir.path, name));
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  /// Sends the file into the chat of [e164] on WhatsApp (or Business).
  /// Falls back to the share sheet when WhatsApp is missing or refuses.
  /// Returns true when it went to WhatsApp directly.
  Future<bool> toWhatsApp({
    required String path,
    required String mime,
    String? e164,
    String? text,
  }) async {
    var ok = false;
    try {
      ok =
          await _channel.invokeMethod<bool>('whatsapp', {
            'path': path,
            'mime': mime,
            'phone': e164,
            'text': text,
          }) ??
          false;
    } on MissingPluginException {
      ok = false;
    } on PlatformException {
      ok = false;
    }
    if (!ok) await toOtherApps(path: path, mime: mime, text: text);
    return ok;
  }

  Future<void> toOtherApps({
    required String path,
    required String mime,
    String? text,
  }) => SharePlus.instance.share(
    ShareParams(
      files: [XFile(path, mimeType: mime)],
      text: text,
    ),
  );

  /// Text only: the party's WhatsApp chat with [text] typed in, or the
  /// share sheet when there is no number or WhatsApp is missing. True
  /// when it went to WhatsApp.
  Future<bool> textToWhatsApp({String? e164, required String text}) async {
    if (e164 != null && await openWhatsAppChat(e164, text: text)) return true;
    await SharePlus.instance.share(ShareParams(text: text));
    return false;
  }

  /// The system "save as" screen; false when cancelled.
  Future<bool> save({required String name, required Uint8List bytes}) async =>
      await FilePicker.saveFile(fileName: name, bytes: bytes) != null;

  /// Opens the SMS app with [text] filled in (no SMS permission).
  Future<bool> sms({String? e164, required String text}) => launchUrl(
    Uri(scheme: 'sms', path: e164 ?? '', queryParameters: {'body': text}),
    mode: LaunchMode.externalApplication,
  );
}

final shareServiceProvider = Provider<ShareService>((ref) => ShareService());
