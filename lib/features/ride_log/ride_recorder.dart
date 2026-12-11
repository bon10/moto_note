import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/ride_log.dart';
import '../maintenance/reminder.dart';
import '../maintenance/reminder_scheduler.dart';
import 'providers/ride_log_provider.dart';
import 'ride_tracker.dart';

final rideTrackerProvider = Provider<RideTracker>((ref) => NativeRideTracker());

final rideRecorderProvider = Provider<RideRecorder>((ref) {
  final recorder = RideRecorder(
    rides: ref.watch(rideLogRepositoryProvider),
    tracker: ref.watch(rideTrackerProvider),
    refreshBike: (bikeId) =>
        ref.read(reminderSchedulerProvider).refreshBike(bikeId),
  );
  ref.onDispose(recorder.dispose);
  return recorder;
});

/// 移動ログを保存した結果
class RideSaveResult {
  final RideLog ride;

  /// 保存で走行距離が次回の目安距離を超えた項目
  final List<MaintenanceReminder> newlyOverdue;

  const RideSaveResult(this.ride, this.newlyOverdue);
}

/// 移動ログの記録を始め、位置の取得側から届いた出来事を DB に移し、保存する。
///
/// 位置の取得側（[RideTracker]）は DB を知らず、出来事をためておくだけにしている。
/// アプリが終了されたあと iOS に起動し直されたときも、画面の立ち上がりを待たずに位置をためられるようにするため
class RideRecorder {
  final RideLogRepository rides;
  final RideTracker tracker;
  final Future<List<MaintenanceReminder>> Function(String bikeId) refreshBike;
  final RideTrackingConfig config;

  StreamSubscription<void>? _subscription;
  Future<void> _pending = Future.value();

  RideRecorder({
    required this.rides,
    required this.tracker,
    required this.refreshBike,
    this.config = RideTrackingConfig.standard,
  });

  /// アプリの起動時に呼ぶ。たまった出来事を DB に移し、記録中の移動ログがあれば位置の取得を続ける。
  ///
  /// 記録中なのに位置の取得が止まっていれば（アプリが終了され、iOS が起動し直さなかった場合）、
  /// ここで再開し、再開後の最初の点を途切れたあとの点として記録する。
  /// ただし、記録を始めてから [RideTrackingConfig.abandonAfter] たっても走り出していなければ、
  /// 再開せずに移動ログを消す（位置の取得側が止まっていて、記録をやめられなかった場合）
  Future<void> restore({DateTime? now}) async {
    // Android など、位置の取得側が無い環境では届かないだけなので、エラーは無視する
    _subscription ??=
        tracker.eventsAvailable.listen((_) => sync(), onError: (_) {});
    try {
      // 位置の取得側が、アプリの立ち上がる前に記録をやめていることがあるため、先に出来事を移す
      await sync();
      final active = await rides.getActiveRide();
      final trackerActive = await tracker.isActive();
      if (active != null && !trackerActive) {
        final elapsed = (now ?? DateTime.now()).difference(active.startedAt);
        if (active.isWaitingToDepart && elapsed >= config.abandonAfter) {
          await rides.deleteRide(active.id);
          return;
        }
        await tracker.start(config, afterGap: true);
      } else if (active == null && trackerActive) {
        await tracker.stop();
        await tracker.takeEvents();
        return;
      }
      await sync();
    } catch (e, st) {
      debugPrint('移動ログの再開に失敗しました: $e\n$st');
    }
  }

  /// たまった出来事を記録中の移動ログに書き込む。重ねて呼ばれても 1 回ずつ順に行う
  Future<void> sync() {
    return _pending = _pending.then((_) async {
      try {
        final events = await tracker.takeEvents();
        if (events.isEmpty) return;
        final active = await rides.getActiveRide();
        if (active == null) return;
        // 位置の取得側が、走り出さないまま記録をやめた。走り出す前の位置しか無いので、移動ログごと消す。
        // アプリ側では走り出したと判定していたなら、消さずに残す（次の起動時に位置の取得を再開する）
        if (events.any((e) => e is RideAbandonEvent) &&
            active.isWaitingToDepart) {
          await rides.deleteRide(active.id);
          return;
        }
        await rides.applyEvents(active.id, events, config: config);
      } catch (e, st) {
        debugPrint('移動ログの書き込みに失敗しました: $e\n$st');
      }
    });
  }

  /// [bikeId] のバイクで移動ログを始める。記録中のものがあれば [RideAlreadyActiveException] を投げる
  Future<RideLog> start(String bikeId) async {
    final ride = await rides.startRide(bikeId);
    // 前の記録の取り残し（保存のあとに届いた位置など）を新しい移動ログに混ぜない
    await tracker.takeEvents();
    await tracker.start(config);
    return ride;
  }

  /// 記録中の移動ログを終える。
  ///
  /// 走り出していれば保存して距離をバイクの走行距離に足し、その結果を返す。
  /// 一度も走り出していなければ、移動ログを消して null を返す。走り出す前の位置は、
  /// 自宅や店で待っていた間や歩いた間のもので、移動ログにもバイクの走行距離にも入れないため
  Future<RideSaveResult?> finish(String rideId) async {
    await sync();
    await tracker.stop();
    await sync();
    final ride = await rides.getRide(rideId);
    if (ride != null && ride.isWaitingToDepart) {
      await rides.deleteRide(rideId);
      return null;
    }
    final saved = await rides.saveRide(rideId);
    final newlyOverdue = await refreshBike(saved.bikeId);
    return RideSaveResult(saved, newlyOverdue);
  }

  /// 移動ログを削除する。記録中なら位置の取得もやめる。保存済みなら足した距離を走行距離から引く
  Future<void> delete(RideLog ride) async {
    if (ride.isRecording) {
      await tracker.stop();
      await tracker.takeEvents();
    }
    await rides.deleteRide(ride.id);
    if ((ride.addedKm ?? 0) > 0) await refreshBike(ride.bikeId);
  }

  void dispose() {
    _subscription?.cancel();
  }
}
