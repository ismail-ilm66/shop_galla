import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reminders/application/reminder_items.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../core/domain/party_kind.dart';
import '../../../data/db/app_database.dart';
import '../data/khata_queries.dart';

final khataQueriesProvider = Provider<KhataQueries>(
  (ref) => KhataQueries(ref.watch(databaseProvider)),
);

final partyListProvider = StreamProvider.autoDispose
    .family<List<PartyRow>, PartyQuery>((ref, q) {
      final biz = ref.watch(businessIdProvider);
      return ref.watch(khataQueriesProvider).watchParties(biz, q);
    });

final khataTotalsProvider = StreamProvider<KhataTotals>((ref) {
  final biz = ref.watch(businessIdProvider);
  return ref.watch(khataQueriesProvider).watchTotals(biz);
});

final customerDuesByAgeProvider = StreamProvider<DuesByAge>((ref) {
  final biz = ref.watch(businessIdProvider);
  return ref
      .watch(khataQueriesProvider)
      .watchDuesByAge(biz, DateTime.now(), kind: PartyKind.customer);
});

/// Reminders due today or earlier and not done (Home bell badge).
final dueRemindersCountProvider = Provider.autoDispose<int>((ref) {
  final items = ref.watch(reminderItemsProvider) ?? const <ReminderItem>[];
  final now = DateTime.now();
  return items
      .where((i) => sectionOf(i.date, now) == ReminderSection.today)
      .length;
});

/// All businesses (Home switcher).
final businessesProvider = StreamProvider<List<Business>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.select(db.businesses).watch();
});

/// The Home tab's Customers / Suppliers switch, kept while the app runs.
class HomeKindNotifier extends Notifier<PartyKind> {
  @override
  PartyKind build() => PartyKind.customer;

  void set(PartyKind kind) => state = kind;
}

final homeKindProvider = NotifierProvider<HomeKindNotifier, PartyKind>(
  HomeKindNotifier.new,
);
