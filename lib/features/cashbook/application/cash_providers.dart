import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../data/db/app_database.dart';
import '../../accounts/application/accounts_providers.dart';
import '../../accounts/data/account_queries.dart';

final _cashLinesProvider = StreamProvider.autoDispose
    .family<List<AccountLine>, DateTime>(
      (ref, day) => ref
          .watch(accountQueriesProvider)
          .watchCashLines(ref.watch(businessIdProvider), day),
    );

final _cashOpeningProvider = StreamProvider.autoDispose.family<int, DateTime>(
  (ref, day) => ref
      .watch(accountQueriesProvider)
      .watchCashOpening(ref.watch(businessIdProvider), day),
);

/// One Cash book day, null while loading. Two plain watched queries, so
/// no query ever waits inside another stream's update.
final cashDayProvider = Provider.autoDispose.family<CashDay?, DateTime>((
  ref,
  day,
) {
  final lines = ref.watch(_cashLinesProvider(day)).value;
  final opening = ref.watch(_cashOpeningProvider(day)).value;
  if (lines == null || opening == null) return null;
  return CashDay(opening: opening, lines: lines);
});

/// The account cash in / cash out go to: the first cash account.
final cashAccountProvider = Provider.autoDispose<Account?>((ref) {
  final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
  return accounts.where((a) => a.type == AccountType.cash).firstOrNull;
});
