import '../../../core/utils/distance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../bikes/providers/bike_provider.dart';
import '../../fuel/fuel_format.dart';
import '../../fuel/providers/fuel_provider.dart';
import '../../maintenance/providers/maintenance_provider.dart';
import '../../ride_log/providers/ride_log_provider.dart';
import '../../shell/bike_filter.dart';
import '../review_summary.dart';

/// 下部メニューの「ふりかえり」タブ。かかったお金・走った距離・燃費を、月か年ごとにまとめる。旧称「集計」
class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  ReviewPeriod _period =
      ReviewPeriod.containing(ReviewUnit.month, DateTime.now());
  String? _bikeId;

  @override
  Widget build(BuildContext context) {
    final maintenanceAsync = ref.watch(maintenanceRecordsProvider(null));
    final fuelAsync = ref.watch(allFuelRecordsProvider);
    final rides = ref.watch(allRideLogsProvider).value ?? [];
    final bikes = ref.watch(bikeListProvider).value ?? [];
    // 絞り込んでいたバイクが削除されたら、全バイクの表示に戻す
    final bikeId = bikes.any((b) => b.id == _bikeId) ? _bikeId : null;

    final Widget body;
    if (maintenanceAsync.hasError || fuelAsync.hasError) {
      body = Center(
          child: Text(
              '読み込みに失敗しました: ${maintenanceAsync.error ?? fuelAsync.error}'));
    } else if (!maintenanceAsync.hasValue || !fuelAsync.hasValue) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = _SummaryView(
        summary: summarizeReview(
          maintenance: maintenanceAsync.value!,
          fuel: fuelAsync.value!,
          rides: rides,
          period: _period,
          bikeId: bikeId,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('ふりかえり')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<ReviewUnit>(
                segments: [
                  for (final u in ReviewUnit.values)
                    ButtonSegment(value: u, label: Text(u.label)),
                ],
                selected: {_period.unit},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() {
                  // 単位を変えたら、今見ている期間の初日を含む期間に移る
                  _period = ReviewPeriod.containing(s.first, _period.start);
                }),
              ),
            ),
          ),
          if (bikes.length > 1)
            BikeFilter(
              bikes: bikes,
              selectedBikeId: bikeId,
              onChanged: (id) => setState(() => _bikeId = id),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                IconButton(
                  iconSize: 32,
                  tooltip: '前の${_period.unit.label}',
                  onPressed: () => setState(() => _period = _period.previous),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    _period.label,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  iconSize: 32,
                  tooltip: '次の${_period.unit.label}',
                  onPressed: () => setState(() => _period = _period.next),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _SummaryView extends StatelessWidget {
  final ReviewSummary summary;

  const _SummaryView({required this.summary});

  @override
  Widget build(BuildContext context) {
    final distance = summary.distanceKm;
    final kmPerLiter = summary.kmPerLiter;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.8,
          children: [
            _Metric(label: 'かかったお金', value: formatYen(summary.totalCost)),
            _Metric(
                label: '走った距離',
                value: distance == null
                    ? '—'
                    : '${formatDistanceKm(distance)} km'),
            _Metric(
                label: '平均燃費',
                value: kmPerLiter == null ? '—' : formatKmPerLiter(kmPerLiter)),
            _Metric(label: '給油', value: '${summary.fuelCount} 回'),
            _Metric(label: '移動ログ', value: '${summary.rideCount} 回'),
          ],
        ),
        const SizedBox(height: 24),
        Text('お金の内訳', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        _CostBar(
            label: 'メンテナンス',
            cost: summary.maintenanceCost,
            total: summary.totalCost),
        const SizedBox(height: 8),
        _CostBar(label: '給油', cost: summary.fuelCost, total: summary.totalCost),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;

  const _Metric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(value, style: theme.textTheme.headlineSmall),
          ),
        ],
      ),
    );
  }
}

class _CostBar extends StatelessWidget {
  final String label;
  final int cost;
  final int total;

  const _CostBar(
      {required this.label, required this.cost, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 96, child: Text(label)),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : cost / total,
              minHeight: 12,
            ),
          ),
        ),
        SizedBox(
          width: 88,
          child: Text(formatYen(cost), textAlign: TextAlign.end),
        ),
      ],
    );
  }
}
