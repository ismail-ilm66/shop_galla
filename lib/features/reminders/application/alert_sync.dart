import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/router.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/notifications/notification_service.dart';
import '../../scan/application/pending_bills.dart';
import 'alert_plan.dart';
import 'reminder_items.dart';

/// Keeps the phone alerts in step with reminders and settings: every
/// change to either re-plans the coming week (watched by the app).
final alertSyncProvider = Provider<void>((ref) {
  final prefs = ref.watch(appPrefsProvider);
  if (!prefs.onboarded) return;
  final items = ref.watch(reminderItemsProvider);
  if (items == null) return;
  final fmt = ref.watch(moneyFormatProvider);
  final bills = ref.watch(pendingBillsProvider).value?.length ?? 0;
  final l10n = lookupAppLocalizations(prefs.language.localeFor(prefs.country));
  final service = ref.read(notificationServiceProvider)
    ..channelName = l10n.notifChannel
    ..channelDescription = l10n.notifChannelDesc;
  unawaited(
    service.replaceAll(
      planAlerts(
        items: items,
        now: DateTime.now(),
        alertOn: prefs.alertOn,
        alertTime: prefs.alertTime,
        l10n: l10n,
        money: fmt.format,
        pendingBills: bills,
      ),
    ),
  );
});

/// A tapped alert opens Reminders (or Bills to complete).
final alertTapsProvider = Provider<void>((ref) {
  final sub = ref
      .read(notificationServiceProvider)
      .taps
      .listen(
        (payload) => ref
            .read(routerProvider)
            .push(
              payload == 'bills' ? Routes.billsToComplete : Routes.reminders,
            ),
      );
  ref.onDispose(sub.cancel);
});

/// Asks for notification permission once, at the first reminder the
/// shopkeeper sets (brief §11), never at app start.
Future<void> askNotificationsOnce(WidgetRef ref) async {
  final prefs = ref.read(appPrefsProvider);
  if (prefs.flag(PrefKeys.notifAsked)) return;
  await ref.read(appPrefsProvider.notifier).setFlag(PrefKeys.notifAsked, true);
  await ref.read(notificationServiceProvider).requestPermission();
}
