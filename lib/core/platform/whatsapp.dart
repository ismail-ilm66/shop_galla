import 'package:url_launcher/url_launcher.dart';

import '../region/phone.dart';

/// Opens a WhatsApp chat with [e164], optionally with [text] typed in.
/// Returns false when WhatsApp could not be opened. (The native `jid`
/// intent with share-sheet fallback arrives with sharing, brief §7.5.)
Future<bool> openWhatsAppChat(String e164, {String? text}) async {
  final uri = Uri.https('wa.me', '/${Phone.waDigits(e164)}', {
    if (text != null && text.isNotEmpty) 'text': text,
  });
  try {
    return await launchUrl(uri, mode: LaunchMode.externalNonBrowserApplication);
  } on Object {
    return false;
  }
}
