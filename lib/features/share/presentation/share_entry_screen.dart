import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatters.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/toast.dart';
import '../application/slip_actions.dart';
import '../application/slip_data.dart';
import 'slip_card.dart';

final _slipProvider = FutureProvider.autoDispose.family<SlipData, int>(
  (ref, id) => SlipData.load(ref.watch(databaseProvider), id),
);

/// Share one entry (brief §7.1 #16): the slip, "WhatsApp [name]
/// directly", Other apps / Save image / PDF / SMS text.
class ShareEntryScreen extends ConsumerStatefulWidget {
  const ShareEntryScreen({super.key, required this.entryId});

  final int entryId;

  @override
  ConsumerState<ShareEntryScreen> createState() => _ShareEntryScreenState();
}

class _ShareEntryScreenState extends ConsumerState<ShareEntryScreen> {
  bool _busy = false;

  Future<void> _go(SlipTarget target) async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = context.l10n;
    try {
      final ok = await shareSlip(context, ref, widget.entryId, target);
      if (!mounted) return;
      if (target == SlipTarget.whatsapp && !ok) {
        showToast(context, l10n.sentToOtherApps);
      } else if (target == SlipTarget.saveImage && ok) {
        showToast(context, l10n.savedCopy);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final slip = ref.watch(_slipProvider(widget.entryId)).value;
    final name = slip?.party.name.split(RegExp(r'\s+')).first ?? '';
    final hasPhone = slip?.party.phone != null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.shareThisEntry)),
      body: slip == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: SlipCard(data: slip, l10n: l10n, fmt: fmt),
                  ),
                ),
                const SizedBox(height: 18),
                Material(
                  color: AppColors.green,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    key: const Key('shareWhatsApp'),
                    borderRadius: BorderRadius.circular(18),
                    onTap: _busy ? null : () => _go(SlipTarget.whatsapp),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: _busy
                                ? const Padding(
                                    padding: EdgeInsets.all(11),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.4,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.chat_rounded,
                                    color: Colors.white,
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.whatsappDirect(name),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  hasPhone
                                      ? l10n.whatsappDirectSub(name)
                                      : l10n.whatsappNoPhoneSub,
                                  style: const TextStyle(
                                    color: Color(0xFFD8F3E6),
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final (key, icon, label, target) in [
                      (
                        'shareOther',
                        Icons.ios_share_rounded,
                        l10n.otherApps,
                        SlipTarget.otherApps,
                      ),
                      (
                        'shareSave',
                        Icons.download_rounded,
                        l10n.saveImage,
                        SlipTarget.saveImage,
                      ),
                      (
                        'sharePdf',
                        Icons.picture_as_pdf_outlined,
                        l10n.pdf,
                        SlipTarget.pdf,
                      ),
                      (
                        'shareSms',
                        Icons.sms_outlined,
                        l10n.smsText,
                        SlipTarget.sms,
                      ),
                    ])
                      Expanded(
                        child: InkWell(
                          key: Key(key),
                          borderRadius: BorderRadius.circular(14),
                          onTap: _busy ? null : () => _go(target),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Column(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: AppColors.fieldBorder,
                                    ),
                                  ),
                                  child: Icon(icon, color: AppColors.indigo),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}
