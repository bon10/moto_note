import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moto_note/core/database/app_database.dart';
import 'package:moto_note/features/ride_log/providers/ride_log_provider.dart';

/// スキーマ 6 の時点の表の定義。2026-12-12 に実機から取り出した DB（スキーマ 6）の定義を写した
const _schema6 = [
  'CREATE TABLE "bikes" ("id" TEXT NOT NULL, "name" TEXT NOT NULL, "manufacturer" TEXT NULL, "model" TEXT NOT NULL, "year" INTEGER NULL, "displacement" INTEGER NULL, "purchase_date" INTEGER NULL, "purchase_price" INTEGER NULL, "license_plate" TEXT NULL, "vin" TEXT NULL, "color" TEXT NULL, "current_mileage" INTEGER NOT NULL DEFAULT 0, "image_file_name" TEXT NULL, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, PRIMARY KEY ("id"))',
  'CREATE TABLE "ride_logs" ("id" TEXT NOT NULL, "bike_id" TEXT NOT NULL REFERENCES bikes (id) ON DELETE CASCADE, "status" TEXT NOT NULL, "started_at" INTEGER NOT NULL, "ended_at" INTEGER NULL, "distance_meters" REAL NOT NULL DEFAULT 0.0, "added_km" INTEGER NULL, "mileage_at_end" INTEGER NULL, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "departed_at" INTEGER NULL, PRIMARY KEY ("id"))',
  'CREATE TABLE "ride_stops" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "ride_log_id" TEXT NOT NULL REFERENCES ride_logs (id) ON DELETE CASCADE, "started_at" INTEGER NOT NULL, "ended_at" INTEGER NULL, "latitude" REAL NOT NULL, "longitude" REAL NOT NULL)',
];

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('スキーマ 6 の DB を開くと、停車にメモの列が足され、すでにある停車はメモが空で残る', () async {
    final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
      for (final sql in _schema6) {
        raw.execute(sql);
      }
      raw.execute("INSERT INTO bikes (id, name, model, created_at, updated_at) "
          "VALUES ('b1', 'CB400SF', 'NC42', 0, 0)");
      raw.execute(
          "INSERT INTO ride_logs (id, bike_id, status, started_at, ended_at, created_at, updated_at) "
          "VALUES ('r1', 'b1', 'saved', 1000, 5000, 0, 0)");
      raw.execute(
          "INSERT INTO ride_stops (ride_log_id, started_at, ended_at, latitude, longitude) "
          "VALUES ('r1', 2000, 3000, 33.5, 130.4)");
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
}
