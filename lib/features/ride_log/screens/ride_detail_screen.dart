import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../models/ride_log.dart';
import '../../bikes/providers/bike_provider.dart';
import '../../fuel/providers/fuel_provider.dart';
import '../../fuel/widgets/fuel_record_tile.dart';
import '../../maintenance/providers/maintenance_provider.dart';
import '../../maintenance/widgets/maintenance_record_tile.dart';
import '../../records/record_entry.dart';
import '../providers/ride_log_provider.dart';
import '../ride_actions.dart';
import '../ride_math.dart';
import '../ride_recorder.dart';
import '../widgets/ride_route_map.dart';
import '../widgets/ride_stop_sheet.dart';
import '../widgets/ride_state_label.dart';

/// 移動ログの画面。記録中は経過時間・距離と「記録を終える」を、保存後は経路と区間の感想を出す
class RideDetailScreen extends ConsumerStatefulWidget {
  final String rideId;

  const RideDetailScreen({super.key, required this.rideId});

  @override
  ConsumerState<RideDetailScreen> createState() => _RideDetailScreenState();
}

class _RideDetailScreenState extends ConsumerState<RideDetailScreen> {
  Timer? _ticker;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // 記録中の経過時間を 1 秒ごとに進める
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final ride = ref.read(rideLogProvider(widget.rideId)).value;
      if (ride != null && ride.isRecording && mounted) setState(() {});
    });
    // 画面を開いた時点でたまっている位置を DB に移す
    ref.read(rideRecorderProvider).sync();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _finish(RideLog ride) async {
    final confirmed = await confirmFinishRide(context, ride);
    if (confirmed != true || !mounted) return;
    setState(() => _saving = true);
    final outcome = await finishRide(context, ref, ride);
    if (!mounted) return;
    if (outcome == RideFinishOutcome.discarded) {
      context.pop();
      return;
    }
    setState(() => _saving = false);
  }

  Future<void> _delete(RideLog ride) async {
    final confirmed = await confirmDeleteRide(context, ride);
    if (confirmed != true || !mounted) return;
    await ref.read(rideRecorderProvider).delete(ride);
    if (!mounted) return;
    context.pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('移動ログを削除しました')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rideAsync = ref.watch(rideLogProvider(widget.rideId));
    final ride = rideAsync.value;
    if (ride == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('移動ログ')),
        body: Center(
          child: rideAsync.isLoading
              ? const CircularProgressIndicator()
              : const Text('移動ログが見つかりません'),
        ),
      );
    }

    final points = ref.watch(ridePointsProvider(ride.id)).value ?? [];
    final stops = ref.watch(rideStopsProvider(ride.id)).value ?? [];
    final bike = ref.watch(bikeProvider(ride.bikeId)).value;
    final durations = computeDurations(ride, stops, now: DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Text(ride.isRecording ? '移動ログを記録中' : '移動ログ'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') _delete(ride);
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'delete',
                child: Text(ride.isRecording ? '記録をやめて削除' : '削除'),
              ),
            ],
          ),
        ],
      ),
      body: ride.isRecording
          ? _RecordingView(
              ride: ride,
              points: points,
              stops: stops,
              durations: durations,
              saving: _saving,
              onFinish: () => _finish(ride),
            )
          : _SavedView(
              ride: ride,
              bikeName: bike?.name,
              points: points,
              stops: stops,
              durations: durations,
            ),
    );
  }
}

/// 記録中の表示。グローブでも押せるよう、終えるボタンは大きくし、押したら確認を出す
class _RecordingView extends StatelessWidget {
  final RideLog ride;
  final List<RidePoint> points;
  final List<RideStop> stops;
  final RideDurations durations;
  final bool saving;
  final VoidCallback onFinish;

