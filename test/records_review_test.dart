import 'package:flutter_test/flutter_test.dart';
import 'package:moto_note/features/fuel/fuel_format.dart';
import 'package:moto_note/features/records/record_entry.dart';
import 'package:moto_note/features/statistics/review_summary.dart';
import 'package:moto_note/models/fuel_record.dart';
import 'package:moto_note/models/maintenance_record.dart';
import 'package:moto_note/models/ride_log.dart';

FuelRecord fuel(String bikeId, DateTime date, int mileage, double liters,
    {int? cost, bool full = true, DateTime? createdAt, int? minuteOfDay}) {
  return FuelRecord(
    id: '$bikeId-$mileage',
    bikeId: bikeId,
    date: date,
    minuteOfDay: minuteOfDay,
    mileage: mileage.toDouble(),
    liters: liters,
    cost: cost,
    isFullTank: full,
    createdAt: createdAt ?? date,
    updatedAt: date,
  );
}

MaintenanceRecord maintenance(String bikeId, DateTime date,
    {double? mileage, int? cost, DateTime? createdAt}) {
  return MaintenanceRecord(
    id: '$bikeId-m-${date.toIso8601String()}',
    bikeId: bikeId,
    categoryId: 'oil',
    date: date,
    mileage: mileage,
    cost: cost,
    createdAt: createdAt ?? date,
    updatedAt: date,
  );
}

