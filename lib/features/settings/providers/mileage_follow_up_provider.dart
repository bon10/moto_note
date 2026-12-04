import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'main_bike_provider.dart';

// 走行距離が次回の目安距離を超えたときの、端末への通知の設定。
// 記録の DB ではなく端末の設定に保存する。乗る人の好みであってバイクの情報ではないため、
// バイクの履歴を次の持ち主に渡すときに一緒に渡らないようにする

/// 端末に通知するか
final mileageNotifyEnabledProvider =
    AsyncNotifierProvider<MileageNotifyEnabledNotifier, bool>(
        MileageNotifyEnabledNotifier.new);

class MileageNotifyEnabledNotifier extends AsyncNotifier<bool> {
  static const _key = 'mileageNotifyEnabled';

  @override
  Future<bool> build() async {
    final prefs = await ref.watch(sharedPreferencesProvider.future);
    return prefs.getBool(_key) ?? true;
  }

  Future<void> set(bool enabled) async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setBool(_key, enabled);
    state = AsyncData(enabled);
  }
}

/// 端末に通知するタイミング
enum MileageNotifyTiming {
  /// 超えたその場で通知する
  immediate,

  /// 超えた日から決めた日数後の、決めた時刻に通知する
  scheduled,
}

final mileageNotifyTimingProvider =
    AsyncNotifierProvider<MileageNotifyTimingNotifier, MileageNotifyTiming>(
        MileageNotifyTimingNotifier.new);

class MileageNotifyTimingNotifier extends AsyncNotifier<MileageNotifyTiming> {
  static const _key = 'mileageNotifyTiming';

  @override
  Future<MileageNotifyTiming> build() async {
    final prefs = await ref.watch(sharedPreferencesProvider.future);
    return MileageNotifyTiming.values.asNameMap()[prefs.getString(_key)] ??
        MileageNotifyTiming.scheduled;
  }

  Future<void> set(MileageNotifyTiming timing) async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setString(_key, timing.name);
    state = AsyncData(timing);
  }
}

/// 走行距離が目安距離を超えた日から何日後に通知するか
final mileageFollowUpDaysProvider =
    AsyncNotifierProvider<MileageFollowUpDaysNotifier, int>(
        MileageFollowUpDaysNotifier.new);

class MileageFollowUpDaysNotifier extends AsyncNotifier<int> {
  static const _key = 'mileageFollowUpDays';
  static const defaultDays = 3;
  static const minDays = 1;
  static const maxDays = 30;

  @override
  Future<int> build() async {
    final prefs = await ref.watch(sharedPreferencesProvider.future);
    return (prefs.getInt(_key) ?? defaultDays).clamp(minDays, maxDays);
  }

  Future<void> set(int days) async {
    final value = days.clamp(minDays, maxDays);
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setInt(_key, value);
    state = AsyncData(value);
  }
}

/// 何時に通知するか
final mileageNotifyTimeProvider =
    AsyncNotifierProvider<MileageNotifyTimeNotifier, TimeOfDay>(
        MileageNotifyTimeNotifier.new);

class MileageNotifyTimeNotifier extends AsyncNotifier<TimeOfDay> {
  /// 0 時からの分数で保存する
  static const _key = 'mileageNotifyMinutes';
  static const defaultTime = TimeOfDay(hour: 9, minute: 0);

  @override
  Future<TimeOfDay> build() async {
    final prefs = await ref.watch(sharedPreferencesProvider.future);
    final minutes = prefs.getInt(_key);
    if (minutes == null || minutes < 0 || minutes >= 24 * 60) return defaultTime;
    return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
  }

  Future<void> set(TimeOfDay time) async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setInt(_key, time.hour * 60 + time.minute);
    state = AsyncData(time);
  }
}
