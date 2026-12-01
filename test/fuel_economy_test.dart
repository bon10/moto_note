import 'package:flutter_test/flutter_test.dart';
import 'package:moto_note/features/fuel/fuel_economy.dart';
import 'package:moto_note/models/fuel_record.dart';
import 'package:moto_note/models/maintenance_record.dart';

FuelRecord fuel(int mileage, double liters,
    {bool full = true, DateTime? date, int? cost}) {
  final d = date ?? DateTime(2026, 1, 1).add(Duration(days: mileage ~/ 100));
  return FuelRecord(
    id: 'f$mileage',
    bikeId: 'b',
    date: d,
    mileage: mileage,
    liters: liters,
    cost: cost,
    isFullTank: full,
    createdAt: d,
    updatedAt: d,
  );
}

MaintenanceRecord maintenance(DateTime date, {int? mileage}) {
  return MaintenanceRecord(
    id: 'm',
    bikeId: 'b',
    categoryId: 'default-custom',
    date: date,
    mileage: mileage,
    createdAt: date,
    updatedAt: date,
  );
}

void main() {
  group('computeFuelIntervals', () {
    test('満タンから次の満タンまでを 1 区間にし、始まりの給油量は含めない', () {
      final intervals = computeFuelIntervals([
        fuel(1000, 12),
        fuel(1300, 10),
        fuel(1600, 12),
      ]);
      expect(intervals, hasLength(2));
      expect(intervals[0].distanceKm, 300);
      expect(intervals[0].kmPerLiter, 30);
      expect(intervals[1].kmPerLiter, 25);
    });

    test('満タンでない給油は次の満タンまでの給油量に足す', () {
      final intervals = computeFuelIntervals([
        fuel(1000, 12),
        fuel(1200, 4, full: false),
        fuel(1500, 6),
      ]);
      expect(intervals, hasLength(1));
      expect(intervals.single.liters, 10);
      expect(intervals.single.kmPerLiter, 50);
    });

    test('最初の満タンより前の給油は使わない', () {
      final intervals = computeFuelIntervals([
        fuel(800, 5, full: false),
        fuel(1000, 12),
        fuel(1300, 10),
      ]);
      expect(intervals.single.liters, 10);
    });

    test('入力順に関係なく走行距離の順に並べる', () {
      final intervals = computeFuelIntervals([
        fuel(1600, 12),
        fuel(1000, 12),
        fuel(1300, 10),
      ]);
      expect(intervals.map((i) => i.end.mileage), [1300, 1600]);
    });

    test('走行距離が増えていない区間は除く', () {
      final intervals = computeFuelIntervals([
        fuel(1000, 12),
        fuel(1000, 3),
        fuel(1300, 10),
      ]);
      expect(intervals.single.start.liters, 3);
      expect(intervals.single.kmPerLiter, 30);
    });
  });

  test('平均燃費は距離の合計を給油量の合計で割る', () {
    final intervals = computeFuelIntervals([
      fuel(1000, 10),
      fuel(1100, 10), // 10 km/L（短い区間）
      fuel(2100, 20), // 50 km/L
    ]);
    // 単純平均なら 30 km/L になる
    expect(averageKmPerLiter(intervals), closeTo(1100 / 30, 1e-9));
    expect(averageKmPerLiter([]), isNull);
  });

  test('平均単価は金額を入れた給油だけで求める', () {
    expect(averagePricePerLiter([fuel(1000, 10, cost: 1800), fuel(1100, 10)]),
        180);
    expect(averagePricePerLiter([fuel(1000, 10)]), isNull);
  });

  group('compareFuelEconomy', () {
    // 区間：1000-1300 (30km/L), 1300-1600 (25km/L), 1600-2000 (40km/L), 2000-2400 (40km/L)
    final intervals = computeFuelIntervals([
      fuel(1000, 12),
      fuel(1300, 10),
      fuel(1600, 12),
      fuel(2000, 10),
      fuel(2400, 10),
    ]);

    test('走行距離があれば走行距離で前後を分け、またがる区間は除く', () {
      final c = compareFuelEconomy(
          maintenance(DateTime(2026, 1, 1), mileage: 1700), intervals);
      expect(c.before.map((i) => i.end.mileage), [1600, 1300]);
      expect(c.after.map((i) => i.start.mileage), [2000]);
      expect(c.beforeKmPerLiter, closeTo(600 / 22, 1e-9));
      expect(c.afterKmPerLiter, 40);
      expect(
          c.changePercent, closeTo((40 - 600 / 22) / (600 / 22) * 100, 1e-9));
    });

    test('走行距離が無ければ日付で前後を分ける', () {
      // fuel() の日付は 1/1 + 走行距離/100 日。1600km の給油は 1/17
      final c =
          compareFuelEconomy(maintenance(DateTime(2026, 1, 17)), intervals);
      expect(c.before.map((i) => i.end.mileage), [1600, 1300]);
      expect(c.after.map((i) => i.start.mileage), [1600, 2000]);
    });

    test('前後それぞれ記録に近い区間を最大 3 件使う', () {
      final many = computeFuelIntervals(
          [for (var i = 0; i <= 8; i++) fuel(1000 + i * 100, 4)]);
      final c =
          compareFuelEconomy(maintenance(DateTime(2026), mileage: 1500), many);
      expect(c.before.map((i) => i.end.mileage), [1500, 1400, 1300]);
      expect(c.after.map((i) => i.start.mileage), [1500, 1600, 1700]);
    });

    test('片方に区間が無ければ増減率は出さない', () {
      final c = compareFuelEconomy(
          maintenance(DateTime(2026), mileage: 500), intervals);
      expect(c.before, isEmpty);
      expect(c.beforeKmPerLiter, isNull);
      expect(c.changePercent, isNull);
    });
  });
}
