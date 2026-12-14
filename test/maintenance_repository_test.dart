import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moto_note/core/database/app_database.dart';
import 'package:moto_note/features/bikes/providers/bike_provider.dart';
import 'package:moto_note/features/maintenance/providers/maintenance_provider.dart';
import 'package:moto_note/models/bike.dart';
import 'package:moto_note/models/maintenance_record.dart';

void main() {
  late AppDatabase db;
  late BikeRepository bikes;
  late MaintenanceRepository maintenance;
  late Bike bike;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    bikes = BikeRepository(db);
    maintenance = MaintenanceRepository(db);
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

  MaintenanceRecord newRecord({double? mileage, String? comment, WorkType workType = WorkType.shop, String? shopName}) {
    final now = DateTime.now();
    return MaintenanceRecord(
      id: '',
      bikeId: bike.id,
      categoryId: 'default-oil',
      date: DateTime(2026, 5, 1, 15, 30),
      mileage: mileage,
      workType: workType,
      shopName: shopName,
      cost: 5500,
      comment: comment,
      createdAt: now,
      updatedAt: now,
    );
  }

  test('初期のメンテナンス項目が入っている', () async {
    final categories = await maintenance.getCategories();
    expect(categories.first.name, 'オイル交換');
    expect(categories.first.intervalKm, 3000);
    expect(categories.where((c) => c.isCustomPart).single.name, 'カスタム');
  });

  test('記録を保存すると、日付は日単位になり、感想は別テーブルに入る', () async {
    final saved = await maintenance.saveRecord(newRecord(mileage: 10500, comment: '  吹けが軽くなった '));

    final loaded = (await maintenance.getRecords(bikeId: bike.id)).single;
    expect(loaded.id, saved.id);
    expect(loaded.date, DateTime(2026, 5, 1));
    expect(loaded.comment, '吹けが軽くなった');

    final commentRows = await db.select(db.maintenanceComments).get();
    expect(commentRows.single.recordId, saved.id);
  });

  test('記録の走行距離が大きいときだけバイクの走行距離を更新する', () async {
    await maintenance.saveRecord(newRecord(mileage: 9000));
    expect((await bikes.getBike(bike.id))!.currentMileage, 10000);

    await maintenance.saveRecord(newRecord(mileage: 10800));
    expect((await bikes.getBike(bike.id))!.currentMileage, 10800);

    // 100 m の位まで保存し、バイクの走行距離も同じ値にする
    await maintenance.saveRecord(newRecord(mileage: 10800.5));
    // 一覧は走行距離の大きい順
    final records = await maintenance.getRecords(bikeId: bike.id);
    expect(records.first.mileage, 10800.5);
    expect((await bikes.getBike(bike.id))!.currentMileage, 10800.5);
  });

  test('セルフに変えるとショップ名は保存しない。感想を空にすると感想を消す', () async {
    final saved = await maintenance.saveRecord(
      newRecord(shopName: 'バイクショップ', comment: 'よかった'),
    );
    await maintenance.saveRecord(MaintenanceRecord(
      id: saved.id,
      bikeId: saved.bikeId,
      categoryId: saved.categoryId,
      date: saved.date,
      workType: WorkType.self,
      shopName: 'バイクショップ',
      comment: '',
      createdAt: saved.createdAt,
      updatedAt: saved.updatedAt,
    ));

    final loaded = (await maintenance.getRecords(bikeId: bike.id)).single;
    expect(loaded.workType, WorkType.self);
    expect(loaded.shopName, isNull);
    expect(loaded.comment, isNull);
    expect(await db.select(db.maintenanceComments).get(), isEmpty);
  });

  test('バイクを削除すると記録と感想も消える', () async {
    await maintenance.saveRecord(newRecord(comment: 'メモ'));
    await bikes.deleteBike(bike.id);

    expect(await db.select(db.maintenanceRecords).get(), isEmpty);
    expect(await db.select(db.maintenanceComments).get(), isEmpty);
  });

  test('記録がある項目は削除できず、無い項目は削除できる', () async {
    await maintenance.saveRecord(newRecord());
    expect(() => maintenance.deleteCategory('default-oil'),
        throwsA(isA<CategoryInUseException>()));

    final added = await maintenance.addCategory(name: 'フォークオイル交換', intervalKm: 20000);
    expect(added.sortOrder, greaterThan(10));
    await maintenance.deleteCategory(added.id);
    expect((await maintenance.getCategories()).any((c) => c.id == added.id), isFalse);
  });
}
