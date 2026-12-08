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
    final saved = await saveRide(context, ref, active);
    if (!saved || !context.mounted) return;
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

/// 記録中の移動ログを保存し、距離をバイクの走行距離に足す。保存できたら true を返す
Future<bool> saveRide(BuildContext context, WidgetRef ref, RideLog ride) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final result = await ref.read(rideRecorderProvider).finish(ride.id);
    if (context.mounted) {
      showSavedSnackBar(
        context,
        '移動ログを保存しました（${result.ride.addedKm ?? 0} km を走行距離に足しました）',
        result.newlyOverdue,
      );
    }
    return true;
  } catch (e) {
    messenger.showSnackBar(SnackBar(
      content: Text('保存に失敗しました: $e'),
      backgroundColor: Colors.red,
    ));
    return false;
  }
}

/// 移動ログの保存の前に、距離を走行距離に足すことを示して確かめる
Future<bool?> confirmSaveRide(BuildContext context, RideLog ride) {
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
          ? 'この移動ログを削除しますか？\nバイクの走行距離から $addedKm km 引きます'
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
