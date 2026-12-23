import 'package:intl/intl.dart';

import 'gen/app_localizations.dart';

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// "Today", "Yesterday", "3 days ago" (< 7 days), else "Dec 18".
String relativeDay(AppLocalizations l10n, DateTime date, {DateTime? now}) {
  final today = dayOf(now ?? DateTime.now());
  final days = today.difference(dayOf(date)).inDays;
  if (days <= 0) return l10n.today;
  if (days == 1) return l10n.yesterday;
  if (days < 7) return l10n.daysAgo(days);
  return DateFormat.MMMd(l10n.localeName).format(date);
}

/// "Wed, Dec 30".
String shortDate(AppLocalizations l10n, DateTime date) =>
    DateFormat.MMMEd(l10n.localeName).format(date);

/// "Dec 22".
String monthDay(AppLocalizations l10n, DateTime date) =>
    DateFormat.MMMd(l10n.localeName).format(date);

/// "10:42 AM".
String timeOfDay(AppLocalizations l10n, DateTime date) =>
    DateFormat.jm(l10n.localeName).format(date);