void main() {
  group('移動ログを走った日の記録', () {
    RideLog ride(DateTime start, DateTime end) => RideLog(
          id: 'r',
          bikeId: 'a',
          status: RideStatus.saved,
          startedAt: start,
          endedAt: end,
          distanceMeters: 1000,
          createdAt: start,
          updatedAt: end,
        );

    test('同じバイクで走った日に付けた記録だけを、日付の古い順に出す', () {
      final r = ride(DateTime(2026, 12, 8, 9), DateTime(2026, 12, 8, 17));
      final sameDay = fuel('a', DateTime(2026, 12, 8), 1000, 10);
      final sameDayM = maintenance('a', DateTime(2026, 12, 8),
          createdAt: DateTime(2026, 12, 8, 20));
      final otherBike = fuel('b', DateTime(2026, 12, 8), 500, 8);
      final nextDay = fuel('a', DateTime(2026, 12, 9), 1100, 9);
      final entries = recordsOnRideDays(
          ride: r,
          maintenance: [sameDayM],
          fuel: [nextDay, otherBike, sameDay]);
      expect(entries, hasLength(2));
      expect((entries.first as FuelEntry).record, sameDay);
      expect((entries.last as MaintenanceEntry).record, sameDayM);
    });

    test('日をまたいだ移動ログは、またいだ日の記録も出す', () {
      final r = ride(DateTime(2026, 12, 8, 23), DateTime(2026, 12, 9, 1));
      final entries = recordsOnRideDays(ride: r, maintenance: [], fuel: [
        fuel('a', DateTime(2026, 12, 7), 900, 10),
        fuel('a', DateTime(2026, 12, 8), 1000, 10),
        fuel('a', DateTime(2026, 12, 9), 1100, 10),
        fuel('a', DateTime(2026, 12, 10), 1200, 10),
      ]);
      expect(entries.map((e) => e.date),
          [DateTime(2026, 12, 8), DateTime(2026, 12, 9)]);
    });
  });

  group('mergeRecords', () {
    final m1 = maintenance('a', DateTime(2026, 11, 28));
    final f1 = fuel('a', DateTime(2026, 12, 1), 1000, 10);
    final f2 = fuel('b', DateTime(2026, 11, 15), 500, 8);

    test('メンテナンスと給油を日付の新しい順に並べる', () {
      final entries = mergeRecords(maintenance: [m1], fuel: [f2, f1]);
      expect(entries.map((e) => e.date), [f1.date, m1.date, f2.date]);
    });

    test('同じ日の給油は、後から入力した記録でも時刻の新しいほうを上に並べ、時刻が無い記録はその下に並べる', () {
      final day = DateTime(2026, 11, 20);
      final evening = fuel('a', day, 1300, 5,
          minuteOfDay: 18 * 60, createdAt: DateTime(2026, 11, 20, 19));
      final morning = fuel('a', day, 1200, 5,
          minuteOfDay: 9 * 60, createdAt: DateTime(2026, 11, 20, 21));
      final untimed =
          fuel('a', day, 1100, 5, createdAt: DateTime(2026, 11, 20, 22));
      final entries =
          mergeRecords(maintenance: [], fuel: [untimed, morning, evening]);
      expect(entries.map((e) => (e as FuelEntry).record.mileage),
          [1300, 1200, 1100]);
    });

    test('種類とバイクで絞り込む', () {
      expect(
        mergeRecords(
                maintenance: [m1], fuel: [f1, f2], filter: RecordFilter.fuel)
            .whereType<FuelEntry>()
            .length,
        2,
      );
      expect(
        mergeRecords(
                maintenance: [m1],
                fuel: [f1, f2],
                filter: RecordFilter.maintenance)
            .single,
        isA<MaintenanceEntry>(),
      );
      expect(
        mergeRecords(maintenance: [m1], fuel: [f1, f2], bikeId: 'b')
            .single
            .bikeId,
        'b',
      );
    });

    test('同じ日の記録は後から保存した方を上にする', () {
      final day = DateTime(2026, 12, 1);
      final m = maintenance('a', day, createdAt: DateTime(2026, 12, 1, 18));
      final f = fuel('a', day, 1000, 10, createdAt: DateTime(2026, 12, 1, 9));
      expect(mergeRecords(maintenance: [m], fuel: [f]).first,
          isA<MaintenanceEntry>());
    });
  });

  group('ReviewPeriod', () {
    test('月の前後は年をまたぐ', () {
      final jan =
          ReviewPeriod.containing(ReviewUnit.month, DateTime(2026, 1, 15));
      expect(jan.previous.label, '2025年12月');
      expect(jan.next.label, '2026年2月');
      expect(jan.contains(DateTime(2026, 1, 31)), isTrue);
      expect(jan.contains(DateTime(2026, 2, 1)), isFalse);
    });

    test('年の期間', () {
      final y = ReviewPeriod.containing(ReviewUnit.year, DateTime(2026, 6, 1));
      expect(y.label, '2026年');
      expect(y.contains(DateTime(2026, 12, 31)), isTrue);
      expect(y.next.label, '2027年');
    });
  });

  group('summarizeReview', () {
    final nov = ReviewPeriod.containing(ReviewUnit.month, DateTime(2026, 11));
    final records = (
      maintenance: [
        maintenance('a', DateTime(2026, 11, 20), mileage: 1500, cost: 4500),
        maintenance('a', DateTime(2026, 10, 1), cost: 9999),
      ],
      fuel: [
        fuel('a', DateTime(2026, 10, 25), 1000, 10, cost: 1800),
        fuel('a', DateTime(2026, 11, 5), 1300, 10, cost: 1700),
        fuel('a', DateTime(2026, 11, 25), 1600, 12, cost: 2000),
        fuel('b', DateTime(2026, 11, 3), 500, 5, cost: 900),
        fuel('b', DateTime(2026, 11, 30), 700, 6),
      ],
    );

    test('期間内の金額・距離・燃費・給油回数をまとめる', () {
      final s = summarizeReview(
        maintenance: records.maintenance,
        fuel: records.fuel,
        period: nov,
      );
      expect(s.maintenanceCost, 4500);
      expect(s.fuelCost, 1700 + 2000 + 900);
      // a は 10 月の 1000km から 1600km まで、b は期間より前の記録が無いので 500km から 700km まで
      expect(s.distanceKm, 600 + 200);
      // 区間 a: 1000→1300 (10L)、1300→1600 (12L)、b: 500→700 (6L)
      expect(s.kmPerLiter, closeTo((300 + 300 + 200) / (10 + 12 + 6), 1e-9));
      expect(s.fuelCount, 4);
    });

    test('バイクで絞り込む', () {
      final s = summarizeReview(
        maintenance: records.maintenance,
        fuel: records.fuel,
        period: nov,
        bikeId: 'b',
      );
      expect(s.totalCost, 900);
      expect(s.distanceKm, 200);
      expect(s.fuelCount, 2);
    });

    test('記録が無い期間は距離と燃費を出さない', () {
      final s = summarizeReview(
        maintenance: records.maintenance,
        fuel: records.fuel,
        period: nov.next.next,
      );
      expect(s.totalCost, 0);
      expect(s.distanceKm, isNull);
      expect(s.kmPerLiter, isNull);
    });
  });

  test('formatInt', () {
    expect(formatInt(0), '0');
    expect(formatInt(12345), '12,345');
  });
}
