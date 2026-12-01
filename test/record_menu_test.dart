import 'dart:async';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moto_note/core/database/app_database.dart';
import 'package:moto_note/core/providers/database_provider.dart';
import 'package:moto_note/core/router/app_router.dart';
import 'package:moto_note/features/bikes/providers/bike_provider.dart';
import 'package:moto_note/features/fuel/providers/fuel_provider.dart';
import 'package:moto_note/features/maintenance/providers/maintenance_provider.dart';
import 'package:moto_note/features/settings/providers/main_bike_provider.dart';
import 'package:moto_note/features/shell/record_kind.dart';
import 'package:moto_note/features/shell/record_usage.dart';
import 'package:moto_note/models/bike.dart';
import 'package:moto_note/models/fuel_record.dart';
import 'package:moto_note/models/maintenance_record.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('orderRecordKinds', () {
    test('直近の件数が多い順に並べる', () {
      expect(
        orderRecordKinds({
          RecordKind.maintenance: 5,
          RecordKind.fuel: 2,
          RecordKind.rideLog: 3,
        }),
        [RecordKind.maintenance, RecordKind.rideLog, RecordKind.fuel],
      );
    });

    test('件数が同じなら移動ログ・給油・メンテナンスの順', () {
      expect(orderRecordKinds({}),
          [RecordKind.rideLog, RecordKind.fuel, RecordKind.maintenance]);
      expect(
        orderRecordKinds({RecordKind.fuel: 1, RecordKind.maintenance: 1}),
        [RecordKind.fuel, RecordKind.maintenance, RecordKind.rideLog],
      );
    });
  });

  group('RecordUsageRepository', () {
    late AppDatabase db;
    late Bike older;
    late Bike newer;

    Bike newBike(String name, DateTime createdAt) => Bike(
          id: '',
          name: name,
          model: '',
          currentMileage: 1000,
          createdAt: createdAt,
          updatedAt: createdAt,
        );

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      final bikes = BikeRepository(db);
      older = await bikes.createBike(newBike('セロー', DateTime(2026, 1, 1)));
      newer = await bikes.createBike(newBike('CB400SF', DateTime(2026, 6, 1)));
      // 登録日時は保存した時点になるため、どちらが後に登録したか分かるよう直接書き換える
      for (final (bike, createdAt) in [
        (older, DateTime(2026, 1, 1)),
        (newer, DateTime(2026, 6, 1)),
      ]) {
        await (db.update(db.bikes)..where((t) => t.id.equals(bike.id)))
            .write(BikesCompanion(createdAt: Value(createdAt)));
      }
    });

    tearDown(() => db.close());

    Future<FuelRecord> addFuel(String bikeId, DateTime createdAt) async {
      final saved = await FuelRepository(db).saveRecord(FuelRecord(
        id: '',
        bikeId: bikeId,
        date: createdAt,
        mileage: 2000,
        liters: 10,
        createdAt: createdAt,
        updatedAt: createdAt,
      ));
      // 保存時刻は保存した時点になるため、作成日時を直接書き換える
      await (db.update(db.fuelRecords)..where((t) => t.id.equals(saved.id)))
          .write(FuelRecordsCompanion(createdAt: Value(createdAt)));
      return saved;
    }

    test('記録が無ければ件数は 0 で、最後に登録したバイクを選ぶ', () async {
      final usage = await RecordUsageRepository(db).load();
      expect(usage.recentCounts.values, everyElement(0));
      expect(usage.defaultBikeId, newer.id);
    });

    test('直近 30 日の件数を数え、直前に記録したバイクを選ぶ', () async {
      final now = DateTime(2026, 12, 2, 12);
      await addFuel(newer.id, now.subtract(const Duration(days: 40)));
      await addFuel(older.id, now.subtract(const Duration(days: 10)));
      await addFuel(older.id, now.subtract(const Duration(days: 1)));

      final category = (await MaintenanceRepository(db).getCategories()).first;
      await MaintenanceRepository(db).saveRecord(MaintenanceRecord(
        id: '',
        bikeId: newer.id,
        categoryId: category.id,
        date: now,
        createdAt: now,
        updatedAt: now,
      ));
      // メンテナンス記録の作成日時は保存した時点（テストの実行時刻）になる。
      // 直近 30 日に入るよう、基準の時刻より後ろにずらしておく
      await db.update(db.maintenanceRecords).write(MaintenanceRecordsCompanion(
          createdAt: Value(now.add(const Duration(hours: 1)))));

      final usage = await RecordUsageRepository(db).load(now: now);
      expect(usage.recentCounts[RecordKind.fuel], 2);
      expect(usage.recentCounts[RecordKind.maintenance], 1);
      expect(usage.defaultBikeId, newer.id);
    });
  });

  group('メインのバイク', () {
    late AppDatabase db;
    late Bike main;
    late Bike other;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      final bikes = BikeRepository(db);
      Bike bike(String name) => Bike(
            id: '',
            name: name,
            model: '',
            currentMileage: 1000,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
      main = await bikes.createBike(bike('CB400SF'));
      other = await bikes.createBike(bike('セロー'));
      // 直前の記録はもう 1 台の方
      await FuelRepository(db).saveRecord(FuelRecord(
        id: '',
        bikeId: other.id,
        date: DateTime.now(),
        mileage: 2000,
        liters: 10,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
    });

    tearDown(() => db.close());

    test('設定していれば、直前に記録したバイクより優先して選ぶ', () async {
      final repo = RecordUsageRepository(db);
      expect((await repo.load()).defaultBikeId, other.id);
      expect((await repo.load(mainBikeId: main.id)).defaultBikeId, main.id);
    });

    test('削除したバイクを設定していたら、設定していないものとして扱う', () async {
      await BikeRepository(db).deleteBike(main.id);
      final usage = await RecordUsageRepository(db).load(mainBikeId: main.id);
      expect(usage.defaultBikeId, other.id);
    });

    test('設定を保存し、設定しない状態に戻せる', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(mainBikeProvider.notifier);
      expect(await container.read(mainBikeProvider.future), isNull);

      await notifier.set(main.id);
      expect(container.read(mainBikeProvider).value, main.id);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('mainBikeId'), main.id);

      await notifier.set(null);
      expect(container.read(mainBikeProvider).value, isNull);
      expect(prefs.getString('mainBikeId'), isNull);
    });
  });

  group('バイクの登録の入口', () {
    testWidgets('バイクが 0 件なら入口を出し、登録するとホームに進む', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final container = ProviderContainer(overrides: [
        appDatabaseProvider.overrideWithValue(db),
      ]);
      final router = container.read(routerProvider);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ));
      await _settle(tester);

      expect(find.text('MotoNote へようこそ'), findsOneWidget);
      expect(find.text('ホーム'), findsNothing);

      // 登録フォームの代わりに、DB へ直接バイクを入れる
      await tester.runAsync(() => BikeRepository(db).createBike(Bike(
            id: '',
            name: 'CB400SF',
            model: 'NC42',
            currentMileage: 9000,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          )));
      await _settle(tester);

      expect(find.text('マイバイク'), findsOneWidget);
      expect(find.text('ホーム'), findsOneWidget);
      expect(find.byTooltip('記録する'), findsOneWidget);

      // ＋ を押すと記録の種類が開く。記録が無いので移動ログ・給油・メンテナンスの順
      await tester.tap(find.byTooltip('記録する'));
      await _settle(tester);
      final labels = ['移動ログ（準備中）', '給油', 'メンテナンス'];
      final ys = [for (final l in labels) tester.getCenter(find.text(l)).dy];
      // よく使う種類ほど ＋ の近く（下）に来る
      expect(ys[0], greaterThan(ys[1]));
      expect(ys[1], greaterThan(ys[2]));

      await tester.tap(find.text('給油'));
      await _settle(tester);
      expect(find.text('給油を記録'), findsWidgets);

      await tester.pumpWidget(const SizedBox());
      container.dispose();
      await tester.pump(const Duration(seconds: 1));
      unawaited(db.close());
    });
  });
}

/// drift の監視クエリは実際の非同期処理で結果を返すため、fake async の外で少し待ってから描画する
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}
