import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/share/share_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/toast.dart';
import '../../accounts/application/accounts_providers.dart';
import '../../parties/application/party_providers.dart';
import '../../parties/presentation/ledger_screen.dart' show pickDueDate;
import '../../statement/application/statement_data.dart';
import '../../statement/application/statement_pdf.dart';
import '../application/alert_sync.dart';
import '../application/reminder_text.dart';

final _collectProvider = StreamProvider.autoDispose.family<Reminder?, int>(
  (ref, partyId) => ref
      .watch(reminderRepositoryProvider)
      .watchPartyReminder(partyId, ReminderType.collect),
);

/// Payment reminder (brief §7.1 #4): WhatsApp-style message preview, due
/// date, weekly "remind me to collect", attach the last 30 days as a PDF
/// statement, SMS / Send on WhatsApp.
class PaymentReminderScreen extends ConsumerStatefulWidget {
  const PaymentReminderScreen({super.key, required this.partyId});

  final int partyId;

  @override
  ConsumerState<PaymentReminderScreen> createState() =>
      _PaymentReminderScreenState();
}

class _PaymentReminderScreenState extends ConsumerState<PaymentReminderScreen> {
  bool _attach = true;
  bool _busy = false;

  ReminderMessage _message(Party p, {required bool attached}) {
    final fmt = ref.read(moneyFormatProvider);
    final shop = ref.read(currentBusinessProvider).value?.name ?? '';
    final accounts = ref.read(accountsProvider).value ?? const <Account>[];
    return ReminderMessage(
      l10n: context.l10n,
      name: p.name,
      shop: shop,
      amount: fmt.format(p.balance > 0 ? p.balance : 0),
      due: p.dueDate,
      payTo: [
        for (final a in accounts)
          if (a.showOnSlips)
            a.last4 == null ? a.name : '${a.name} ****${a.last4}',
      ],
      attached: attached,
    );
  }

  Future<void> _sms(Party p) async {
    await ref
        .read(shareServiceProvider)
        .sms(e164: p.phone, text: _message(p, attached: false).text);
  }

  Future<void> _whatsApp(Party p) async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = context.l10n;
    final share = ref.read(shareServiceProvider);
    try {
      bool ok;
      if (_attach) {
        final fmt = ref.read(moneyFormatProvider);
        final view = View.of(context);
        final text = _message(p, attached: true).text;
        final today = dayOf(DateTime.now());
        final data = await StatementData.load(
          ref.read(databaseProvider),
          partyId: p.id,
          from: today.subtract(const Duration(days: 29)),
          to: today,
          paymentVia: (a) => '${l10n.payment} · $a',
        );
        final bytes = await statementPdf(data, l10n, fmt, view);
        final path = await share.writeFile(statementFileName(data), bytes);
        ok = await share.toWhatsApp(
          path: path,
          mime: 'application/pdf',
          e164: p.phone,
          text: text,
        );
      } else {
        ok = await share.textToWhatsApp(
          e164: p.phone,
          text: _message(p, attached: false).text,
        );
      }
      if (!ok && mounted) showToast(context, l10n.sentToOtherApps);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    // Keep these alive for _message().
    ref.watch(currentBusinessProvider);
    ref.watch(accountsProvider);
    final p = ref.watch(partyProvider(widget.partyId)).value;
    final collect = ref.watch(_collectProvider(widget.partyId)).value;
    if (p == null) return const Scaffold();
    final due = p.balance > 0;
    final msg = _message(p, attached: _attach);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.paymentReminder),
            Text(
              due
                  ? l10n.reminderTo(p.name, fmt.format(p.balance))
                  : l10n.nothingDue,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.muted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          SectionLabel(l10n.messagePreview.toUpperCase()),
          _Preview(message: msg),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.event_outlined,
                    color: AppColors.indigo,
                  ),
                  title: Text(
                    l10n.dueDate,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: PillButton(
                    key: const Key('reminderDueDate'),
                    label: p.dueDate == null
                        ? l10n.setDate
                        : shortDate(l10n, p.dueDate!),
                    highlighted: p.dueDate != null,
                    onPressed: () => pickDueDate(context, ref, p),
                  ),
                ),
                const Divider(height: 1, color: AppColors.separator),
                SwitchListTile(
                  key: const Key('remindCollectSwitch'),
                  secondary: const Icon(
                    Icons.notifications_active_outlined,
                    color: AppColors.indigo,
                  ),
                  title: Text(
                    l10n.remindMeToCollect,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(l10n.everySaturdayUntilPaid),
                  value: collect != null,
                  onChanged: (on) async {
                    await ref
                        .read(reminderRepositoryProvider)
                        .setCollect(
                          businessId: p.businessId,
                          partyId: p.id,
                          amount: p.balance > 0 ? p.balance : null,
                          on: on,
                        );
                    if (on) await askNotificationsOnce(ref);
                  },
                ),
                const Divider(height: 1, color: AppColors.separator),
                SwitchListTile(
                  key: const Key('attachPdfSwitch'),
                  secondary: const Icon(
                    Icons.picture_as_pdf_outlined,
                    color: AppColors.indigo,
                  ),
                  title: Text(
                    l10n.attachPdfStatement,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(l10n.last30DaysEntries),
                  value: _attach,
                  onChanged: (v) => setState(() => _attach = v),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.cardBorder)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: BigButton(
                  key: const Key('reminderSms'),
                  label: l10n.sms,
                  icon: Icons.sms_outlined,
                  color: Colors.white,
                  foreground: AppColors.ink,
                  border: AppColors.fieldBorder,
                  onPressed: _busy ? null : () => _sms(p),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: BigButton(
                  key: const Key('reminderWhatsApp'),
                  label: l10n.sendOnWhatsapp,
                  icon: _busy ? null : Icons.chat_rounded,
                  color: const Color(0xFF25D366),
                  foreground: const Color(0xFF073B1E),
                  onPressed: _busy ? null : () => _whatsApp(p),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The message as a WhatsApp bubble, with shop, amount and date in bold.
class _Preview extends StatelessWidget {
  const _Preview({required this.message});

  final ReminderMessage message;

  @override
  Widget build(BuildContext context) {
    const base = TextStyle(fontSize: 15, height: 1.4, color: AppColors.ink);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEFEAE2),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Container(
          key: const Key('reminderPreview'),
          constraints: const BoxConstraints(maxWidth: 320),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          decoration: const BoxDecoration(
            color: Color(0xFFD9FDD3),
            borderRadius: BorderRadiusDirectional.only(
              topStart: Radius.circular(14),
              topEnd: Radius.circular(4),
              bottomStart: Radius.circular(14),
              bottomEnd: Radius.circular(14),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final line in message.lines)
                Text.rich(_bold(line, message.highlights, base)),
              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  message.footer,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static TextSpan _bold(String line, List<String> words, TextStyle style) {
    final spans = <TextSpan>[];
    var rest = line;
    while (rest.isNotEmpty) {
      var at = -1;
      var word = '';
      for (final w in words) {
        if (w.isEmpty) continue;
        final i = rest.indexOf(w);
        if (i >= 0 && (at < 0 || i < at)) {
          at = i;
          word = w;
        }
      }
      if (at < 0) {
        spans.add(TextSpan(text: rest));
        break;
      }
      if (at > 0) spans.add(TextSpan(text: rest.substring(0, at)));
      spans.add(
        TextSpan(
          text: word,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      );
      rest = rest.substring(at + word.length);
    }
    return TextSpan(style: style, children: spans);
  }
}
