import 'package:drift/drift.dart';

import '../../../core/domain/party_kind.dart';
import '../../../core/l10n/dates.dart';
import '../../../data/db/app_database.dart';

/// How a range is split into bars.
enum BucketUnit { day, week, month }

/// The days a report covers (inclusive) and how they are grouped.
class ReportRange {
  const ReportRange(this.from, this.to, this.unit);

  /// Monday to Sunday of [now]'s week, one bar a day.
  factory ReportRange.week(DateTime now) {
    final monday = dayOf(now).subtract(Duration(days: now.weekday - 1));
    return ReportRange(
      monday,
      monday.add(const Duration(days: 6)),
      BucketUnit.day,
    );
  }

  /// [now]'s month, one bar a week (1–7, 8–14, …).
  factory ReportRange.month(DateTime now) => ReportRange(
    DateTime(now.year, now.month),
    DateTime(now.year, now.month + 1, 0),
    BucketUnit.week,
  );

  /// Any range: daily up to 2 weeks, weekly up to ~3 months, else monthly.
  factory ReportRange.custom(DateTime from, DateTime to) {
    final days = dayOf(to).difference(dayOf(from)).inDays + 1;
    return ReportRange(
      dayOf(from),
      dayOf(to),
      days <= 14
          ? BucketUnit.day
          : days <= 92
          ? BucketUnit.week
          : BucketUnit.month,
    );
  }

  final DateTime from;
  final DateTime to;
  final BucketUnit unit;

  /// The bars: [start, end) pairs covering from..to.
  List<(DateTime, DateTime)> get buckets {
    final end = DateTime(to.year, to.month, to.day + 1);
    final out = <(DateTime, DateTime)>[];
    var s = from;
    while (s.isBefore(end)) {
      var e = switch (unit) {
        BucketUnit.day => DateTime(s.year, s.month, s.day + 1),
        BucketUnit.week => DateTime(s.year, s.month, s.day + 7),
        BucketUnit.month => DateTime(s.year, s.month + 1),
      };
      if (e.isAfter(end)) e = end;
      out.add((s, e));
      s = e;
    }
    return out;
  }

  @override
  bool operator ==(Object other) =>
      other is ReportRange &&
      other.from == from &&
      other.to == to &&
      other.unit == unit;

  @override
  int get hashCode => Object.hash(from, to, unit);
}

/// One bar: credit given and collected from customers.
class FlowBucket {
  const FlowBucket(this.start, this.end, this.gave, this.got);
  final DateTime start;
  final DateTime end;
  final int gave;
  final int got;
}

class FlowReport {
  const FlowReport(this.buckets);
  final List<FlowBucket> buckets;
  int get gave => buckets.fold(0, (s, b) => s + b.gave);
  int get got => buckets.fold(0, (s, b) => s + b.got);
}

/// A row of the Excel export's Entries sheet.
class ExportEntry {
  const ExportEntry(this.entry, this.partyName, this.partyKind);
  final Entry entry;
  final String partyName;
  final PartyKind partyKind;
}

class ReportQueries {
  ReportQueries(this.db);

  final AppDatabase db;

  /// Credit given (gave) vs collected (got) from customers, per bar.
  Stream<FlowReport> watchFlow(int businessId, ReportRange range) {
    final buckets = range.buckets;
    final end = buckets.last.$2;
    return db
        .customSelect(
          'SELECT e.date AS date, e.kind AS kind, e.amount AS amount '
          'FROM entries e JOIN parties p ON p.id = e.party_id '
          'WHERE e.business_id = ? AND e.deleted_at IS NULL '
          "AND e.kind IN ('gave', 'got') AND p.kind = ? "
          'AND e.date >= ? AND e.date < ?',
          variables: [
            Variable.withInt(businessId),
            Variable.withInt(PartyKind.customer.index),
            Variable.withDateTime(range.from),
            Variable.withDateTime(end),
          ],
          readsFrom: {db.entries, db.parties},
        )
        .watch()
        .map((rows) {
          final gave = List.filled(buckets.length, 0);
          final got = List.filled(buckets.length, 0);
          for (final r in rows) {
            final date = r.read<DateTime>('date');
            final i = buckets.indexWhere(
              (b) => !date.isBefore(b.$1) && date.isBefore(b.$2),
            );
            if (i < 0) continue;
            if (r.read<String>('kind') == 'gave') {
              gave[i] += r.read<int>('amount');
            } else {
              got[i] += r.read<int>('amount');
            }
          }
          return FlowReport([
            for (final (i, b) in buckets.indexed)
              FlowBucket(b.$1, b.$2, gave[i], got[i]),
          ]);
        });
  }

  /// Customers who owe the most.
  Stream<List<Party>> watchHighestDues(int businessId, {int limit = 5}) =>
      (db.select(db.parties)
            ..where(
              (p) =>
                  p.businessId.equals(businessId) &
                  p.kind.equalsValue(PartyKind.customer) &
                  p.balance.isBiggerThanValue(0) &
                  p.deletedAt.isNull(),
            )
            ..orderBy([(p) => OrderingTerm.desc(p.balance)])
            ..limit(limit))
          .watch();

  /// Every party with money due either way, biggest first (exports).
  Future<List<Party>> openBalances(int businessId) =>
      (db.select(db.parties)
            ..where(
              (p) =>
                  p.businessId.equals(businessId) &
                  p.balance.equals(0).not() &
                  p.deletedAt.isNull(),
            )
            ..orderBy([
              (p) => OrderingTerm.asc(p.kind),
              (p) => OrderingTerm.desc(p.balance),
            ]))
          .get();

  /// Customer / supplier entries in [range] (exports).
  Future<List<ExportEntry>> entries(int businessId, ReportRange range) async {
    final end = range.buckets.last.$2;
    final q =
        db.select(db.entries).join([
            innerJoin(db.parties, db.parties.id.equalsExp(db.entries.partyId)),
          ])
          ..where(
            db.entries.businessId.equals(businessId) &
                db.entries.deletedAt.isNull() &
                db.entries.date.isBiggerOrEqualValue(range.from) &
                db.entries.date.isSmallerThanValue(end),
          )
          ..orderBy([
            OrderingTerm.asc(db.entries.date),
            OrderingTerm.asc(db.entries.id),
          ]);
    return [
      for (final r in await q.get())
        ExportEntry(
          r.readTable(db.entries),
          r.readTable(db.parties).name,
          r.readTable(db.parties).kind,
        ),
    ];
  }
}
