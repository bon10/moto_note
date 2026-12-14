import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moto_note/core/database/app_database.dart';
import 'package:moto_note/features/bikes/providers/bike_provider.dart';
import 'package:moto_note/features/fuel/providers/fuel_provider.dart';
import 'package:moto_note/features/ride_log/providers/ride_log_provider.dart';
import 'package:moto_note/models/fuel_record.dart';

/// スキーマ 6 の時点の表の定義。2026-12-12 に実機から取り出した DB（スキーマ 6）の定義を写した。
/// maintenance_categories と maintenance_records は、2026-12-13 に同じ DB の定義と一致することを確かめた
const _schema6 = [
  'CREATE TABLE "maintenance_categories" ("id" TEXT NOT NULL, "name" TEXT NOT NULL, "interval_km" INTEGER NULL, "interval_months" INTEGER NULL, "is_custom_part" INTEGER NOT NULL DEFAULT 0 CHECK ("is_custom_part" IN (0, 1)), "sort_order" INTEGER NOT NULL DEFAULT 0, PRIMARY KEY ("id"))',
  'CREATE TABLE "maintenance_records" ("id" TEXT NOT NULL, "bike_id" TEXT NOT NULL REFERENCES bikes (id) ON DELETE CASCADE, "category_id" TEXT NOT NULL REFERENCES maintenance_categories (id), "date" INTEGER NOT NULL, "mileage" INTEGER NULL, "work_type" TEXT NOT NULL, "shop_name" TEXT NULL, "cost" INTEGER NULL, "part_name" TEXT NULL, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, PRIMARY KEY ("id"))',
  'CREATE TABLE "bikes" ("id" TEXT NOT NULL, "name" TEXT NOT NULL, "manufacturer" TEXT NULL, "model" TEXT NOT NULL, "year" INTEGER NULL, "displacement" INTEGER NULL, "purchase_date" INTEGER NULL, "purchase_price" INTEGER NULL, "license_plate" TEXT NULL, "vin" TEXT NULL, "color" TEXT NULL, "current_mileage" INTEGER NOT NULL DEFAULT 0, "image_file_name" TEXT NULL, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, PRIMARY KEY ("id"))',
  'CREATE TABLE "ride_logs" ("id" TEXT NOT NULL, "bike_id" TEXT NOT NULL REFERENCES bikes (id) ON DELETE CASCADE, "status" TEXT NOT NULL, "started_at" INTEGER NOT NULL, "ended_at" INTEGER NULL, "distance_meters" REAL NOT NULL DEFAULT 0.0, "added_km" INTEGER NULL, "mileage_at_end" INTEGER NULL, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "departed_at" INTEGER NULL, PRIMARY KEY ("id"))',
  'CREATE TABLE "ride_stops" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "ride_log_id" TEXT NOT NULL REFERENCES ride_logs (id) ON DELETE CASCADE, "started_at" INTEGER NOT NULL, "ended_at" INTEGER NULL, "latitude" REAL NOT NULL, "longitude" REAL NOT NULL)',
  'CREATE TABLE "fuel_records" ("id" TEXT NOT NULL, "bike_id" TEXT NOT NULL REFERENCES bikes (id) ON DELETE CASCADE, "date" INTEGER NOT NULL, "mileage" INTEGER NOT NULL, "liters" REAL NOT NULL, "cost" INTEGER NULL, "is_full_tank" INTEGER NOT NULL DEFAULT 1 CHECK ("is_full_tank" IN (0, 1)), "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, PRIMARY KEY ("id"))',
];

