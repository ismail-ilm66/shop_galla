import 'dart:typed_data';

import 'package:shop_galla/core/share/share_service.dart';

/// Records what would leave the app.
class FakeShare extends ShareService {
  final sent = <(String, String, String?, String?)>[];
  final files = <String, Uint8List>{};
  bool whatsappInstalled = true;

  @override
  Future<String> writeFile(String name, Uint8List bytes) async {
    files[name] = bytes;
    return '/tmp/$name';
  }

  @override
  Future<bool> toWhatsApp({
    required String path,
    required String mime,
    String? e164,
    String? text,
  }) async {
    sent.add(('whatsapp', path, e164, text));
    return whatsappInstalled;
  }

  @override
  Future<void> toOtherApps({
    required String path,
    required String mime,
    String? text,
  }) async => sent.add(('other', path, null, text));

  @override
  Future<bool> sms({String? e164, required String text}) async {
    sent.add(('sms', '', e164, text));
    return true;
  }

  @override
  Future<bool> textToWhatsApp({String? e164, required String text}) async {
    sent.add(('whatsappText', '', e164, text));
    return whatsappInstalled;
  }
}
