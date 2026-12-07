import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../bikes/providers/bike_provider.dart';
import '../../fuel/providers/fuel_provider.dart';
import '../../fuel/widgets/fuel_record_tile.dart';
import '../../maintenance/providers/maintenance_provider.dart';
import '../../maintenance/widgets/maintenance_record_tile.dart';
import '../../ride_log/providers/ride_log_provider.dart';
import '../../ride_log/widgets/ride_log_tile.dart';
import '../record_entry.dart';
import '../../shell/bike_filter.dart';

/// 下部メニューの「記録」タブ。メンテナンス・給油の記録と移動ログを日付の新しい順に 1 つの一覧に並べる。
///
/// 記録の追加は外枠の ＋ ボタンに任せる
class RecordListScreen extends ConsumerStatefulWidget {
  const RecordListScreen({super.key});

  @override
  ConsumerState<RecordListScreen> createState() => _RecordListScreenState();
}

class _RecordListScreenState extends ConsumerState<RecordListScreen> {
  RecordFilter _filter = RecordFilter.all;
  String? _bikeId;

  @override
  Widget build(BuildContext context) {
    final maintenanceAsync = ref.watch(maintenanceRecordsProvider(null));
    final fuelAsync = ref.watch(allFuelRecordsProvider);
    final rides = ref.watch(allRideLogsProvider).value ?? [];
    final categories = ref.watch(maintenanceCategoriesProvider).value ?? [];
    final bikes = ref.watch(bikeListProvider).value ?? [];
    final bikeNames = {for (final b in bikes) b.id: b.name};
    final categoriesById = {for (final c in categories) c.id: c};
    // 絞り込んでいたバイクが削除されたら、全バイクの表示に戻す
    final bikeId = bikeNames.containsKey(_bikeId) ? _bikeId : null;
    final showBikeName = bikeId == null && bikes.length > 1;

    final Widget list;
    if (maintenanceAsync.hasError || fuelAsync.hasError) {
      list = Center(
          child: Text(
              '読み込みに失敗しました: ${maintenanceAsync.error ?? fuelAsync.error}'));
    } else if (!maintenanceAsync.hasValue || !fuelAsync.hasValue) {
      list = const Center(child: CircularProgressIndicator());
    } else {
      final entries = mergeRecords(
        maintenance: maintenanceAsync.value!,
        fuel: fuelAsync.value!,
        rides: rides,
        filter: _filter,
        bikeId: bikeId,
      );
      list = entries.isEmpty
          ? const Center(child: Text('記録はまだありません'))
          : _RecordList(
              entries: entries,
              itemBuilder: (entry) => switch (entry) {
                MaintenanceEntry(:final record) => MaintenanceRecordTile(
                    record: record,
                    category: categoriesById[record.categoryId],
                    bikeName: showBikeName ? bikeNames[record.bikeId] : null,
                  ),
                FuelEntry(:final record) => FuelRecordTile(
                    record: record,
                    bikeName: showBikeName ? bikeNames[record.bikeId] : null,
                    showKind: true,
                  ),
                RideLogEntry(:final ride) => RideLogTile(
                    ride: ride,
                    bikeName: showBikeName ? bikeNames[ride.bikeId] : null,
                  ),
              },
            );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('記録')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<RecordFilter>(
                segments: [
                  for (final f in RecordFilter.values)
                    ButtonSegment(value: f, label: Text(f.label)),
                ],
                selected: {_filter},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() => _filter = s.first),
              ),
            ),
          ),
          if (bikes.length > 1)
            BikeFilter(
              bikes: bikes,
              selectedBikeId: bikeId,
              onChanged: (id) => setState(() => _bikeId = id),
            ),
          const SizedBox(height: 8),
          Expanded(child: list),
        ],
      ),
    );
  }
}

/// 記録を月ごとの見出しで区切って並べる
class _RecordList extends StatelessWidget {
  final List<RecordEntry> entries;
  final Widget Function(RecordEntry) itemBuilder;

  const _RecordList({required this.entries, required this.itemBuilder});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final children = <Widget>[];
    DateTime? month;
    for (final entry in entries) {
      final m = DateTime(entry.date.year, entry.date.month);
      if (m != month) {
        month = m;
        children.add(Container(
          width: double.infinity,
          color: theme.colorScheme.surfaceContainerHighest,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Text(DateFormat('yyyy年M月').format(m),
              style: theme.textTheme.labelLarge),
        ));
      } else {
        children.add(const Divider(height: 1));
      }
      children.add(itemBuilder(entry));
    }
    return ListView(
      // 最後の記録が ＋ ボタンに隠れないよう、下に余白をとる
      padding: const EdgeInsets.only(bottom: 96),
      children: children,
    );
  }
}
