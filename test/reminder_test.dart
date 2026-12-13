import 'package:flutter_test/flutter_test.dart';
import 'package:moto_note/features/maintenance/reminder.dart';
import 'package:moto_note/models/bike.dart';
import 'package:moto_note/models/maintenance_category.dart';
import 'package:moto_note/models/maintenance_record.dart';

void main() {
  final now = DateTime(2026, 6, 1, 12);
  const oil = MaintenanceCategory(id: 'oil', name: 'オイル交換', intervalKm: 3000, intervalMonths: 6);
  const chainKmOnly = MaintenanceCategory(id: 'chain', name: 'チェーン', intervalKm: 500);
  const wash = MaintenanceCategory(id: 'wash', name: '洗車');

  Bike bike(double mileage) => Bike(
        id: 'b1',
        name: 'CB400SF',
        model: 'NC42',
        currentMileage: mileage,
        createdAt: now,
        updatedAt: now,
      );

  MaintenanceRecord record(String categoryId, DateTime date, double? mileage, {String bikeId = 'b1'}) =>
      MaintenanceRecord(
        id: '$categoryId-$date-$mileage',
        bikeId: bikeId,
        categoryId: categoryId,
        date: date,
        mileage: mileage,
        createdAt: date,
        updatedAt: date,
      );

  test('100 m の位まである走行距離でも、残りを 100 m の位まで求める', () {
    final reminders = computeReminders(
      bike: bike(11999.6),
      categories: [oil],
      records: [record('oil', DateTime(2026, 3, 1), 9000.2)],
      now: now,
    );

    // 小数のまま引くと 0.6000000000003638 になる
    final r = reminders.single;
    expect(r.dueMileage, 12000.2);
    expect(r.remainingKm, 0.6);
    expect(r.isOverdueByMileage, isFalse);
  });

  test('距離と期間から次回時期と残りを求める', () {
    final reminders = computeReminders(
      bike: bike(11000),
      categories: [oil],
      records: [record('oil', DateTime(2026, 3, 1), 9000)],
      now: now,
    );

    final r = reminders.single;
    expect(r.dueMileage, 12000);
    expect(r.remainingKm, 1000);
    expect(r.dueDate, DateTime(2026, 9, 1));
    expect(r.remainingDays, 92);
    expect(r.status, ReminderStatus.ok);
  });

  test('最新の記録を起点にし、他のバイクの記録は使わない', () {
    final reminders = computeReminders(
      bike: bike(11000),
      categories: [oil],
      records: [
        record('oil', DateTime(2025, 9, 1), 6000),
        record('oil', DateTime(2026, 3, 1), 9000),
        record('oil', DateTime(2026, 5, 1), 10900, bikeId: 'other'),
      ],
      now: now,
    );
    expect(reminders.single.lastRecord.mileage, 9000);
  });

  test('残りが間隔の 1 割以下なら soon、過ぎたら overdue。overdue を先に並べる', () {
    final reminders = computeReminders(
      bike: bike(11950),
      categories: [oil, chainKmOnly],
      records: [
        record('oil', DateTime(2026, 5, 1), 9000), // 残り 50km（1 割 = 300km 以下）
        record('chain', DateTime(2026, 5, 1), 11400), // 残り -50km
      ],
      now: now,
    );
    expect(reminders.map((r) => r.category.id), ['chain', 'oil']);
    expect(reminders[0].status, ReminderStatus.overdue);
    expect(reminders[0].isOverdueByMileage, isTrue);
    expect(reminders[1].status, ReminderStatus.soon);
  });

  test('期限まで 14 日以内なら soon、期限の翌日から overdue', () {
    final soon = computeReminders(
      bike: bike(0),
      categories: [oil],
      records: [record('oil', DateTime(2025, 12, 10), null)],
      now: now,
    );
    expect(soon.single.remainingDays, 9);
    expect(soon.single.status, ReminderStatus.soon);

    final overdue = computeReminders(
      bike: bike(0),
      categories: [oil],
      records: [record('oil', DateTime(2025, 11, 30), null)],
      now: now,
    );
    expect(overdue.single.remainingDays, -2);
    expect(overdue.single.status, ReminderStatus.overdue);
  });

  test('前回の記録が無い項目と、間隔の無い項目は含めない', () {
    final reminders = computeReminders(
      bike: bike(1000),
      categories: [oil, wash],
      records: [record('wash', DateTime(2026, 5, 1), 900)],
      now: now,
    );
    expect(reminders, isEmpty);
  });

  test('前回の記録に走行距離が無ければ、距離側は計算しない', () {
    final r = computeReminders(
      bike: bike(50000),
      categories: [oil],
      records: [record('oil', DateTime(2026, 5, 1), null)],
      now: now,
    ).single;
    expect(r.dueMileage, isNull);
    expect(r.remainingKm, isNull);
    expect(r.status, ReminderStatus.ok);
  });

  test('addMonths は月末を超えない', () {
    expect(addMonths(DateTime(2026, 1, 31), 1), DateTime(2026, 2, 28));
    expect(addMonths(DateTime(2024, 1, 31), 1), DateTime(2024, 2, 29));
    expect(addMonths(DateTime(2026, 11, 15), 3), DateTime(2027, 2, 15));
    expect(addMonths(DateTime(2026, 8, 31), 6), DateTime(2027, 2, 28));
  });
}
