import '../../core/utils/distance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/ride_log.dart';
import '../maintenance/widgets/mileage_overdue_banner.dart';
import 'providers/ride_log_provider.dart';
import 'ride_math.dart';
import 'ride_recorder.dart';

/// ＋ ボタンから移動ログを始める。
///
/// 移動ログは同時に 1 本しか記録できないため、記録中のものがあれば、それを保存して新しく始めるかを尋ねる
Future<void> openNewRide(
  BuildContext context,
  WidgetRef ref, {
  String? bikeId,
}) async {
  final active = await ref.read(rideLogRepositoryProvider).getActiveRide();
  if (!context.mounted) return;
  if (active != null) {
    final restart = await confirmRestartRide(context);
    if (restart != true || !context.mounted) return;
    final finished = await finishRide(context, ref, active);
    if (finished == RideFinishOutcome.failed || !context.mounted) return;
  }
  final query = bikeId == null ? '' : '?bikeId=$bikeId';
  context.push('/rides/new$query');
}

/// 記録中の移動ログを保存して新しく始めるかを尋ねる
Future<bool?> confirmRestartRide(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('移動ログを記録中です'),
      content: const Text('すでに移動ログを記録中です。今の記録を保存して終え、新しく始めますか？'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('やめる'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('保存して新しく始める'),
        ),
      ],
    ),
  );
}

/// 記録中の移動ログを終えた結果
enum RideFinishOutcome {
  /// 保存し、距離をバイクの走行距離に足した
  saved,

  /// 一度も走り出していなかったので、残さずに消した
  discarded,

  /// 失敗した
  failed,
}

/// 記録中の移動ログを終える。走り出していれば保存して距離をバイクの走行距離に足し、
/// 一度も走り出していなければ残さずに消す（[RideRecorder.finish]）
Future<RideFinishOutcome> finishRide(
    BuildContext context, WidgetRef ref, RideLog ride) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final result = await ref.read(rideRecorderProvider).finish(ride.id);
    if (result == null) {
      messenger.showSnackBar(const SnackBar(
        content: Text('走り出していなかったため、移動ログを残さずに終えました'),
      ));
      return RideFinishOutcome.discarded;
    }
    if (context.mounted) {
      showSavedSnackBar(
        context,
        '移動ログを保存しました（${formatDistanceKm(result.ride.addedKm ?? 0)} km を走行距離に足しました）',
        result.newlyOverdue,
      );
    }
    return RideFinishOutcome.saved;
  } catch (e) {
    messenger.showSnackBar(SnackBar(
      content: Text('保存に失敗しました: $e'),
      backgroundColor: Colors.red,
    ));
    return RideFinishOutcome.failed;
  }
}

/// 記録中の移動ログを終える前に確かめる。走り出していれば、距離を走行距離に足すことを示す。
/// 一度も走り出していなければ、記録を残さないことを示す
Future<bool?> confirmFinishRide(BuildContext context, RideLog ride) {
  if (ride.isWaitingToDepart) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('記録を終えますか？'),
        content: const Text('まだ走り出していないため、この移動ログは残さずに終えます。'
            'バイクの走行距離にも足しません'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('記録を続ける'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('記録を終える'),
          ),
        ],
      ),
    );
  }
  final km = (ride.distanceMeters / 1000).round();
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('移動ログを保存しますか？'),
      content: Text('${formatRideDistance(ride.distanceMeters)}を記録しました。'
          'バイクの走行距離に $km km を足します。\n保存すると、この移動ログの記録は終わります'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('記録を続ける'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('保存する'),
        ),
      ],
    ),
  );
}

/// 移動ログを削除する前に確かめる。保存済みなら、足した距離を走行距離から引くことも示す
Future<bool?> confirmDeleteRide(BuildContext context, RideLog ride) {
  final addedKm = ride.addedKm ?? 0;
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('移動ログを削除'),
      content: Text(addedKm > 0
          ? 'この移動ログを削除しますか？\nバイクの走行距離から ${formatDistanceKm(addedKm)} km 引きます'
          : 'この移動ログを削除しますか？'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('キャンセル'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: const Text('削除'),
        ),
      ],
    ),
  );
}
