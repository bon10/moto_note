import '../../../core/utils/distance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../providers/maintenance_provider.dart';
import '../reminder.dart';
import 'maintenance_record_tile.dart';

/// バイク詳細画面に出す「次のメンテナンス」と「メンテナンス履歴（最新 5 件）」
class BikeMaintenanceSection extends ConsumerWidget {
  final String bikeId;

  const BikeMaintenanceSection({super.key, required this.bikeId});

  static const _recentCount = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminders = ref.watch(maintenanceRemindersProvider(bikeId));
    final records = ref.watch(maintenanceRecordsProvider(bikeId));
    final categories = ref.watch(maintenanceCategoriesProvider).value ?? [];
    final categoriesById = {for (final c in categories) c.id: c};
    final titleStyle = Theme.of(context)
        .textTheme
        .titleLarge
        ?.copyWith(fontWeight: FontWeight.bold);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text('次のメンテナンス', style: titleStyle),
        ),
        reminders.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => _message(context, '読み込みに失敗しました: $e'),
          data: (list) => list.isEmpty
              ? _message(context, '間隔を設定した項目を一度記録すると、次の時期を表示します')
              : Column(
                  children: [for (final r in list) _ReminderTile(reminder: r)],
                ),
        ),
        const Divider(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('メンテナンス履歴', style: titleStyle),
              TextButton(
                onPressed: () => context.push('/bikes/$bikeId/maintenance'),
                child: const Text('すべて見る'),
              ),
            ],
          ),
        ),
        records.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => _message(context, '読み込みに失敗しました: $e'),
          data: (list) => list.isEmpty
              ? _message(context, 'メンテナンス記録はまだありません')
              : Column(
                  children: [
                    for (final record in list.take(_recentCount))
                      MaintenanceRecordTile(
                        record: record,
                        category: categoriesById[record.categoryId],
                      ),
                  ],
                ),
        ),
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

class _ReminderTile extends StatelessWidget {
  final MaintenanceReminder reminder;

  const _ReminderTile({required this.reminder});

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (reminder.status) {
      ReminderStatus.overdue => (Colors.red, Icons.error),
      ReminderStatus.soon => (Colors.orange, Icons.warning_amber),
      ReminderStatus.ok => (Colors.green, Icons.check_circle_outline),
    };
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(reminder.category.name),
      subtitle: Text(remainingLabel(reminder)),
    );
  }
}

/// 残りの表示（例：「あと 500km・2026/05/30 まで あと 12 日」）
String remainingLabel(MaintenanceReminder r) {
  final parts = <String>[];
  final km = r.remainingKm;
  if (km != null) {
    parts.add(km > 0
        ? 'あと ${formatDistanceKm(km)}km'
        : '${formatDistanceKm(-km)}km 超過');
  }
  final days = r.remainingDays;
  if (days != null) {
    final date = DateFormat('yyyy/MM/dd').format(r.dueDate!);
    parts.add(days >= 0 ? '$date まで あと $days 日' : '$date から ${-days} 日経過');
  }
  if (parts.isEmpty) {
    // 距離の間隔だけがあり、前回の記録に走行距離が無い場合
    return '前回の記録に走行距離が無いため計算できません';
  }
  return parts.join('・');
}
