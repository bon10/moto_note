import 'dart:async';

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
import 'package:moto_note/features/maintenance/providers/maintenance_provider.dart';
import 'package:moto_note/features/maintenance/reminder_scheduler.dart';
import 'package:moto_note/models/bike.dart';

import 'reminder_scheduler_test.dart' show FakeNotifier;

void main() {
  // テストごとに DB を作り直すため、同じ DB クラスを複数開いた警告を抑える
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('記録を作成すると詳細とバイク詳細に反映される', (tester) async {
    // 項目のドロップダウン（13 件）が画面内に収まる縦長の画面にする
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase(NativeDatabase.memory());
    final notifier = FakeNotifier();
    late Bike bike;
    await tester.runAsync(() async {
      bike = await BikeRepository(db).createBike(Bike(
        id: '',
        name: 'CB400SF',
        model: 'NC42',
        currentMileage: 9000,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
      // 後から登録したバイク。＋ ボタンは普段、直前に記録したバイク（記録が無ければ
      // 最後に登録したバイク）を選ぶため、バイク詳細から開いたときにこちらが選ばれないことを確かめる
      await BikeRepository(db).createBike(Bike(
        id: '',
        name: 'セロー',
        model: 'DG17J',
        currentMileage: 3000,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
    });

    final container = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      reminderSchedulerProvider.overrideWith((ref) => ReminderScheduler(
            bikes: ref.watch(bikeRepositoryProvider),
            maintenance: ref.watch(maintenanceRepositoryProvider),
            notifier: notifier,
            followUp: () async => const MileageFollowUp(days: 3, hour: 9, minute: 0),
          )),
    ]);
    final router = container.read(routerProvider);

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    ));
    router.push('/bikes/${bike.id}');
    await _settle(tester);
    expect(find.text('メンテナンス記録はまだありません'), findsOneWidget);

    // バイク詳細の ＋ から記録画面へ（このバイクと走行距離が入った状態で開く）
    await tester.tap(find.byTooltip('記録する'));
    await _settle(tester);
    await tester.tap(find.text('メンテナンス'));
    await _settle(tester);
    expect(find.text('CB400SF'), findsOneWidget);
    expect(find.text('セロー'), findsNothing);
    expect(find.widgetWithText(TextFormField, '9000'), findsOneWidget);

    // 項目を選ばずに保存するとエラー
    await tester.tap(find.text('保存'));
    await _settle(tester);
    expect(find.text('項目を選んでください'), findsOneWidget);

    await tester.tap(find.widgetWithText(DropdownButtonFormField<String>, '項目 *'));
    await _settle(tester);
    await tester.tap(find.text('カスタム').last);
    await _settle(tester);
    expect(find.text('パーツ名 *'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'パーツ名 *'), 'マフラー');
    await tester.enterText(find.widgetWithText(TextFormField, '走行距離'), '9500');

    // 画面をスクロールすると、入力欄から外れてキーボードが閉じる。
    // 入力欄が画面に収まるとスクロールしないため、一時的に画面を低くする
    expect(tester.testTextInput.isVisible, isTrue);
    tester.view.physicalSize = const Size(800, 600);
    await tester.pump();
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);
    await tester.drag(find.byType(ListView), const Offset(0, 200));
    tester.view.physicalSize = const Size(800, 2000);
    await _settle(tester);

    // セルフにするとショップ名が消え、費用の見出しが変わる
    await tester.tap(find.text('セルフ'));
    await _settle(tester);
    expect(find.text('ショップ名'), findsNothing);
    await tester.enterText(find.widgetWithText(TextFormField, '部品代など'), '48000');
    await tester.enterText(find.widgetWithText(TextFormField, '感想'), '音が良くなった');

    await tester.tap(find.text('保存'));
    await _settle(tester);

    // バイク詳細に戻り、履歴と走行距離が更新されている
    expect(find.text('カスタム：マフラー'), findsOneWidget);
    expect(find.text('9,500km'), findsOneWidget);

    await tester.tap(find.text('カスタム：マフラー'));
    await _settle(tester);
    expect(find.text('音が良くなった'), findsOneWidget);
    expect(find.text('¥48,000'), findsOneWidget);
    expect(find.text('セルフ'), findsOneWidget);

    // 画面を外して監視クエリを止めてから DB を閉じる。
    // db.close を runAsync の中で待つと終わらないため、閉じる処理は待たずに投げる
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 1));
    unawaited(db.close());
  });
}

/// drift の監視クエリは実際の非同期処理で結果を返すため、fake async の外で少し待ってから描画する
///
/// pumpAndSettle は使わない。読み込み中の CircularProgressIndicator が残ると
/// アニメーションが終わらず、タイムアウト（既定 10 分）まで待ち続けるため
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}
