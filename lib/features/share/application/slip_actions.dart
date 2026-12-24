import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatters.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/share/offscreen.dart';
import '../../../core/share/share_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../presentation/slip_card.dart';
import 'slip_data.dart';

/// What one share can go to (brief §7.1 #16).
enum SlipTarget { whatsapp, otherApps, saveImage, pdf, sms }

/// Builds the slip only when it is asked for (brief §7.12) and hands it
/// on. Returns false when WhatsApp was not reachable and the share sheet
/// was used instead.
Future<bool> shareSlip(
  BuildContext context,
  WidgetRef ref,
  int entryId,
  SlipTarget target,
) async {
  final l10n = context.l10n;
  final fmt = ref.read(moneyFormatProvider);
  final share = ref.read(shareServiceProvider);
  final view = View.of(context);
  final data = await SlipData.load(ref.read(databaseProvider), entryId);
  final text = slipSmsText(l10n, fmt.format, data);
  final base = 'Galla-${data.number}';

  if (target == SlipTarget.sms) {
    await share.sms(e164: data.party.phone, text: text);
    return true;
  }
  // Opaque paper around the rounded card: some viewers show transparent
  // corners as black.
  final image = await renderOffscreen(
    ColoredBox(
      color: AppColors.background,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: SlipCard(data: data, l10n: l10n, fmt: fmt),
      ),
    ),
    view: view,
    width: 388,
  );
  try {
    switch (target) {
      case SlipTarget.pdf:
        final bytes = await imageToPdf(image);
        final path = await share.writeFile('$base.pdf', bytes);
        await share.toOtherApps(path: path, mime: 'application/pdf');
        return true;
      case SlipTarget.saveImage:
        final bytes = await pngBytes(image);
        return share.save(name: '$base.png', bytes: bytes);
      case SlipTarget.otherApps:
        final path = await share.writeFile('$base.png', await pngBytes(image));
        await share.toOtherApps(path: path, mime: 'image/png', text: text);
        return true;
      case SlipTarget.whatsapp:
        final path = await share.writeFile('$base.png', await pngBytes(image));
        return share.toWhatsApp(
          path: path,
          mime: 'image/png',
          e164: data.party.phone,
          text: text,
        );
      case SlipTarget.sms:
        return true;
    }
  } finally {
    image.dispose();
  }
}

/// "Ali General Store: You gave Rs 1,200. Balance: Rs 3,450."
String slipSmsText(
  AppLocalizations l10n,
  String Function(int) money,
  SlipData data,
) {
  final what = switch (data.entry.kind) {
    EntryKind.gave => l10n.youGave,
    EntryKind.got => l10n.youGot,
    EntryKind.bought => l10n.boughtMaal,
    EntryKind.paid => l10n.paid,
    _ => l10n.openingBalance,
  };
  return l10n.slipText(
    data.business.name,
    what,
    money(data.entry.amount),
    money(data.after.abs()),
  );
}
