import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../models/ride_log.dart';
import '../../bikes/providers/bike_provider.dart';
import '../location_permission.dart';
import '../providers/ride_log_provider.dart';
import '../ride_actions.dart';
import '../ride_recorder.dart';
import '../ride_tracker.dart';

/// 移動ログを始める画面。バイクを選んで「記録を始める」を押す
class RideStartScreen extends ConsumerStatefulWidget {
  final String? bikeId;

  const RideStartScreen({super.key, this.bikeId});

  @override
  ConsumerState<RideStartScreen> createState() => _RideStartScreenState();
}

class _RideStartScreenState extends ConsumerState<RideStartScreen> {
  String? _bikeId;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    _bikeId = widget.bikeId;
  }

  Future<void> _start() async {
    final bikeId = _bikeId;
    if (bikeId == null || _starting) return;
    setState(() => _starting = true);
    try {
      final auth = await ensureRideLocationPermission(
          context, ref.read(rideTrackerProvider));
      if (auth == null || !mounted) return;
      final ride = await _startRide(bikeId);
      if (ride == null || !mounted) return;
      context.pushReplacement('/rides/${ride.id}');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('記録を始められませんでした: $e'),
          backgroundColor: Colors.red,
        ));
      }
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<RideLog?> _startRide(String bikeId) async {
    final recorder = ref.read(rideRecorderProvider);
    try {
      return await recorder.start(bikeId);
    } on RideAlreadyActiveException catch (e) {
      // この画面を開いている間に別の画面から記録を始めていた場合
      if (!mounted) return null;
      final restart = await confirmRestartRide(context);
      if (restart != true || !mounted) return null;
      final finished = await finishRide(context, ref, e.active);
      if (finished == RideFinishOutcome.failed) return null;
      return await recorder.start(bikeId);
    }
  }

  static String _stopAfterLabel() {
    final d = RideTrackingConfig.standard.stopAfter;
    return d.inMinutes > 0 ? ' ${d.inMinutes} 分' : ' ${d.inSeconds} 秒';
  }

  @override
  Widget build(BuildContext context) {
    final bikes = ref.watch(bikeListProvider).value ?? [];
    final bikeId =
        bikes.any((b) => b.id == _bikeId) ? _bikeId : bikes.firstOrNull?.id;
    _bikeId = bikeId;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('移動ログ')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: bikeId,
            decoration: const InputDecoration(labelText: 'バイク'),
            items: [
              for (final b in bikes)
                DropdownMenuItem(value: b.id, child: Text(b.name)),
            ],
            onChanged: (value) => setState(() => _bikeId = value),
          ),
          const SizedBox(height: 24),
          Text(
            '記録を始めると、保存するまで走った経路と距離を記録します。'
            '同じ場所に${_stopAfterLabel()}とどまると停車とし、走り出すと自動で記録を再開します。\n'
            '保存すると、走った距離をバイクの走行距離に足します。',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Text(
            '位置情報は端末の中にだけ保存し、外には送りません。',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 32),
          SizedBox(
            height: 72,
            child: FilledButton.icon(
              onPressed: bikeId == null || _starting ? null : _start,
              icon: _starting
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.play_arrow, size: 32),
              label: Text('記録を始める',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(color: theme.colorScheme.onPrimary)),
            ),
          ),
        ],
      ),
    );
  }
}
