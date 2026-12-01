import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../models/fuel_record.dart';
import '../../../models/maintenance_category.dart';
import '../../../models/maintenance_record.dart';
import '../../maintenance/providers/maintenance_provider.dart';
import '../../maintenance/widgets/maintenance_record_tile.dart';
import '../fuel_economy.dart';
import '../fuel_format.dart';
import '../providers/fuel_provider.dart';
import '../widgets/fuel_economy_chart.dart';

/// バイクごとの燃費画面。平均燃費・燃費の推移・メンテナンス記録の前後比較・給油履歴を表示する
class FuelEconomyScreen extends ConsumerStatefulWidget {
  final String bikeId;

  const FuelEconomyScreen({super.key, required this.bikeId});

  @override
  ConsumerState<FuelEconomyScreen> createState() => _FuelEconomyScreenState();
}

class _FuelEconomyScreenState extends ConsumerState<FuelEconomyScreen> {
  /// グラフに縦線を引く項目。null のあいだは [_defaultMarkerCategoryIds] を使う
  Set<String>? _markerCategoryIds;
  String? _highlightedRecordId;

  /// 初期表示で縦線を引く項目は、間隔を設定していない項目（カスタム・その他など）。
  /// オイル交換やチェーン清掃のように定期的に行う項目まで線を引くと、
  /// 燃調やマフラー交換のような一度きりの変更が線に埋もれるため
  Set<String> _defaultMarkerCategoryIds(List<MaintenanceCategory> categories) =>
      {
        for (final c in categories)
          if (!c.hasInterval) c.id
      };

