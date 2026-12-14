import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:moto_note/core/database/app_database.dart';
import 'package:moto_note/core/providers/database_provider.dart';
import 'package:moto_note/core/router/app_router.dart';
import 'package:moto_note/features/bikes/providers/bike_provider.dart';
import 'package:moto_note/core/utils/distance.dart';
import 'package:moto_note/features/fuel/providers/fuel_provider.dart';
import 'package:moto_note/features/maintenance/providers/maintenance_provider.dart';
import 'package:moto_note/features/maintenance/reminder_scheduler.dart';
import 'package:moto_note/models/bike.dart';
import 'package:moto_note/models/fuel_record.dart';

import 'reminder_scheduler_test.dart' show FakeNotifier;

void main() {
  // テストごとに DB を作り直すため、同じ DB クラスを複数開いた警告を抑える
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late Bike bike;
  late ProviderContainer container;

  Future<void> openApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.runAsync(() async {
      bike = await BikeRepository(db).createBike(Bike(
        id: '',
        name: 'CB400SF',
        model: 'NC42',
        currentMileage: 10000,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
    });
    container = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      reminderSchedulerProvider.overrideWith((ref) => ReminderScheduler(
            bikes: ref.watch(bikeRepositoryProvider),
            maintenance: ref.watch(maintenanceRepositoryProvider),
            notifier: FakeNotifier(),
            followUp: () async =>
                const MileageFollowUp(days: 3, hour: 9, minute: 0),
          )),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: container.read(routerProvider)),
    ));
  }

  Future<void> openNewForm(WidgetTester tester) async {
    container.read(routerProvider).push('/fuel/new?bikeId=${bike.id}');
    await _settle(tester);
  }

  Future<List<FuelRecord>> records(WidgetTester tester) async {
    late List<FuelRecord> result;
    await tester.runAsync(
        () async => result = await FuelRepository(db).getRecords(bike.id));
    return result;
  }

  testWidgets('満タンからの距離だけで給油を記録でき、次に開いたときも同じ入力のしかたになる', (tester) async {
    await openApp(tester);
    await openNewForm(tester);

    // 最初は走行距離で入力する
    expect(find.widgetWithText(TextFormField, '走行距離 *'), findsOneWidget);
    await tester.tap(find.text('満タンからの距離'));
    await _settle(tester);
    expect(find.widgetWithText(TextFormField, '走行距離 *'), findsNothing);

    // 距離を入れずに保存するとエラー
    await tester.enterText(find.widgetWithText(TextFormField, '給油量 *'), '7');
    await tester.tap(find.text('保存'));
    await _settle(tester);
    expect(find.text('満タンからの距離を入力してください'), findsOneWidget);

    await tester.enterText(
        find.widgetWithText(TextFormField, '満タンからの距離 *'), '210');
    await _settle(tester);
    // 給油記録が 1 件も無いので、走行距離にはバイクの走行距離が入る
    await tester.tap(find.text('保存'));
    await _settle(tester);

    final first = (await records(tester)).single;
    expect(first.tripDistance, 210);
    expect(first.isMileageEstimated, isTrue);
    expect(first.mileage, 10000);

    // 2 回目は満タンからの距離の入力で開き、前の満タンの走行距離に足す
    await openNewForm(tester);
    expect(find.widgetWithText(TextFormField, '満タンからの距離 *'), findsOneWidget);
    await tester.enterText(
        find.widgetWithText(TextFormField, '満タンからの距離 *'), '180');
    await tester.enterText(find.widgetWithText(TextFormField, '給油量 *'), '6');
    await _settle(tester);
    expect(find.textContaining('走行距離は約 10,180km として記録します'), findsOneWidget);
    await tester.tap(find.text('保存'));
    await _settle(tester);

    final all = await records(tester);
    expect(all.map((r) => r.mileage), [10180, 10000]);
    late Bike saved;
    await tester.runAsync(
        () async => saved = (await BikeRepository(db).getBike(bike.id))!);
    expect(saved.currentMileage, 10180);
  });

  testWidgets('満タンからの距離は小数第 1 位まで入力でき、そのまま保存する', (tester) async {
    await openApp(tester);
    await openNewForm(tester);
    await tester.tap(find.text('満タンからの距離'));
    await _settle(tester);

    final trip = find.widgetWithText(TextFormField, '満タンからの距離 *');
    expect(
      tester
          .widget<TextField>(
              find.descendant(of: trip, matching: find.byType(TextField)))
          .keyboardType,
      const TextInputType.numberWithOptions(decimal: true),
    );
    // 小数第 2 位は受け付けない
    await tester.enterText(trip, '210.55');
    await _settle(tester);
    expect(find.widgetWithText(TextFormField, '210.55'), findsNothing);

    await tester.enterText(trip, '210.5');
    await tester.enterText(find.widgetWithText(TextFormField, '給油量 *'), '7');
    await _settle(tester);
    await tester.tap(find.text('保存'));
    await _settle(tester);

    final record = (await records(tester)).single;
    expect(record.tripDistance, 210.5);

    // 編集で開くと、保存した小数のまま入力欄に入る
    container.read(routerProvider).push('/fuel/${record.id}/edit');
    await _settle(tester);
    expect(find.widgetWithText(TextFormField, '210.5'), findsOneWidget);
  });

  testWidgets('走行距離は小数第 1 位まで入力でき、そのまま保存する', (tester) async {
    await openApp(tester);
    await openNewForm(tester);

    final mileage = find.widgetWithText(TextFormField, '走行距離 *');
    expect(
      tester
          .widget<TextField>(
              find.descendant(of: mileage, matching: find.byType(TextField)))
          .keyboardType,
      const TextInputType.numberWithOptions(decimal: true),
    );
    await tester.enterText(mileage, '10210.5');
    await tester.enterText(find.widgetWithText(TextFormField, '給油量 *'), '7');
    await _settle(tester);
    await tester.tap(find.text('保存'));
    await _settle(tester);

    final record = (await records(tester)).single;
    expect(record.mileage, 10210.5);
    expect(record.isMileageEstimated, isFalse);

    // 編集で開くと、保存した小数のまま入力欄に入る
    container.read(routerProvider).push('/fuel/${record.id}/edit');
    await _settle(tester);
    expect(find.widgetWithText(TextFormField, '10210.5'), findsOneWidget);
  });

  test('給油記録の距離は、整数なら小数点以下を付けずに表示する', () {
    expect(formatDistanceKm(210.5), '210.5');
    expect(formatDistanceKm(210), '210');
    expect(formatDistanceKm(1210.5), '1,210.5');
    expect(formatDistanceKmInput(1210.5), '1210.5');
    expect(formatDistanceKmInput(1210), '1210');
  });

  testWidgets('満タンでない給油は距離を入力せず、満タンからの距離を持たない', (tester) async {
    await openApp(tester);
    await openNewForm(tester);
    await tester.tap(find.text('満タンからの距離'));
    await _settle(tester);
    await tester.tap(find.byType(Switch));
    await _settle(tester);
    expect(find.widgetWithText(TextFormField, '満タンからの距離 *'), findsNothing);

    await tester.enterText(find.widgetWithText(TextFormField, '給油量 *'), '3');
    await tester.tap(find.text('保存'));
    await _settle(tester);

    final record = (await records(tester)).single;
    expect(record.isFullTank, isFalse);
    expect(record.tripDistance, isNull);
    expect(record.isMileageEstimated, isTrue);
    expect(record.mileage, 10000);
  });

  testWidgets('新しく記録すると今の時刻が入り、時刻の欄で選び直した時刻を保存する', (tester) async {
    await openApp(tester);
    await openNewForm(tester);

    final before = TimeOfDay.now();
    expect(find.text('時刻'), findsOneWidget);
    expect(find.text('未入力'), findsNothing);

    await tester.enterText(find.widgetWithText(TextFormField, '給油量 *'), '5');
    await tester.tap(find.text('保存'));
    await _settle(tester);
    final first = (await records(tester)).single;
    final after = TimeOfDay.now();
    expect(
        first.minuteOfDay,
        inInclusiveRange(
            before.hour * 60 + before.minute, after.hour * 60 + after.minute));

    // 編集で時刻の欄を押すと時刻を選ぶ画面が出て、選んだ時刻を保存する
    container.read(routerProvider).push('/fuel/${first.id}/edit');
    await _settle(tester);
    await tester.tap(find.text('時刻'));
    await _settle(tester);
    // 時刻を選ぶ画面を、キーボードで入力する形に切り替えて 7:05 を入れる
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await _settle(tester);
    final fields = find.descendant(
        of: find.byType(TimePickerDialog), matching: find.byType(TextField));
    await tester.enterText(fields.at(0), '7');
    await tester.enterText(fields.at(1), '05');
    await tester.tap(find.text('OK'));
    await _settle(tester);
    expect(find.text('7:05'), findsOneWidget);
    await tester.tap(find.text('保存'));
    await _settle(tester);
    expect((await records(tester)).single.minuteOfDay, 7 * 60 + 5);
  });

  testWidgets('時刻が無い記録は、編集で時刻を選ばなければ時刻が無いまま保存し、一覧には日付だけを出す', (tester) async {
    await openApp(tester);
    late FuelRecord saved;
    await tester.runAsync(() async {
      final now = DateTime.now();
      saved = await FuelRepository(db).saveRecord(FuelRecord(
        id: '',
        bikeId: bike.id,
        date: DateTime(2026, 5, 1),
        mileage: 10100,
        liters: 7,
        createdAt: now,
        updatedAt: now,
      ));
    });

    container.read(routerProvider).push('/fuel/${saved.id}/edit');
    await _settle(tester);
    expect(find.text('未入力'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, '給油量 *'), '8');
    await tester.tap(find.text('保存'));
    await _settle(tester);

    final record = (await records(tester)).single;
    expect(record.liters, 8);
    expect(record.minuteOfDay, isNull);
  });

  testWidgets('編集では入力したときの入力のしかたで開き、距離を直すと走行距離も同じ差だけ動く', (tester) async {
    await openApp(tester);
    late FuelRecord saved;
    await tester.runAsync(() async {
      final now = DateTime.now();
      saved = await FuelRepository(db).saveRecord(FuelRecord(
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
    });

    container.read(routerProvider).push('/fuel/${saved.id}/edit');
    await _settle(tester);
    expect(find.widgetWithText(TextFormField, '210'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, '210'), '200');
    await _settle(tester);
    await tester.tap(find.text('保存'));
    await _settle(tester);

    final record = (await records(tester)).single;
    expect(record.tripDistance, 200);
    expect(record.mileage, 10200);
  });
}

/// drift の監視クエリの読み込み中はアニメーションが終わらないため、pumpAndSettle を使わない
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 300));
  }
}
