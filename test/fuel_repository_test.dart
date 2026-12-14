import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moto_note/core/database/app_database.dart';
import 'package:moto_note/features/bikes/providers/bike_provider.dart';
import 'package:moto_note/features/fuel/providers/fuel_provider.dart';
import 'package:moto_note/models/bike.dart';
import 'package:moto_note/models/fuel_record.dart';

void main() {
  late AppDatabase db;
  late BikeRepository bikes;
  late FuelRepository fuel;
  late Bike bike;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    bikes = BikeRepository(db);
    fuel = FuelRepository(db);
    final now = DateTime.now();
    bike = await bikes.createBike(Bike(
      id: '',
      name: 'CB400SF',
      model: 'NC42',
      currentMileage: 10000,
      createdAt: now,
      updatedAt: now,
    ));
  });

  tearDown(() => db.close());

  FuelRecord newRecord(int mileage, {bool full = true}) {
    final now = DateTime.now();
    return FuelRecord(
      id: '',
      bikeId: bike.id,
      date: DateTime(2026, 5, 1, 15, 30),
      mileage: mileage.toDouble(),
      liters: 10.5,
      cost: 1890,
      isFullTank: full,
      createdAt: now,
      updatedAt: now,
    );
  }

  test('保存した記録を読み出せる。日付は時刻を切り捨てる', () async {
    final saved = await fuel.saveRecord(newRecord(10300, full: false));
    final records = await fuel.getRecords(bike.id);
    expect(records.single.id, saved.id);
    expect(records.single.date, DateTime(2026, 5, 1));
    expect(records.single.liters, 10.5);
    expect(records.single.isFullTank, isFalse);
  });

  test('満タンからの距離と、走行距離が推定値かどうかを保存し、推定値でもバイクの走行距離を更新する', () async {
    final now = DateTime.now();
    await fuel.saveRecord(FuelRecord(
      id: '',
      bikeId: bike.id,
      date: DateTime(2026, 5, 1),
      mileage: 10210,
      tripDistance: 210,
      isMileageEstimated: true,
      liters: 7,
      createdAt: now,
      updatedAt: now,
    ));
    final record = (await fuel.getRecords(bike.id)).single;
    expect(record.tripDistance, 210);
    expect(record.isMileageEstimated, isTrue);
    expect((await bikes.getBike(bike.id))!.currentMileage, 10210);
  });

  test('走行距離を 100 m の位まで保存し、バイクの走行距離も同じ値に更新する', () async {
    final now = DateTime.now();
    await fuel.saveRecord(FuelRecord(
      id: '',
      bikeId: bike.id,
      date: DateTime(2026, 5, 1),
      mileage: 10300.6,
      liters: 7,
      createdAt: now,
      updatedAt: now,
    ));
    expect((await fuel.getRecords(bike.id)).single.mileage, 10300.6);
    expect((await bikes.getBike(bike.id))!.currentMileage, 10300.6);
  });

  test('走行距離で入力した記録は、満タンからの距離を持たず推定値でもない', () async {
    await fuel.saveRecord(newRecord(10300));
    final record = (await fuel.getRecords(bike.id)).single;
    expect(record.tripDistance, isNull);
    expect(record.isMileageEstimated, isFalse);
  });

  test('走行距離が増えたときだけバイクの走行距離を更新する', () async {
    await fuel.saveRecord(newRecord(10300));
    expect((await bikes.getBike(bike.id))!.currentMileage, 10300);
    await fuel.saveRecord(newRecord(9000));
    expect((await bikes.getBike(bike.id))!.currentMileage, 10300);
  });

  test('編集すると同じ記録を上書きする', () async {
    final saved = await fuel.saveRecord(newRecord(10300));
    final edited = FuelRecord(
      id: saved.id,
      bikeId: saved.bikeId,
      date: saved.date,
      mileage: saved.mileage,
      liters: 12,
      cost: saved.cost,
      isFullTank: saved.isFullTank,
      createdAt: saved.createdAt,
      updatedAt: saved.updatedAt,
    );
    await fuel.saveRecord(edited);
    final records = await fuel.getRecords(bike.id);
    expect(records.single.liters, 12);
  });

  test('バイクを削除すると給油記録も消える', () async {
    await fuel.saveRecord(newRecord(10300));
    await bikes.deleteBike(bike.id);
    expect(await fuel.getRecords(bike.id), isEmpty);
  });
}
