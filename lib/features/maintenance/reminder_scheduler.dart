import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/services/notification_service.dart';
import '../../models/bike.dart';
import '../bikes/providers/bike_provider.dart';
import '../settings/providers/mileage_follow_up_provider.dart';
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
    return NotificationService.instance.showNotification(
      id: id,
      title: title,
      body: body,
      payload: payload,
    );
  }

  @override
  Future<void> cancel(int id) => NotificationService.instance.cancelNotification(id);
}

final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) {
  return ReminderScheduler(
    bikes: ref.watch(bikeRepositoryProvider),
    maintenance: ref.watch(maintenanceRepositoryProvider),
    notifier: LocalReminderNotifier(),
    followUp: () async {
      if (!await ref.read(mileageNotifyEnabledProvider.future)) return null;
      if (await ref.read(mileageNotifyTimingProvider.future) == MileageNotifyTiming.immediate) {
        return const MileageFollowUp.immediate();
      }
      final time = await ref.read(mileageNotifyTimeProvider.future);
      return MileageFollowUp(
        days: await ref.read(mileageFollowUpDaysProvider.future),
        hour: time.hour,
        minute: time.minute,
      );
    },
  );
});

/// 走行距離が次回の目安距離を超えたときに、端末へ通知する時期（通知設定で選ぶ）
class MileageFollowUp {
  /// 超えたその場で通知するか。true なら [days]・[hour]・[minute] は使わない
  final bool immediate;

  /// 超えた日から何日後か（1〜30 日）
  final int days;
  final int hour;
  final int minute;

  const MileageFollowUp({required this.days, required this.hour, required this.minute})
      : immediate = false;

  const MileageFollowUp.immediate()
      : immediate = true,
        days = 0,
        hour = 0,
        minute = 0;
}

/// メンテナンス時期の通知を予約する。
///
/// - 期間の間隔がある項目：次回の日付の朝 9 時に届くよう予約する
/// - 距離の間隔がある項目：端末は走行距離を自動では知らず、走行距離が次回の目安距離を超えるのは
///   利用者がアプリで走行距離を入力したときになる。その場では利用者が画面を見ているので通知せず、
///   [refreshBike] の戻り値を使って画面側で知らせる。そのうえで、端末への通知を有効にしていれば、
///   設定（[followUp]）に従い、超えたその場で 1 度だけ通知するか、超えた日から設定した日数後の
///   設定した時刻に、まだ記録していなければ届くよう 1 度だけ予約する。その時刻を過ぎたあとは予約し直さない
///
/// 記録・バイク・項目が変わるたびに、画面側から [refreshBike] か [refreshAll] を呼ぶ。
class ReminderScheduler {
  final BikeRepository bikes;
  final MaintenanceRepository maintenance;
  final ReminderNotifier notifier;

  /// 走行距離が目安距離を超えたときに端末へ通知する時期。端末への通知を切っていれば null
  final Future<MileageFollowUp?> Function() followUp;
  final DateTime Function() clock;

  ReminderScheduler({
    required this.bikes,
    required this.maintenance,
    required this.notifier,
    required this.followUp,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;

  static const _notifyHour = 9;

  /// バイク 1 台分の通知を予約し直し、今回はじめて走行距離が次回の目安距離を超えた項目を返す。
  ///
  /// 通知の失敗（権限が無い等）で記録の保存まで失敗扱いにしないよう、例外は投げずにログに出し、空のリストを返す。
  Future<List<MaintenanceReminder>> refreshBike(String bikeId) async {
    try {
      final bike = await bikes.getBike(bikeId);
      final categories = await maintenance.getCategories();
      if (bike == null) {
        await _cancelAll(bikeId, categories.map((c) => c.id));
        return [];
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
      return await _updateMileageOverdues(bike, reminders, now);
    } catch (e, st) {
      debugPrint('メンテナンス通知の更新に失敗しました: $e\n$st');
      return [];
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
      await notifier.cancel(notificationId(bikeId, categoryId, mileage: true));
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

  /// 距離を超えた日を記録・削除し、後日の通知を予約する。今回はじめて超えた項目を返す
  Future<List<MaintenanceReminder>> _updateMileageOverdues(
    Bike bike,
    List<MaintenanceReminder> reminders,
    DateTime now,
  ) async {
    final overdueSince = await maintenance.getMileageOverdues(bike.id);
    final followUpTiming = await followUp();
    final newlyOverdue = <MaintenanceReminder>[];

    for (final reminder in reminders) {
      final categoryId = reminder.category.id;
      if (!reminder.isOverdueByMileage) {
        // その項目を記録した・走行距離を直した等で超えていない状態に戻ったら、起点の日も消す
        if (overdueSince.containsKey(categoryId)) {
          await maintenance.clearMileageOverdue(bike.id, categoryId);
        }
        continue;
      }

      final formatter = NumberFormat('#,###');
      final title = '${bike.name}：${reminder.category.name}の時期です';
      final body =
          '走行距離が次回の目安距離（前回から ${formatter.format(reminder.category.intervalKm)}km）を超えています';

      var since = overdueSince[categoryId];
      if (since == null) {
        since = now;
        await maintenance.setMileageOverdue(bike.id, categoryId, since);
        newlyOverdue.add(reminder);
        if (followUpTiming != null && followUpTiming.immediate) {
          await notifier.show(
            id: notificationId(bike.id, categoryId, mileage: true),
            title: title,
            body: body,
            payload: _reminderPayload(bike.id),
          );
        }
      }

      if (followUpTiming == null || followUpTiming.immediate) continue;
      final day = since.add(Duration(days: followUpTiming.days));
      final at = DateTime(
          day.year, day.month, day.day, followUpTiming.hour, followUpTiming.minute);
      if (!at.isAfter(now)) continue;
      await notifier.schedule(
        id: notificationId(bike.id, categoryId, mileage: true),
        title: title,
        body: body,
        at: at,
        payload: _reminderPayload(bike.id),
      );
    }
    return newlyOverdue;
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
