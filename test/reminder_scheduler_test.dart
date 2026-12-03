import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moto_note/core/database/app_database.dart';
import 'package:moto_note/features/bikes/providers/bike_provider.dart';
import 'package:moto_note/features/maintenance/providers/maintenance_provider.dart';
import 'package:moto_note/features/maintenance/reminder_scheduler.dart';
import 'package:moto_note/models/bike.dart';
import 'package:moto_note/models/maintenance_record.dart';

class FakeNotifier implements ReminderNotifier {
  final scheduled = <int, ({String title, DateTime at, String payload})>{};
  final shown = <({int id, String title, String body, String payload})>[];

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    required String payload,
  }) async {
    scheduled[id] = (title: title, at: at, payload: payload);
  }

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required String payload,
  }) async {
    shown.add((id: id, title: title, body: body, payload: payload));
  }

  @override
  Future<void> cancel(int id) async => scheduled.remove(id);
}

void main() {
  late AppDatabase db;
  late BikeRepository bikes;
  late MaintenanceRepository maintenance;
  late FakeNotifier notifier;
  late ReminderScheduler scheduler;
  late Bike bike;
  final now = DateTime(2026, 6, 1, 12);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    bikes = BikeRepository(db);
    maintenance = MaintenanceRepository(db);
    notifier = FakeNotifier();
    scheduler = ReminderScheduler(
      bikes: bikes,
      maintenance: maintenance,
      notifier: notifier,
      clock: () => now,
    );
    bike = await bikes.createBike(Bike(
      id: '',
      name: 'CB400SF',
      model: 'NC42',
      currentMileage: 9000,
      createdAt: now,
      updatedAt: now,
    ));
  });

  tearDown(() => db.close());

  Future<void> recordOil({required DateTime date, int? mileage}) {
    return maintenance.saveRecord(MaintenanceRecord(
      id: '',
      bikeId: bike.id,
      categoryId: 'default-oil', // 3,000km または 6 か月ごと
      date: date,
      mileage: mileage,
      createdAt: now,
      updatedAt: now,
    ));
  }

  test('期間の間隔がある項目は、次回の日付の 9 時に予約する', () async {
    await recordOil(date: DateTime(2026, 5, 10), mileage: 9000);
    await scheduler.refreshBike(bike.id);

    final entry = notifier.scheduled[notificationId(bike.id, 'default-oil')];
    expect(entry?.at, DateTime(2026, 11, 10, 9));
    expect(entry?.title, 'CB400SF：オイル交換の時期です');
    // タップするとそのバイクの詳細画面を開く
    expect(entry?.payload, '/bikes/${bike.id}');
  });

  test('次回の日付が過ぎている項目は予約しない', () async {
    await recordOil(date: DateTime(2025, 1, 1), mileage: 9000);
    await scheduler.refreshBike(bike.id);
    expect(notifier.scheduled, isEmpty);
  });

  test('走行距離が増えて次回の距離を超えたときだけ、その場で通知する', () async {
    await recordOil(date: DateTime(2026, 5, 10), mileage: 9000);

    await bikes.updateMileage(bike.id, 11000);
    await scheduler.refreshBike(bike.id, mileageBefore: 9000);
    expect(notifier.shown, isEmpty);

    await bikes.updateMileage(bike.id, 12100);
    await scheduler.refreshBike(bike.id, mileageBefore: 11000);
    expect(notifier.shown.single.title, 'CB400SF：オイル交換の時期です');
    expect(notifier.shown.single.payload, '/bikes/${bike.id}');

    // 既に超えている状態でさらに走っても、重ねて通知しない
    await bikes.updateMileage(bike.id, 12500);
    await scheduler.refreshBike(bike.id, mileageBefore: 12100);
    expect(notifier.shown, hasLength(1));
  });

  test('記録を消すと予約を取り消す', () async {
    await recordOil(date: DateTime(2026, 5, 10), mileage: 9000);
    await scheduler.refreshBike(bike.id);
    expect(notifier.scheduled, isNotEmpty);

    final record = (await maintenance.getRecords(bikeId: bike.id)).single;
    await maintenance.deleteRecord(record.id);
    await scheduler.refreshBike(bike.id);
    expect(notifier.scheduled, isEmpty);
  });

  test('通知 ID は同じ組なら同じ値で、日付用と距離用で異なる', () {
    final a = notificationId('bike', 'default-oil');
    expect(a, notificationId('bike', 'default-oil'));
    expect(a, isNonNegative);
    expect(a, isNot(notificationId('bike', 'default-oil', mileage: true)));
    expect(a, isNot(notificationId('bike', 'default-tire')));
  });
}