/// スキーマ 6・7 の DB に入れておく行。バイク 1 台、保存した移動ログ 1 件と停車 1 回、給油記録 1 件、
/// メンテナンスの項目 1 件と記録 1 件
const _rows = [
  "INSERT INTO bikes (id, name, model, current_mileage, created_at, updated_at) "
      "VALUES ('b1', 'CB400SF', 'NC42', 12340, 0, 0)",
  "INSERT INTO ride_logs (id, bike_id, status, started_at, ended_at, added_km, mileage_at_end, created_at, updated_at) "
      "VALUES ('r1', 'b1', 'saved', 1000, 5000, 3, 12003, 0, 0)",
  "INSERT INTO maintenance_categories (id, name, interval_km) "
      "VALUES ('c1', 'オイル交換', 3000)",
  "INSERT INTO maintenance_records (id, bike_id, category_id, date, mileage, work_type, created_at, updated_at) "
      "VALUES ('m1', 'b1', 'c1', 86400, 12000, 'self', 0, 0)",
  "INSERT INTO ride_stops (ride_log_id, started_at, ended_at, latitude, longitude) "
      "VALUES ('r1', 2000, 3000, 33.5, 130.4)",
  "INSERT INTO fuel_records (id, bike_id, date, mileage, liters, cost, is_full_tank, created_at, updated_at) "
      "VALUES ('f1', 'b1', 86400, 12340, 10.5, 1800, 1, 0, 0)",
];

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('スキーマ 6 の DB を開くと、停車にメモの列が足され、すでにある停車はメモが空で残る', () async {
    final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
      for (final sql in [..._schema6, ..._rows]) {
        raw.execute(sql);
      }
      raw.execute('PRAGMA user_version = 6');
    }));
    addTearDown(db.close);
    final rides = RideLogRepository(db);

    final stop = (await rides.getStops('r1')).single;
    expect(stop.memo, '');
    expect(stop.latitude, 33.5);
    expect(stop.endedAt, DateTime.fromMillisecondsSinceEpoch(3000 * 1000));

    await rides.saveStopMemo(stop.id, 'クレープ');
    expect((await rides.getStops('r1')).single.memo, 'クレープ');
  });

  test('スキーマ 6 の DB を開くと、給油記録に 2 つの列が足され、すでにある給油記録は走行距離で入力した記録として残る', () async {
    final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
      for (final sql in [..._schema6, ..._rows]) {
        raw.execute(sql);
      }
      raw.execute('PRAGMA user_version = 6');
    }));
    addTearDown(db.close);
    final fuels = FuelRepository(db);

    final record = (await fuels.getRecords('b1')).single;
    expect(record.mileage, 12340);
    expect(record.liters, 10.5);
    expect(record.cost, 1800);
    expect(record.isFullTank, isTrue);
    expect(record.tripDistance, isNull);
    expect(record.isMileageEstimated, isFalse);
    // 走行距離は 100 m の位まで保存できる列になり、すでにある値は残る
    expect(await _columnType(db, 'fuel_records', 'mileage'), 'REAL');
    // 同じ DB で、停車のメモの列も足されている
    expect((await RideLogRepository(db).getStops('r1')).single.memo, '');

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 10);
  });

  test('スキーマ 6 の DB を開くと、バイク・メンテナンス記録・移動ログの走行距離が小数を保存できる列になり、すでにある値は残る',
      () async {
    final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
      for (final sql in [..._schema6, ..._rows]) {
        raw.execute(sql);
      }
      raw.execute('PRAGMA user_version = 6');
    }));
    addTearDown(db.close);
    final bikes = BikeRepository(db);

    expect(await _columnType(db, 'bikes', 'current_mileage'), 'REAL');
    expect(await _columnType(db, 'maintenance_records', 'mileage'), 'REAL');
    expect(await _columnType(db, 'ride_logs', 'added_km'), 'REAL');
    expect(await _columnType(db, 'ride_logs', 'mileage_at_end'), 'REAL');

    expect((await bikes.getBike('b1'))!.currentMileage, 12340);
    // この DB には感想の表（maintenance_comments）を作っていないため、記録は SQL で直接読む
    final record = await db
        .customSelect('SELECT mileage FROM maintenance_records')
        .getSingle();
    expect(record.read<double>('mileage'), 12000);
    final ride = (await RideLogRepository(db).getRide('r1'))!;
    expect(ride.addedKm, 3);
    expect(ride.mileageAtEnd, 12003);
    // バイクの表を作り直しても、バイクを参照する停車と給油記録は消えない
    expect(await RideLogRepository(db).getStops('r1'), hasLength(1));
    expect(await FuelRepository(db).getRecords('b1'), hasLength(1));

    await bikes.updateMileage('b1', 12340.5);
    expect((await bikes.getBike('b1'))!.currentMileage, 12340.5);
  });

  test('スキーマ 7 の DB を開くと、給油記録の列だけが足され、停車のメモは残る', () async {
    final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
      for (final sql in [..._schema6, ..._rows]) {
        raw.execute(sql);
      }
      // スキーマ 7 で足された列。この列を移行がもう一度足そうとすると、列の重複で DB を開けない
      raw.execute(
          "ALTER TABLE ride_stops ADD COLUMN memo TEXT NOT NULL DEFAULT ''");
      raw.execute("UPDATE ride_stops SET memo = 'クレープ'");
      raw.execute('PRAGMA user_version = 7');
    }));
    addTearDown(db.close);

    expect((await RideLogRepository(db).getStops('r1')).single.memo, 'クレープ');

    final record = (await FuelRepository(db).getRecords('b1')).single;
    expect(record.mileage, 12340);
    expect(record.tripDistance, isNull);
    expect(record.isMileageEstimated, isFalse);
  });

  test('スキーマ 8 の DB を開くと、走行距離と満タンからの距離が小数を保存できる列になり、すでにある値は残る', () async {
    final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
      for (final sql in [..._schema6, ..._rows]) {
        raw.execute(sql);
      }
      raw.execute(
          "ALTER TABLE ride_stops ADD COLUMN memo TEXT NOT NULL DEFAULT ''");
      // スキーマ 8 で足された列。trip_distance は整数の列だった
      raw.execute(
          'ALTER TABLE fuel_records ADD COLUMN trip_distance INTEGER NULL');
      raw.execute('ALTER TABLE fuel_records ADD COLUMN is_mileage_estimated '
          'INTEGER NOT NULL DEFAULT 0 CHECK ("is_mileage_estimated" IN (0, 1))');
      raw.execute('UPDATE fuel_records '
          'SET trip_distance = 210, is_mileage_estimated = 1');
      raw.execute('PRAGMA user_version = 8');
    }));
    addTearDown(db.close);
    final fuel = FuelRepository(db);

    final record = (await fuel.getRecords('b1')).single;
    expect(record.tripDistance, 210);
    expect(record.isMileageEstimated, isTrue);
    expect(record.mileage, 12340);
    expect(record.liters, 10.5);

    expect(await _columnType(db, 'fuel_records', 'trip_distance'), 'REAL');
    expect(await _columnType(db, 'fuel_records', 'mileage'), 'REAL');

    await fuel.saveRecord(FuelRecord(
      id: record.id,
      bikeId: record.bikeId,
      date: record.date,
      mileage: 12340.5,
      tripDistance: 210.5,
      isMileageEstimated: true,
      liters: record.liters,
      createdAt: record.createdAt,
      updatedAt: record.updatedAt,
    ));
    final saved = (await fuel.getRecords('b1')).single;
    expect(saved.tripDistance, 210.5);
    expect(saved.mileage, 12340.5);
  });

  test('スキーマ 6 の DB を開くと、給油記録に時刻の列が足され、すでにある給油記録は時刻が無いまま残る', () async {
    final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
      for (final sql in [..._schema6, ..._rows]) {
        raw.execute(sql);
      }
      raw.execute('PRAGMA user_version = 6');
    }));
    addTearDown(db.close);

    final record = (await FuelRepository(db).getRecords('b1')).single;
    expect(record.minuteOfDay, isNull);
    expect(record.mileage, 12340);
  });

  test('給油記録の表がスキーマ 9 の定義の DB を開くと、時刻の列が足され、すでにある給油記録は時刻が無いまま残り、時刻を保存できる',
      () async {
    final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
      for (final sql in [..._schema6, ..._rows]) {
        raw.execute(sql);
      }
      // 給油記録の表だけを、スキーマ 9 の定義（走行距離と満タンからの距離が小数の列）に作り直す。
      // 9 から 10 への移行は給油記録の表だけを変えるため、ほかの表はスキーマ 6 の定義のままにしている
      raw.execute('DROP TABLE fuel_records');
      raw.execute('CREATE TABLE "fuel_records" ("id" TEXT NOT NULL, '
          '"bike_id" TEXT NOT NULL REFERENCES bikes (id) ON DELETE CASCADE, '
          '"date" INTEGER NOT NULL, "mileage" REAL NOT NULL, '
          '"trip_distance" REAL NULL, '
          '"is_mileage_estimated" INTEGER NOT NULL DEFAULT 0 '
          'CHECK ("is_mileage_estimated" IN (0, 1)), '
          '"liters" REAL NOT NULL, "cost" INTEGER NULL, '
          '"is_full_tank" INTEGER NOT NULL DEFAULT 1 '
          'CHECK ("is_full_tank" IN (0, 1)), '
          '"created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, '
          'PRIMARY KEY ("id"))');
      raw.execute('INSERT INTO fuel_records (id, bike_id, date, mileage, '
          'trip_distance, is_mileage_estimated, liters, cost, is_full_tank, '
          'created_at, updated_at) '
          "VALUES ('f1', 'b1', 86400, 12340.5, 210.5, 1, 10.5, 1800, 1, 0, 0)");
      raw.execute('PRAGMA user_version = 9');
    }));
    addTearDown(db.close);
    final fuel = FuelRepository(db);

    final record = (await fuel.getRecords('b1')).single;
    expect(record.minuteOfDay, isNull);
    expect(record.mileage, 12340.5);
    expect(record.tripDistance, 210.5);
    expect(await _columnType(db, 'fuel_records', 'minute_of_day'), 'INTEGER');

    await fuel.saveRecord(FuelRecord(
      id: record.id,
      bikeId: record.bikeId,
      date: record.date,
      minuteOfDay: 7 * 60 + 45,
      mileage: record.mileage,
      tripDistance: record.tripDistance,
      isMileageEstimated: true,
      liters: record.liters,
      createdAt: record.createdAt,
      updatedAt: record.updatedAt,
    ));
    expect((await fuel.getRecords('b1')).single.minuteOfDay, 7 * 60 + 45);
  });
}

/// 開いた DB の表の列の型
Future<String> _columnType(AppDatabase db, String table, String column) async {
  final row = await db
      .customSelect("SELECT type FROM pragma_table_info('$table') "
          "WHERE name = '$column'")
      .getSingle();
  return row.read<String>('type');
}
