import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:in_app_review/in_app_review.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../app/telemetry.dart';

/// Play's own review sheet (brief §12). Never preceded by a question of
/// ours: Play forbids gating reviews.
final reviewRequesterProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    final review = InAppReview.instance;
    if (await review.isAvailable()) await review.requestReview();
  },
);

/// Brief §12: at least 7 days of use and 20 entries, at most once every
/// 60 days.
bool shouldAskForReview({
  required DateTime? firstOpen,
  required int entries,
  required DateTime? lastAsked,
  required DateTime now,
}) =>
    firstOpen != null &&
    now.difference(firstOpen) >= const Duration(days: 7) &&
    entries >= 20 &&
    (lastAsked == null ||
        now.difference(lastAsked) >= const Duration(days: 60));

/// "A big payment is received" (brief §12): Rs / ₹ 10,000 or more.
const bigPayment = 1000000;

DateTime? _at(String? ms) {
  final v = int.tryParse(ms ?? '');
  return v == null ? null : DateTime.fromMillisecondsSinceEpoch(v);
}

/// `ref.read` of a widget or a provider.
typedef Read = T Function<T>(ProviderListenable<T> provider);

/// Call at a happy moment (a khata becomes clear, a big payment, the first
/// backup). Asks Play for its review sheet when the rules allow; returns
/// whether it did.
Future<bool> maybeAskForReview(Read read, {DateTime? now}) async {
  try {
    final at = now ?? DateTime.now();
    final prefs = read(appPrefsProvider);
    final db = read(databaseProvider);
    final entries =
        (await db
                .customSelect(
                  'SELECT COUNT(*) AS n FROM entries WHERE deleted_at IS NULL',
                )
                .getSingle())
            .read<int>('n');
    if (!shouldAskForReview(
      firstOpen: DateTime.tryParse(prefs[PrefKeys.firstUseAt] ?? ''),
      entries: entries,
      lastAsked: _at(prefs[PrefKeys.reviewAskedAt]),
      now: at,
    )) {
      return false;
    }
    await read(
      appPrefsProvider.notifier,
    ).set(PrefKeys.reviewAskedAt, '${at.millisecondsSinceEpoch}');
    Telemetry.event('review_prompt');
    await read(reviewRequesterProvider)();
    return true;
  } on Object catch (e) {
    debugPrint('Galla: review prompt skipped: $e');
    return false;
  }
}
