import '../../../core/utils/distance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../models/maintenance_record.dart';
import '../../bikes/providers/bike_provider.dart';
import '../providers/maintenance_provider.dart';
import '../reminder_scheduler.dart';
import '../widgets/maintenance_record_tile.dart';

/// メンテナンス記録の詳細画面
class MaintenanceDetailScreen extends ConsumerWidget {
  final String recordId;

  const MaintenanceDetailScreen({super.key, required this.recordId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordAsync = ref.watch(maintenanceRecordProvider(recordId));
    final categories = ref.watch(maintenanceCategoriesProvider).value ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('メンテナンス記録'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: '編集',
            onPressed: () => context.push('/maintenance/$recordId/edit'),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: '削除',
            onPressed: () => _delete(context, ref),
          ),
        ],
      ),
      body: recordAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('読み込みに失敗しました: $e')),
        data: (record) {
          if (record == null) {
            return const Center(child: Text('記録が見つかりません'));
          }
          final category =
              categories.where((c) => c.id == record.categoryId).firstOrNull;
          final bike = ref.watch(bikeProvider(record.bikeId)).value;
          final number = NumberFormat('#,###');

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                recordTitle(record, category),
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _row(context, Icons.motorcycle, 'バイク', bike?.name ?? '—'),
              _row(context, Icons.calendar_today, '日付',
                  DateFormat('yyyy年MM月dd日').format(record.date)),
              _row(
                  context,
                  Icons.route,
                  '走行距離',
                  record.mileage != null
                      ? '${formatDistanceKm(record.mileage!)}km'
                      : '未入力'),
              _row(
                context,
                record.workType == WorkType.self ? Icons.handyman : Icons.store,
                '作業',
                record.workType == WorkType.self
                    ? 'セルフ'
                    : (record.shopName ?? 'ショップ'),
              ),
              _row(
                context,
                Icons.payments,
                record.workType == WorkType.self ? '部品代など' : '費用',
                record.cost != null ? '¥${number.format(record.cost)}' : '未入力',
              ),
              const SizedBox(height: 24),
              Text('感想', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                record.comment ?? 'なし',
                style: record.comment == null
                    ? TextStyle(color: Colors.grey[600])
                    : null,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          SizedBox(
            width: 100,
            child: Text(label, style: TextStyle(color: Colors.grey[600])),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('記録を削除'),
        content: const Text('この記録を削除しますか？感想も一緒に削除されます。'),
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
    if (confirmed != true || !context.mounted) return;

    try {
      final record = await ref.read(maintenanceRecordProvider(recordId).future);
      await ref.read(maintenanceRepositoryProvider).deleteRecord(recordId);
      if (record != null) {
        await ref.read(reminderSchedulerProvider).refreshBike(record.bikeId);
      }
      if (context.mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('記録を削除しました')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('削除に失敗しました: $e')),
        );
      }
    }
  }
}
