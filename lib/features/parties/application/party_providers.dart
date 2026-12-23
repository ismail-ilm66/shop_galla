import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../data/db/app_database.dart';

/// One party, live.
final partyProvider = StreamProvider.autoDispose.family<Party?, int>((ref, id) {
  final db = ref.watch(databaseProvider);
  return (db.select(
    db.parties,
  )..where((p) => p.id.equals(id))).watchSingleOrNull();
});
