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
  final shown = <int, ({String title, String payload})>{};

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
    shown[id] = (title: title, payload: payload);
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
  var now = DateTime(2026, 6, 1, 12);
  int? followUpDays = 3;
  var followUpHour = 9;
  var immediate = false;

  setUp(() async {
    now = DateTime(2026, 6, 1, 12);
    followUpDays = 3;
    followUpHour = 9;
    immediate = false;
    db = AppDatabase(NativeDatabase.memory());
    bikes = BikeRepository(db);
    maintenance = MaintenanceRepository(db);
    notifier = FakeNotifier();
    scheduler = ReminderScheduler(
      bikes: bikes,
      maintenance: maintenance,
      notifier: notifier,
      followUp: () async => followUpDays == null
          ? null
          : immediate
              ? const MileageFollowUp.immediate()
              : MileageFollowUp(days: followUpDays!, hour: followUpHour, minute: 0),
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

  Future<void> recordOil({required DateTime date, double? mileage}) {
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

  test('走行距離が次回の目安距離を超えたら、その場では通知せず、超えた日から設定した日数後の、設定した時刻に予約する', () async {
    await recordOil(date: DateTime(2026, 5, 10), mileage: 9000);
    final kmId = notificationId(bike.id, 'default-oil', mileage: true);

    await bikes.updateMileage(bike.id, 11000);
    expect(await scheduler.refreshBike(bike.id), isEmpty);
    expect(notifier.scheduled[kmId], isNull);

    await bikes.updateMileage(bike.id, 12100);
    final newlyOverdue = await scheduler.refreshBike(bike.id);
    expect(newlyOverdue.single.category.id, 'default-oil');
    final entry = notifier.scheduled[kmId];
    expect(entry?.at, DateTime(2026, 6, 4, 9));
    expect(entry?.title, 'CB400SF：オイル交換の時期です');
    expect(entry?.payload, '/bikes/${bike.id}');

    // 翌日にさらに走って保存しても、起点は超えた日のままで、画面で知らせる対象にもしない
    now = DateTime(2026, 6, 2, 12);
    await bikes.updateMileage(bike.id, 12500);
    expect(await scheduler.refreshBike(bike.id), isEmpty);
    expect(notifier.scheduled[kmId]?.at, DateTime(2026, 6, 4, 9));
  });

  test('日数と時刻の設定を変えて予約し直すと、超えた日から数え直した日の新しい時刻に予約する', () async {
    await recordOil(date: DateTime(2026, 5, 10), mileage: 9000);
    await bikes.updateMileage(bike.id, 12100);
    await scheduler.refreshBike(bike.id);

    followUpDays = 30;
    followUpHour = 20;
    await scheduler.refreshAll();
    final kmId = notificationId(bike.id, 'default-oil', mileage: true);
    expect(notifier.scheduled[kmId]?.at, DateTime(2026, 7, 1, 20));
  });

  test('即時通知にしていれば、はじめて超えたその場で 1 回だけ通知し、後日の予約はしない', () async {
    immediate = true;
    await recordOil(date: DateTime(2026, 5, 10), mileage: 9000);
    final kmId = notificationId(bike.id, 'default-oil', mileage: true);

    await bikes.updateMileage(bike.id, 12100);
    await scheduler.refreshBike(bike.id);
    expect(notifier.shown[kmId]?.title, 'CB400SF：オイル交換の時期です');
    expect(notifier.shown[kmId]?.payload, '/bikes/${bike.id}');
    expect(notifier.scheduled[kmId], isNull);

    // さらに走って保存しても、もう一度は通知しない
    notifier.shown.clear();
    await bikes.updateMileage(bike.id, 12500);
    await scheduler.refreshBike(bike.id);
    expect(notifier.shown, isEmpty);
  });

  test('通知する時刻を過ぎたあとは、記録しないままでも予約し直さない', () async {
    await recordOil(date: DateTime(2026, 5, 10), mileage: 9000);
    await bikes.updateMileage(bike.id, 12100);
    await scheduler.refreshBike(bike.id);

    now = DateTime(2026, 6, 5, 12);
    await bikes.updateMileage(bike.id, 12600);
    await scheduler.refreshBike(bike.id);
    expect(notifier.scheduled[notificationId(bike.id, 'default-oil', mileage: true)], isNull);
  });

  test('端末への通知を切っていれば、走行距離が目安距離を超えても予約せず、お知らせには出す', () async {
    followUpDays = null;
    await recordOil(date: DateTime(2026, 5, 10), mileage: 9000);
    await bikes.updateMileage(bike.id, 12100);

    expect(await scheduler.refreshBike(bike.id), hasLength(1));
    expect(notifier.scheduled[notificationId(bike.id, 'default-oil', mileage: true)], isNull);
    expect(await maintenance.watchUnacknowledgedMileageOverdues().first, hasLength(1));
  });

  test('その項目を記録すると、距離の通知を取り消し、お知らせからも消える', () async {
    await recordOil(date: DateTime(2026, 5, 10), mileage: 9000);
    await bikes.updateMileage(bike.id, 12100);
    await scheduler.refreshBike(bike.id);
    expect(await maintenance.watchUnacknowledgedMileageOverdues().first, hasLength(1));

    await recordOil(date: DateTime(2026, 6, 1), mileage: 12100);
    await scheduler.refreshBike(bike.id);
    expect(notifier.scheduled[notificationId(bike.id, 'default-oil', mileage: true)], isNull);
    expect(await maintenance.getMileageOverdues(bike.id), isEmpty);
    expect(await maintenance.watchUnacknowledgedMileageOverdues().first, isEmpty);
  });

  test('「確認した」を押すとお知らせから消えるが、通知の予約は残す', () async {
    await recordOil(date: DateTime(2026, 5, 10), mileage: 9000);
    await bikes.updateMileage(bike.id, 12100);
    await scheduler.refreshBike(bike.id);

    final notices = await maintenance.watchUnacknowledgedMileageOverdues().first;
    expect(notices.single.categoryName, 'オイル交換');
    await maintenance.acknowledgeMileageOverdues(notices);

    expect(await maintenance.watchUnacknowledgedMileageOverdues().first, isEmpty);
    await scheduler.refreshBike(bike.id);
    expect(notifier.scheduled[notificationId(bike.id, 'default-oil', mileage: true)], isNotNull);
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
