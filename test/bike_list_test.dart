import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moto_note/core/database/app_database.dart';
import 'package:moto_note/core/providers/database_provider.dart';
import 'package:moto_note/features/bikes/providers/bike_provider.dart';
import 'package:moto_note/features/bikes/screens/bike_list_screen.dart';
import 'package:moto_note/features/maintenance/providers/maintenance_provider.dart';
import 'package:moto_note/models/bike.dart';
import 'package:moto_note/models/maintenance_record.dart';

void main() {
  // テストごとに DB を作り直すため、同じ DB クラスを複数開いた警告を抑える
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;

  Future<Bike> createBike(String name, double mileage) {
    return BikeRepository(db).createBike(Bike(
      id: '',
      name: name,
      model: 'NC42',
      currentMileage: mileage,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ));
  }

  Future<void> record(Bike bike, String categoryId, DateTime date, double mileage) {
    return MaintenanceRepository(db).saveRecord(MaintenanceRecord(
      id: '',
      bikeId: bike.id,
      categoryId: categoryId,
      date: date,
      mileage: mileage,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ));
  }

  Future<void> pumpList(WidgetTester tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: const MaterialApp(home: BikeListScreen()),
    ));
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  setUp(() => db = AppDatabase(NativeDatabase.memory()));

  // 画面を外して監視クエリを止めてから DB を閉じる。
  // db.close を待つと終わらないため（maintenance_screens_test と同じ）、閉じる処理は待たずに投げる
  Future<void> closeDb(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    unawaited(db.close());
  }

  testWidgets('記録があるバイクには、最後の記録日と最も急ぐ次のメンテナンスを出す', (tester) async {
    await tester.runAsync(() async {
      final bike = await createBike('CB400SF', 12500);
      // オイル交換（3,000km ごと）は 12,000km で過ぎている
      await record(bike, 'default-oil', DateTime(2026, 9, 1), 9000);
      // 「その他」は間隔が無いので次回は出ないが、最後の記録日はこちら
      await record(bike, 'default-other', DateTime(2026, 11, 20), 12400);
    });
    await pumpList(tester);

    expect(find.text('最終: 2026/11/20'), findsOneWidget);
    expect(find.textContaining('次回: オイル交換（500km 超過'), findsOneWidget);
    await closeDb(tester);
  });

  testWidgets('走行距離が次回の目安距離を超えた項目は、「確認した」を押すまでホームの上部に出す', (tester) async {
    await tester.runAsync(() async {
      final bike = await createBike('CB400SF', 12500);
      await record(bike, 'default-oil', DateTime(2026, 9, 1), 9000);
      await MaintenanceRepository(db)
          .setMileageOverdue(bike.id, 'default-oil', DateTime(2026, 12, 1));
    });
    await pumpList(tester);

    expect(find.text('走行距離がメンテナンス項目の次回の目安距離を超えました'), findsOneWidget);
    expect(find.text('CB400SF：オイル交換（500km 超過）'), findsOneWidget);

    await tester.tap(find.text('確認した'));
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('走行距離がメンテナンス項目の次回の目安距離を超えました'), findsNothing);
    // 確認したあとも、カードの「次回」は過ぎていることが分かる表示のまま
    expect(find.textContaining('500km 超過'), findsOneWidget);
    await closeDb(tester);
  });

  testWidgets('記録が無いバイクには、最終も次回も出さない', (tester) async {
    await tester.runAsync(() => createBike('セロー', 3000));
    await pumpList(tester);

    expect(find.text('セロー'), findsOneWidget);
    expect(find.textContaining('最終:'), findsNothing);
    expect(find.textContaining('次回:'), findsNothing);
    await closeDb(tester);
  });
}
