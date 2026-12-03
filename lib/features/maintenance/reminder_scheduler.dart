import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/services/notification_service.dart';
import '../../models/bike.dart';
import '../../models/maintenance_category.dart';
import '../../models/maintenance_record.dart';
import '../bikes/providers/bike_provider.dart';
import 'providers/maintenance_provider.dart';
import 'reminder.dart';

/// 通知の送り先。テストで差し替えるために NotificationService と分けている
abstract class ReminderNotifier {
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    required String payload,
  });
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required String payload,
  });
  Future<void> cancel(int id);
}

/// 端末のローカル通知に送る [ReminderNotifier]
class LocalReminderNotifier implements ReminderNotifier {
  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    required String payload,
  }) {
    return NotificationService.instance.scheduleNotification(
      id: id,
      title: title,
      body: body,
      scheduledDate: at,
      payload: payload,
    );
  }

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required String payload,
  }) {
    return NotificationService.instance
        .showNotification(id: id, title: title, body: body, payload: payload);
  }

  @override
  Future<void> cancel(int id) => NotificationService.instance.cancelNotification(id);
}

final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) {
  return ReminderScheduler(
    bikes: ref.watch(bikeRepositoryProvider),
    maintenance: ref.watch(maintenanceRepositoryProvider),
    notifier: LocalReminderNotifier(),
  );
});

/// メンテナンス時期の通知を予約・表示する。
///
/// - 期間の間隔がある項目：次回の日付の朝 9 時に届くよう予約する
/// - 距離の間隔がある項目：端末は走行距離を自動では知らないため予約できない。
///   代わりに、走行距離が更新されて次回の距離を超えたその時点で通知を表示する
///
/// 記録・バイク・項目が変わるたびに、画面側から [refreshBike] か [refreshAll] を呼ぶ。
class ReminderScheduler {
  final BikeRepository bikes;
  final MaintenanceRepository maintenance;
  final ReminderNotifier notifier;
  final DateTime Function() clock;

  ReminderScheduler({
    required this.bikes,
    required this.maintenance,
    required this.notifier,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;

  static const _notifyHour = 9;

  /// バイク 1 台分の通知を予約し直す。
  ///
  /// [mileageBefore] には更新前の走行距離を渡す。走行距離が増えて
  /// 次回の距離を超えた項目があれば、その場で通知を表示する。
  ///
  /// 通知の失敗（権限が無い等）で記録の保存まで失敗扱いにしないよう、例外は投げずにログに出す。
  Future<void> refreshBike(String bikeId, {int? mileageBefore}) async {
    try {
      final bike = await bikes.getBike(bikeId);
      final categories = await maintenance.getCategories();
      if (bike == null) {
        await _cancelAll(bikeId, categories.map((c) => c.id));
        return;
      }
      final records = await maintenance.getRecords(bikeId: bikeId);
      final now = clock();
      final reminders = computeReminders(
        bike: bike,
        categories: categories,
        records: records,
        now: now,
      );

      await _cancelAll(bikeId, categories.map((c) => c.id));
      for (final reminder in reminders) {
        await _scheduleByDate(bike, reminder, now);
      }

      if (mileageBefore != null && bike.currentMileage > mileageBefore) {
        await _showNewlyOverdueByMileage(bike, reminders, mileageBefore, categories, records, now);
      }
    } catch (e, st) {
      debugPrint('メンテナンス通知の更新に失敗しました: $e\n$st');
    }
  }

  /// 全バイクの通知を予約し直す（項目の間隔を変えたとき用）
  Future<void> refreshAll() async {
    for (final bike in await bikes.getBikes()) {
      await refreshBike(bike.id);
    }
  }

  /// バイクを削除する前に、そのバイクの予約済み通知を取り消す
  Future<void> cancelBike(String bikeId) async {
    try {
      final categories = await maintenance.getCategories();
      await _cancelAll(bikeId, categories.map((c) => c.id));
    } catch (e, st) {
      debugPrint('メンテナンス通知の取り消しに失敗しました: $e\n$st');
    }
  }

  Future<void> _cancelAll(String bikeId, Iterable<String> categoryIds) async {
    for (final categoryId in categoryIds) {
      await notifier.cancel(notificationId(bikeId, categoryId));
    }
  }

  Future<void> _scheduleByDate(Bike bike, MaintenanceReminder reminder, DateTime now) async {
    final dueDate = reminder.dueDate;
    if (dueDate == null) return;
    final at = DateTime(dueDate.year, dueDate.month, dueDate.day, _notifyHour);
    if (!at.isAfter(now)) return;

    final last = DateFormat('yyyy/MM/dd').format(reminder.lastRecord.date);
    await notifier.schedule(
      id: notificationId(bike.id, reminder.category.id),
      title: '${bike.name}：${reminder.category.name}の時期です',
      body: '前回は $last（${reminder.category.intervalMonths}か月ごと）',
      at: at,
      payload: _reminderPayload(bike.id),
    );
  }

  Future<void> _showNewlyOverdueByMileage(
    Bike bike,
    List<MaintenanceReminder> reminders,
    int mileageBefore,
    List<MaintenanceCategory> categories,
    List<MaintenanceRecord> records,
    DateTime now,
  ) async {
    final before = computeReminders(
      bike: bike.copyWith(currentMileage: mileageBefore),
      categories: categories,
      records: records,
      now: now,
    );
    final overdueBefore = before
        .where((r) => r.isOverdueByMileage)
        .map((r) => r.category.id)
        .toSet();

    for (final reminder in reminders) {
      if (!reminder.isOverdueByMileage) continue;
      if (overdueBefore.contains(reminder.category.id)) continue;
      final formatter = NumberFormat('#,###');
      await notifier.show(
        id: notificationId(bike.id, reminder.category.id, mileage: true),
        title: '${bike.name}：${reminder.category.name}の時期です',
        body: '前回から ${formatter.format(reminder.category.intervalKm)}km を超えました'
            '（現在 ${formatter.format(bike.currentMileage)}km）',
        payload: _reminderPayload(bike.id),
      );
    }
  }
}

/// 通知をタップしたときに開く画面。次のメンテナンスの一覧があるバイクの詳細画面にする
String _reminderPayload(String bikeId) => '/bikes/$bikeId';

/// バイクと項目の組から、通知 ID（31 ビットの正の整数）を決める。
///
/// 予約済みの通知を後から取り消すには、同じ組に対して毎回同じ ID が必要。
/// Dart の String.hashCode は実行ごとの一致が保証されていないため、FNV-1a で計算する。
@visibleForTesting
int notificationId(String bikeId, String categoryId, {bool mileage = false}) {
  var hash = 0x811c9dc5;
  for (final unit in '$bikeId/$categoryId/${mileage ? 'km' : 'date'}'.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash & 0x7fffffff;
}
