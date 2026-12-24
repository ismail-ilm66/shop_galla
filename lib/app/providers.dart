import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/photos/photo_store.dart';
import '../data/db/app_database.dart';
import '../data/repositories/ledger_repository.dart';
import '../data/repositories/product_repository.dart';
import '../data/repositories/reminder_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/shop_repository.dart';

/// The open database. Overridden in `bootstrap.dart` (and in tests).
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

final ledgerRepositoryProvider = Provider<LedgerRepository>(
  (ref) => LedgerRepository(ref.watch(databaseProvider)),
);

final shopRepositoryProvider = Provider<ShopRepository>(
  (ref) => ShopRepository(
    ref.watch(databaseProvider),
    ref.watch(ledgerRepositoryProvider),
  ),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

final reminderRepositoryProvider = Provider<ReminderRepository>(
  (ref) => ReminderRepository(ref.watch(databaseProvider)),
);

/// Bill photos in the app folder (relative paths in the DB).
final photoStoreProvider = Provider<PhotoStore>((ref) => PhotoStore());

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepository(ref.watch(databaseProvider)),
);

/// Starts the app afresh (after a restore): settings are read again and
/// every provider is rebuilt. A no-op until bootstrap overrides it.
final appRestartProvider = Provider<Future<void> Function()>(
  (ref) => () async {},
);
