import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/reminder_repository.dart';

import '../helpers/harness.dart';

void main() {
  test('next date: monthly keeps the day, clamped to the month end', () {
    DateTime? next(DateTime d) =>
        ReminderRepository.nextDate(d, ReminderRepeat.monthly);
    expect(next(DateTime(2026, 1, 31, 9)), DateTime(2026, 2, 28, 9));
    expect(next(DateTime(2028, 1, 31, 9)), DateTime(2028, 2, 29, 9));
    expect(next(DateTime(2026, 12, 15, 9)), DateTime(2027, 1, 15, 9));
    expect(
      ReminderRepository.nextDate(DateTime(2026, 3, 1), ReminderRepeat.weekly),
      DateTime(2026, 3, 8),
    );
    expect(
      ReminderRepository.nextDate(DateTime(2026, 3, 1), ReminderRepeat.none),
      isNull,
    );
  });

  test('a paid monthly bill moves on; a one-off bill is done', () async {
    final h = await Harness.create();
    final r = ReminderRepository(h.db);
    final rent = await r.add(
      businessId: h.businessId,
      type: ReminderType.bill,
      title: 'Shop rent',
      amount: 2500000,
      dueAt: DateTime(2026, 12, 1, 9),
      repeat: ReminderRepeat.monthly,
    );
    final once = await r.add(
      businessId: h.businessId,
      type: ReminderType.bill,
      title: 'Repair',
      dueAt: DateTime(2026, 12, 5, 9),
    );
    expect((await r.watchBills(h.businessId).first).length, 2);
    await r.done(rent);
    await r.done(once);
    final open = await r.watchBills(h.businessId).first;
    expect(open.single.id, rent);
    expect(open.single.dueAt, DateTime(2027, 1, 1, 9));
    await h.db.close();
  });

  test('next Saturday at 10 AM', () {
    // Wed Dec 23 2026 → Sat Dec 26.
    expect(
      ReminderRepository.nextSaturday(DateTime(2026, 12, 23, 18)),
      DateTime(2026, 12, 26, 10),
    );
    // Saturday before 10 → same day; after → next week.
    expect(
      ReminderRepository.nextSaturday(DateTime(2026, 12, 26, 9)),
      DateTime(2026, 12, 26, 10),
    );
    expect(
      ReminderRepository.nextSaturday(DateTime(2026, 12, 26, 11)),
      DateTime(2027, 1, 2, 10),
    );
  });
}