  const _RecordingView({
    required this.ride,
    required this.points,
    required this.stops,
    required this.durations,
    required this.saving,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = rideStateLabel(ride);
    final moving = !ride.isWaitingToDepart && ride.status == RideStatus.moving;
    // 今の停車。その印は地図では今いる地点の旗の下に隠れるため、メモを書くボタンを別に出す。
    // 走り出す前は、走り出したと判定したときに停車ごと消すので出さない
    final currentStop = ride.isWaitingToDepart
        ? null
        : stops.where((s) => s.endedAt == null).lastOrNull;
    return Column(
      children: [
        Expanded(
          child: RideRouteMap(
            points: points,
            stops: stops,
            follow: true,
            // 走り出す前の停車は、走り出したと判定したときに消す。書いたメモも一緒に消えるため、
            // 走り出すまでは印を押せないようにする
            onStopsTap: ride.isWaitingToDepart
                ? null
                : (tapped) => openRideStops(context, tapped),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              Chip(
                avatar: Icon(state.icon),
                label: Text(state.label),
                backgroundColor: moving
                    ? theme.colorScheme.primaryContainer
                    : theme.colorScheme.surfaceContainerHighest,
              ),
              if (currentStop != null)
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: TextButton.icon(
                    onPressed: () => openRideStops(context, [currentStop]),
                    icon: const Icon(Icons.edit_note),
                    label: const Text('メモ'),
                  ),
                ),
              const Spacer(),
              Text(formatRideDistance(ride.distanceMeters),
                  style: theme.textTheme.headlineMedium),
            ],
          ),
        ),
        _DurationRow(durations: durations),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: SizedBox(
              width: double.infinity,
              height: 64,
              child: FilledButton.icon(
                onPressed: saving ? null : onFinish,
                icon: const Icon(Icons.stop, size: 28),
                label: Text('記録を終える',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(color: theme.colorScheme.onPrimary)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DurationRow extends StatelessWidget {
  final RideDurations durations;

  const _DurationRow({required this.durations});

  @override
  Widget build(BuildContext context) {
    Widget item(String label, Duration d) => Expanded(
          child: Column(
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              Text(formatRideDuration(d),
                  style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          item('合計', durations.total),
          item('走行', durations.moving),
          item('停車', durations.stopped),
        ],
      ),
    );
  }
}

/// 保存後の表示。経路・時間・区間の感想
class _SavedView extends ConsumerWidget {
  final RideLog ride;
  final String? bikeName;
  final List<RidePoint> points;
  final List<RideStop> stops;
  final RideDurations durations;

  const _SavedView({
    required this.ride,
    required this.bikeName,
    required this.points,
    required this.stops,
    required this.durations,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final comments = ref.watch(rideCommentsProvider(ride.id)).value ?? [];
    final timeFormat = DateFormat('H:mm');
    final categories = ref.watch(maintenanceCategoriesProvider).value ?? [];
    final categoriesById = {for (final c in categories) c.id: c};
    final dayRecords = recordsOnRideDays(
      ride: ride,
      maintenance:
          ref.watch(maintenanceRecordsProvider(ride.bikeId)).value ?? [],
      fuel: ref.watch(allFuelRecordsProvider).value ?? [],
    );
    final hasGap = hasUnknownRoute(points);

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        SizedBox(
          height: 320,
          child: RideRouteMap(
            points: points,
            stops: stops,
            onStopsTap: (tapped) => openRideStops(context, tapped),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(bikeName ?? '',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ),
              Text(formatRideDistance(ride.distanceMeters),
                  style: theme.textTheme.headlineSmall),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _EndpointRow(color: Colors.green, time: ride.startedAt),
              if (ride.endedAt != null) ...[
                const SizedBox(height: 4),
                _EndpointRow(color: Colors.red, time: ride.endedAt!),
              ],
            ],
          ),
        ),
        _SummaryRow(durations: durations, distanceMeters: ride.distanceMeters),
        if (stops.isNotEmpty)
          _StopList(stops: stops, stopped: durations.stopped),
        if (hasGap)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Text(
              '点線は、トンネルなどで位置が届かなかった区間と、記録が途切れた区間です。通った道が分からないため直線で結んで距離に足しており、実際より短めになります',
              style: theme.textTheme.bodySmall,
            ),
          ),
        if (dayRecords.isNotEmpty) ...[
          const Divider(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('この日の記録', style: theme.textTheme.titleMedium),
          ),
          for (final entry in dayRecords)
            switch (entry) {
              MaintenanceEntry(:final record) => MaintenanceRecordTile(
                  record: record,
                  category: categoriesById[record.categoryId],
                ),
              FuelEntry(:final record) =>
                FuelRecordTile(record: record, showKind: true),
              RideLogEntry() => const SizedBox.shrink(),
            },
        ],
        const Divider(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('区間の感想', style: theme.textTheme.titleMedium),
        ),
        if (comments.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('経路の一部を選んで、感想を付けられます'),
          ),
        for (final c in comments)
          ListTile(
            leading: const Icon(Icons.comment),
            title: Text(c.body),
            subtitle: Text(
                '${timeFormat.format(c.startAt)} 〜 ${timeFormat.format(c.endAt)}'),
            onTap: () => context.push('/rides/${ride.id}/comments/${c.id}'),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: SizedBox(
            height: 56,
            child: OutlinedButton.icon(
              onPressed: points.length < 2
                  ? null
                  : () => context.push('/rides/${ride.id}/comments/new'),
              icon: const Icon(Icons.add_comment),
              label: const Text('区間に感想を付ける'),
            ),
          ),
        ),
      ],
    );
  }
}

/// 保存した移動ログの停車の一覧。行をタップするとメモを書ける。
///
/// 停車が [_collapsedCount] 回より多いときは、最初の [_collapsedCount] 回だけを出し、残りはボタンで開く。
/// 一日のツーリングで停車が増えると、その下の「この日の記録」と「区間の感想」が画面の外へ遠ざかるため
class _StopList extends StatefulWidget {
  final List<RideStop> stops;

  /// 停車していた時間の合計
  final Duration stopped;

  const _StopList({required this.stops, required this.stopped});

  @override
  State<_StopList> createState() => _StopListState();
}

class _StopListState extends State<_StopList> {
  static const _collapsedCount = 5;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final stops = widget.stops;
    final hidden = stops.length - _collapsedCount;
    final shown =
        _expanded || hidden <= 0 ? stops : stops.take(_collapsedCount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Text(
              '停車 ${stops.length} 回・計 ${formatRideDuration(widget.stopped)}',
              style: Theme.of(context).textTheme.titleSmall),
        ),
        for (final stop in shown)
          RideStopTile(
            stop: stop,
            onTap: () => openRideStops(context, [stop]),
          ),
        if (hidden > 0)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: TextButton(
              onPressed: () => setState(() => _expanded = !_expanded),
              child: Text(_expanded ? 'たたむ' : '残り $hidden 回を表示'),
            ),
          ),
      ],
    );
  }
}