  @override
  Widget build(BuildContext context) {
    final fuelRecords = ref.watch(fuelRecordsProvider(widget.bikeId));
    final intervals = ref.watch(fuelIntervalsProvider(widget.bikeId));
    final maintenance = ref.watch(maintenanceRecordsProvider(widget.bikeId));
    final categories = ref.watch(maintenanceCategoriesProvider).value ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('燃費')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/fuel/new?bikeId=${widget.bikeId}'),
        icon: const Icon(Icons.local_gas_station),
        label: const Text('給油を記録'),
      ),
      body: switch ((fuelRecords, intervals, maintenance)) {
        (AsyncError(:final error), _, _) ||
        (_, AsyncError(:final error), _) ||
        (_, _, AsyncError(:final error)) =>
          Center(child: Text('読み込みに失敗しました: $error')),
        (
          AsyncData(value: final records),
          AsyncData(value: final ivs),
          AsyncData(value: final mRecords)
        ) =>
          _buildContent(context, records, ivs, mRecords, categories),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<FuelRecord> records,
    List<FuelEconomyInterval> intervals,
    List<MaintenanceRecord> maintenance,
    List<MaintenanceCategory> categories,
  ) {
    final categoriesById = {for (final c in categories) c.id: c};
    final selected =
        _markerCategoryIds ?? _defaultMarkerCategoryIds(categories);
    // maintenance は新しい順
    final markers =
        maintenance.where((r) => selected.contains(r.categoryId)).toList();
    final average = averageKmPerLiter(intervals);
    final titleStyle = Theme.of(context)
        .textTheme
        .titleLarge
        ?.copyWith(fontWeight: FontWeight.bold);

    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        _SummaryCard(records: records, intervals: intervals),
        if (intervals.isEmpty)
          _message(context, '満タンの給油を 2 回記録すると、燃費を表示します')
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text('燃費の推移', style: titleStyle),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 16, 24, 8),
            child: SizedBox(
              height: 240,
              child: FuelEconomyChart(
                intervals: intervals,
                markers: markers,
                highlightedRecordId: _highlightedRecordId,
                average: average,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              '点は満タンから次の満タンまでの燃費、破線は平均、縦線はメンテナンス記録です',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const Divider(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('記録の前後の燃費', style: titleStyle),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              '記録の前後それぞれ最大 $comparisonIntervalCount 区間の燃費を比べます。'
              '燃費は季節や走り方でも変わるため、差が作業によるものとは限りません',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final c in categories)
                  FilterChip(
                    label: Text(c.name),
                    selected: selected.contains(c.id),
                    onSelected: (on) => setState(() {
                      _markerCategoryIds = {...selected};
                      on
                          ? _markerCategoryIds!.add(c.id)
                          : _markerCategoryIds!.remove(c.id);
                    }),
                  ),
              ],
            ),
          ),
          if (markers.isEmpty)
            _message(context, '選んだ項目のメンテナンス記録はありません')
          else
            for (final m in markers)
              _ComparisonTile(
                comparison: compareFuelEconomy(m, intervals),
                category: categoriesById[m.categoryId],
                highlighted: m.id == _highlightedRecordId,
                onTap: () => setState(() {
                  _highlightedRecordId =
                      _highlightedRecordId == m.id ? null : m.id;
                }),
              ),
        ],
        const Divider(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('給油履歴', style: titleStyle),
        ),
        if (records.isEmpty)
          _message(context, '給油記録はまだありません')
        else
          for (final r in records) _FuelRecordTile(record: r),
      ],
    );
  }

  Widget _message(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(color: Colors.grey),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final List<FuelRecord> records;
  final List<FuelEconomyInterval> intervals;

  const _SummaryCard({required this.records, required this.intervals});

  @override
  Widget build(BuildContext context) {
    final average = averageKmPerLiter(intervals);
    final latest = intervals.isEmpty ? null : intervals.last.kmPerLiter;
    final price = averagePricePerLiter(records);
    final costPerKm =
        (price != null && average != null) ? price / average : null;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 24,
          runSpacing: 16,
          children: [
            _stat(context, '平均燃費',
                average == null ? '—' : formatKmPerLiter(average)),
            _stat(context, '直近の燃費',
                latest == null ? '—' : formatKmPerLiter(latest)),
            _stat(context, '平均単価',
                price == null ? '—' : '${formatYen(price)} /L'),
            _stat(context, '1km あたりの燃料代',
                costPerKm == null ? '—' : '¥${costPerKm.toStringAsFixed(1)}'),
          ],
        ),
      ),
    );
  }

  Widget _stat(BuildContext context, String label, String value) {
    final theme = Theme.of(context).textTheme;
    return SizedBox(
      width: 140,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.bodySmall),
          const SizedBox(height: 4),
          Text(value,
              style: theme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _ComparisonTile extends StatelessWidget {
  final FuelEconomyComparison comparison;
  final MaintenanceCategory? category;
  final bool highlighted;
  final VoidCallback onTap;

  const _ComparisonTile({
    required this.comparison,
    required this.category,
    required this.highlighted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final record = comparison.record;
    final before = comparison.beforeKmPerLiter;
    final after = comparison.afterKmPerLiter;
    final change = comparison.changePercent;

    final String result;
    if (before == null && after == null) {
      result = '前後とも燃費の区間がありません';
    } else if (before == null) {
      result = '後 ${formatKmPerLiter(after!)}（前の区間がありません）';
    } else if (after == null) {
      result = '前 ${formatKmPerLiter(before)}（後の区間がありません）';
    } else {
      final sign = change! >= 0 ? '+' : '';
      result = '前 ${formatKmPerLiter(before)} → 後 ${formatKmPerLiter(after)}'
          '（$sign${change.toStringAsFixed(1)}%）';
    }

    return ListTile(
      selected: highlighted,
      leading: Icon(highlighted
          ? Icons.radio_button_checked
          : Icons.radio_button_unchecked),
      title: Text(recordTitle(record, category)),
      subtitle:
          Text('${DateFormat('yyyy/MM/dd').format(record.date)}\n$result'),
      isThreeLine: true,
      onTap: onTap,
    );
  }
}

class _FuelRecordTile extends StatelessWidget {
  final FuelRecord record;

  const _FuelRecordTile({required this.record});

  @override
  Widget build(BuildContext context) {
    final details = <String>[
      DateFormat('yyyy/MM/dd').format(record.date),
      '${NumberFormat('#,###').format(record.mileage)}km',
      if (record.cost != null) formatYen(record.cost!),
    ];
    return ListTile(
      leading: const Icon(Icons.local_gas_station),
      title: Text('${formatLiters(record.liters)} L'),
      subtitle: Text(details.join('・')),
      trailing: record.isFullTank
          ? null
          : const Chip(
              label: Text('満タンでない'), visualDensity: VisualDensity.compact),
      onTap: () => context.push('/fuel/${record.id}/edit'),
    );
  }
}
