import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';

/// The payment reminder message (brief §7.1 #4), line by line, so the
/// preview can bold the [highlights] and SMS / WhatsApp send the same
/// words.
class ReminderMessage {
  ReminderMessage({
    required AppLocalizations l10n,
    required String name,
    required String shop,
    required String amount,
    DateTime? due,
    List<String> payTo = const [],
    bool attached = false,
  }) : highlights = [shop, amount, if (due != null) monthDay(l10n, due)],
       lines = [
         l10n.reminderGreeting(name.trim().split(RegExp(r'\s+')).first),
         due == null
             ? l10n.reminderBalance(shop, amount)
             : l10n.reminderBalanceDue(shop, amount, monthDay(l10n, due)),
         payTo.isEmpty
             ? l10n.reminderPayShop
             : l10n.reminderPayVia(payTo.join(' / ')),
         if (attached) l10n.statementAttached,
       ],
       footer = l10n.sentWithGalla;

  final List<String> lines;
  final List<String> highlights;
  final String footer;

  /// What is sent.
  String get text => '${lines.join('\n')}\n\n$footer';
}
