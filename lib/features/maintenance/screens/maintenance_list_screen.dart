import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../bikes/providers/bike_provider.dart';
import '../providers/maintenance_provider.dart';
import '../widgets/maintenance_record_tile.dart';

/// メンテナンス記録一覧画面。バイク詳細の画面から開き、そのバイクの記録を表示する。
///
/// [bikeId] が無いときは全バイクの記録を表示する。下部メニューの「記録」タブは
/// 給油記録も並べるため、この画面ではなく RecordListScreen を使う
class MaintenanceListScreen extends ConsumerWidget {
  final String? bikeId;

  const MaintenanceListScreen({super.key, this.bikeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordsAsync = ref.watch(maintenanceRecordsProvider(bikeId));
    final categories = ref.watch(maintenanceCategoriesProvider).value ?? [];
    final bikes = ref.watch(bikeListProvider).value ?? [];
    final bikeNames = {for (final b in bikes) b.id: b.name};
    final categoriesById = {for (final c in categories) c.id: c};

    final title = bikeId != null && bikeNames[bikeId] != null
        ? '${bikeNames[bikeId]}の記録'
        : 'メンテナンス記録';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      floatingActionButton: bikeId == null
          ? null
          : FloatingActionButton(
              onPressed: () => context.push('/maintenance/new?bikeId=$bikeId'),
              tooltip: '記録する',
              child: const Icon(Icons.add),
            ),
      body: recordsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('読み込みに失敗しました: $e')),
        data: (records) {
          if (bikes.isEmpty) {
            return const Center(child: Text('先にバイクを登録してください'));
          }
          if (records.isEmpty) {
            return const Center(child: Text('メンテナンス記録はまだありません'));
          }
          return ListView.separated(
            // 最後の記録が ＋ ボタンに隠れないよう、下に余白をとる
            padding: const EdgeInsets.only(bottom: 96),
            itemCount: records.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final record = records[index];
              return MaintenanceRecordTile(
                record: record,
                category: categoriesById[record.categoryId],
                bikeName: bikeId == null ? bikeNames[record.bikeId] : null,
              );
            },
          );
        },
      ),
    );
  }
}
