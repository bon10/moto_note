import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../models/ride_log.dart';
import '../providers/ride_log_provider.dart';
import '../ride_math.dart';

/// 移動ログ 1 件分の一覧表示。押すと移動ログの画面を開く
class RideLogTile extends StatelessWidget {
  final RideLog ride;

  /// 全バイクの記録を並べるときだけ、どのバイクの記録かを表示する
  final String? bikeName;

  const RideLogTile({super.key, required this.ride, this.bikeName});

  @override
  Widget build(BuildContext context) {
    final details = <String>[
      DateFormat('yyyy/MM/dd H:mm').format(ride.startedAt),
      if (ride.endedAt != null)
        formatRideDuration(ride.endedAt!.difference(ride.startedAt)),
      if (bikeName != null) bikeName!,
    ];
    return ListTile(
      leading: const Icon(Icons.route),
      title: Text('移動ログ ${formatRideDistance(ride.distanceMeters)}'),
      subtitle: Text(details.join('・')),
      trailing: ride.isRecording
          ? const Chip(label: Text('記録中'), visualDensity: VisualDensity.compact)
          : null,
      onTap: () => context.push('/rides/${ride.id}'),
    );
  }
}

/// ホームの上部に出す、移動ログを記録中であることのお知らせ。押すと記録中の画面に戻る
class ActiveRideBanner extends ConsumerWidget {
  const ActiveRideBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ride = ref.watch(activeRideLogProvider).value;
    if (ride == null) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    final stopped = ride.status == RideStatus.stopped;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      color: colors.primaryContainer,
      child: ListTile(
        leading: Icon(stopped ? Icons.local_parking : Icons.two_wheeler,
            color: colors.onPrimaryContainer),
        title: Text('移動ログを記録中（${stopped ? '停車中' : '走行中'}）',
            style: TextStyle(color: colors.onPrimaryContainer)),
        subtitle: Text(formatRideDistance(ride.distanceMeters),
            style: TextStyle(color: colors.onPrimaryContainer)),
        trailing: Icon(Icons.chevron_right, color: colors.onPrimaryContainer),
        onTap: () => context.push('/rides/${ride.id}'),
      ),
    );
  }
}
