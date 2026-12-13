import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../fuel_economy.dart';
import '../fuel_format.dart';
import '../providers/fuel_provider.dart';

/// バイク詳細画面に出す燃費の要約と、給油の記録・燃費画面への入口
class BikeFuelSection extends ConsumerWidget {
  final String bikeId;

  const BikeFuelSection({super.key, required this.bikeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final intervals = ref.watch(fuelIntervalsProvider(bikeId)).value ?? [];
    final average = averageKmPerLiter(intervals);
    final latest = intervals.isEmpty ? null : intervals.last.kmPerLiter;
    final theme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('燃費',
                  style:
                      theme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () => context.push('/bikes/$bikeId/fuel'),
                child: const Text('グラフと履歴'),
              ),
            ],
          ),
          Text(
            average == null
                ? '満タンの給油を 2 回記録するか、満タンからの距離で 1 回記録すると、燃費を表示します'
                : '平均 ${formatKmPerLiter(average)}・直近 ${formatKmPerLiter(latest!)}',
            style: average == null
                ? theme.bodyMedium?.copyWith(color: Colors.grey)
                : theme.titleMedium,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => context.push('/fuel/new?bikeId=$bikeId'),
              icon: const Icon(Icons.local_gas_station),
              label: const Text('給油を記録'),
            ),
          ),
        ],
      ),
    );
  }
}