/// 出発・到着の日時を、地図の旗と同じ色の点を付けて出す。緑が出発、赤が到着
class _EndpointRow extends StatelessWidget {
  final Color color;
  final DateTime time;

  const _EndpointRow({required this.color, required this.time});

  @override
  Widget build(BuildContext context) {
    const weekdays = ['月', '火', '水', '木', '金', '土', '日'];
    final date = DateFormat('M月d日').format(time);
    final clock = DateFormat('H:mm').format(time);
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text('$date（${weekdays[time.weekday - 1]}）$clock',
            style: Theme.of(context).textTheme.bodyLarge),
      ],
    );
  }
}

/// 保存した移動ログの合計・走行の時間と平均速度
class _SummaryRow extends StatelessWidget {
  final RideDurations durations;
  final double distanceMeters;

  const _SummaryRow({required this.durations, required this.distanceMeters});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget item(String label, String value) => Expanded(
          child: Column(
            children: [
              Text(label, style: theme.textTheme.bodySmall),
              Text(value, style: theme.textTheme.titleMedium),
            ],
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          item('合計', formatRideDuration(durations.total)),
          item('走行', formatRideDuration(durations.moving)),
          item('平均速度', formatAverageSpeed(distanceMeters, durations.moving)),
        ],
      ),
    );
  }
}
