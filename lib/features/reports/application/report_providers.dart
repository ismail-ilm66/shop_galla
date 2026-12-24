import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../data/db/app_database.dart';
import '../data/profit_queries.dart';
import '../data/report_queries.dart';

final reportQueriesProvider = Provider<ReportQueries>(
  (ref) => ReportQueries(ref.watch(databaseProvider)),
);

final flowReportProvider = StreamProvider.autoDispose
    .family<FlowReport, ReportRange>(
      (ref, range) => ref
          .watch(reportQueriesProvider)
          .watchFlow(ref.watch(businessIdProvider), range),
    );

final highestDuesProvider = StreamProvider.autoDispose<List<Party>>(
  (ref) => ref
      .watch(reportQueriesProvider)
      .watchHighestDues(ref.watch(businessIdProvider)),
);

final profitQueriesProvider = Provider<ProfitQueries>(
  (ref) => ProfitQueries(ref.watch(databaseProvider)),
);

final profitProvider = StreamProvider.autoDispose
    .family<ProfitReport, ReportRange>(
      (ref, range) => ref
          .watch(profitQueriesProvider)
          .watch(ref.watch(businessIdProvider), range),
    );
