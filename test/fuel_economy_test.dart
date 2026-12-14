import 'package:flutter_test/flutter_test.dart';
import 'package:moto_note/features/fuel/fuel_economy.dart';
import 'package:moto_note/models/fuel_record.dart';
import 'package:moto_note/models/maintenance_record.dart';

FuelRecord fuel(int mileage, double liters,
    {bool full = true,
    DateTime? date,
    int? cost,
    double? trip,
    int? minuteOfDay,
    String? id,
    bool estimated = false}) {
  final d = date ?? DateTime(2026, 1, 1).add(Duration(days: mileage ~/ 100));
  return FuelRecord(
    id: id ?? 'f$mileage',
    bikeId: 'b',
    date: d,
    minuteOfDay: minuteOfDay,
    mileage: mileage.toDouble(),
    tripDistance: trip,
    isMileageEstimated: estimated,
    liters: liters,
    cost: cost,
    isFullTank: full,
    createdAt: d,
    updatedAt: d,
  );
}

MaintenanceRecord maintenance(DateTime date, {double? mileage}) {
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
      expect(intervals.single.start!.liters, 3);
      expect(intervals.single.kmPerLiter, 30);
    });
  });

  group('満タンからの距離で入力した記録', () {
    test('前の満タンの記録が無くても、その 1 件だけで区間になる', () {
      final intervals =
          computeFuelIntervals([fuel(1210, 7, trip: 210, estimated: true)]);
      expect(intervals.single.start, isNull);
      expect(intervals.single.distanceKm, 210);
      expect(intervals.single.startMileage, 1000);
      expect(intervals.single.kmPerLiter, 30);
    });

    test('給油を 1 回記録し忘れて走行距離の差が大きくても、入力した距離で求める', () {
      final intervals = computeFuelIntervals([
        fuel(1000, 12),
        // 1000 → 1400 のあいだの満タンを記録し忘れた
        fuel(1600, 7, trip: 210, estimated: true),
      ]);
      expect(intervals.single.kmPerLiter, 30);
    });

    test('満タンでない給油の量は、次の満タンの給油量に足す', () {
      final intervals = computeFuelIntervals([
        fuel(1210, 7, trip: 210, estimated: true),
        fuel(1210, 3, full: false, estimated: true),
        fuel(1510, 7, trip: 300, estimated: true),
      ]);
      expect(intervals.map((i) => i.liters), [7, 10]);
      expect(intervals.last.kmPerLiter, 30);
    });

    test('100 m の位まで入力した距離は、丸めずに燃費に使う', () {
      final intervals =
          computeFuelIntervals([fuel(1210, 7, trip: 210.7, estimated: true)]);
      expect(intervals.single.distanceKm, 210.7);
      expect(intervals.single.kmPerLiter, closeTo(30.1, 1e-9));
    });

    test('走行距離を 100 m の位まで入力した記録は、差を 100 m の位まで求める', () {
      final d = DateTime(2026, 1, 1);
      FuelRecord at(double mileage, int dayOffset) => FuelRecord(
            id: 'f$mileage',
            bikeId: 'b',
            date: d.add(Duration(days: dayOffset)),
            mileage: mileage,
            liters: 10,
            createdAt: d,
            updatedAt: d,
          );
      // 小数のまま引くと 300.29999999999995 になる
      final intervals = computeFuelIntervals([at(1000.2, 0), at(1300.5, 1)]);
      expect(intervals.single.distanceKm, 300.3);
      expect(intervals.single.startMileage, 1000.2);
    });

    test('走行距離で入力した記録の次なら、入力した距離で求める', () {
      final intervals = computeFuelIntervals([
        fuel(1000, 12),
        fuel(1300, 10, trip: 290, estimated: true),
      ]);
      expect(intervals.single.distanceKm, 290);
    });

    test('走行距離が推定値の記録から、走行距離で入力した記録までは区間にしない', () {
      final intervals = computeFuelIntervals([
        fuel(1210, 7, trip: 210, estimated: true),
        fuel(1900, 10),
        fuel(2200, 10),
      ]);
      expect(intervals.map((i) => i.end.mileage), [1210, 2200]);
    });

    test('日付で前後を分けるとき、始まりの給油が無い区間は後に入れない', () {
      final intervals =
          computeFuelIntervals([fuel(1210, 7, trip: 210, estimated: true)]);
      final c =
          compareFuelEconomy(maintenance(DateTime(2026, 1, 5)), intervals);
      expect(c.before, isEmpty);
      expect(c.after, isEmpty);
    });
  });

  group('compareFuelRecords', () {
    final day = DateTime(2026, 3, 1);

    test('走行距離が同じ同じ日の記録は、後から入力した記録でも時刻の早いほうを前に並べる', () {
      final evening = fuel(1000, 3, date: day, minuteOfDay: 18 * 60, id: 'e');
      final morning = FuelRecord(
        id: 'm',
        bikeId: 'b',
        date: day,
        minuteOfDay: 9 * 60 + 5,
        mileage: 1000,
        liters: 3,
        createdAt: day.add(const Duration(hours: 20)),
        updatedAt: day,
      );
      final sorted = [evening, morning]..sort(compareFuelRecords);
      expect(sorted.map((r) => r.id), ['m', 'e']);
    });

    test('時刻が無い記録は、同じ日の時刻がある記録より前に並べる', () {
      final timed = fuel(1000, 3, date: day, minuteOfDay: 1, id: 'timed');
      final untimed = fuel(1000, 3, date: day, id: 'untimed');
      final sorted = [timed, untimed]..sort(compareFuelRecords);
      expect(sorted.map((r) => r.id), ['untimed', 'timed']);
    });

    test('時刻が早くても、走行距離が大きい記録は後に並べる', () {
      final morning = fuel(1200, 3, date: day, minuteOfDay: 9 * 60, id: 'm');
      final evening = fuel(1000, 3, date: day, minuteOfDay: 18 * 60, id: 'e');
      final sorted = [morning, evening]..sort(compareFuelRecords);
      expect(sorted.map((r) => r.id), ['e', 'm']);
    });
  });

  group('estimateFuelMileage', () {
    final day = DateTime(2026, 3, 1);

    test('同じ日の記録は時刻で前後を分ける。前の時刻の満タンに距離を足し、後の時刻の記録より大きくしない', () {
      final others = [
        fuel(1000, 10, date: day, minuteOfDay: 8 * 60),
        fuel(1150, 10, date: day, minuteOfDay: 17 * 60),
      ];
      // 8:00 と 17:00 のあいだ：8:00 の満タンに足す
      expect(
        estimateFuelMileage(
            others: others,
            bikeMileage: 1150,
            date: day,
            minuteOfDay: 12 * 60,
            tripDistance: 100),
        1100,
      );
      // 足した値が 17:00 の記録を超えるときは、17:00 の記録の値にする
      expect(
        estimateFuelMileage(
            others: others,
            bikeMileage: 1150,
            date: day,
            minuteOfDay: 12 * 60,
            tripDistance: 210),
        1150,
      );
      // 17:00 より後：17:00 の満タンに足す
      expect(
        estimateFuelMileage(
            others: others,
            bikeMileage: 1150,
            date: day,
            minuteOfDay: 20 * 60,
            tripDistance: 100),
        1250,
      );
    });

    test('前の満タンの記録の走行距離に、満タンからの距離を足す', () {
      expect(
        estimateFuelMileage(
          others: [
            fuel(1000, 10, date: DateTime(2026, 2, 1)),
            fuel(1100, 3, full: false, date: DateTime(2026, 2, 10)),
          ],
          bikeMileage: 1100,
          date: day,
          tripDistance: 210,
        ),
        1210,
      );
    });

    test('100 m の位まである距離は、丸めずに足す', () {
      final others = [fuel(1000, 10, date: DateTime(2026, 2, 1))];
      expect(
        estimateFuelMileage(
            others: others, bikeMileage: 1000, date: day, tripDistance: 210.4),
        1210.4,
      );
    });

    test('給油記録が無ければバイクの走行距離', () {
      expect(
        estimateFuelMileage(
            others: [], bikeMileage: 5000, date: day, tripDistance: 210),
        5000,
      );
    });

    test('最新の記録になるときは、バイクの走行距離より小さくしない', () {
      expect(
        estimateFuelMileage(
          others: [fuel(1000, 10, date: DateTime(2026, 2, 1))],
          bikeMileage: 1400,
          date: day,
          tripDistance: 210,
        ),
        1400,
      );
    });

    test('満タンでない給油は、それまでの記録の走行距離の最大値とバイクの走行距離の大きいほう', () {
      final others = [fuel(1000, 10, date: DateTime(2026, 2, 1))];
      expect(estimateFuelMileage(others: others, bikeMileage: 900, date: day),
          1000);
      expect(estimateFuelMileage(others: others, bikeMileage: 1150, date: day),
          1150);
    });

    test('後の日付の記録があるときは、その走行距離より大きくしない', () {
      expect(
        estimateFuelMileage(
          others: [
            fuel(1000, 10, date: DateTime(2026, 2, 1)),
            fuel(1150, 10, date: DateTime(2026, 3, 10)),
          ],
          bikeMileage: 1150,
          date: day,
          tripDistance: 210,
        ),
        1150,
      );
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
      expect(c.after.map((i) => i.startMileage), [2000]);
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
      expect(c.after.map((i) => i.startMileage), [1600, 2000]);
    });

    test('前後それぞれ記録に近い区間を最大 3 件使う', () {
      final many = computeFuelIntervals(
          [for (var i = 0; i <= 8; i++) fuel(1000 + i * 100, 4)]);
      final c =
          compareFuelEconomy(maintenance(DateTime(2026), mileage: 1500), many);
      expect(c.before.map((i) => i.end.mileage), [1500, 1400, 1300]);
      expect(c.after.map((i) => i.startMileage), [1500, 1600, 1700]);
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
