import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../models/bike.dart';
import '../../maintenance/providers/maintenance_provider.dart';
import '../../maintenance/reminder.dart';
import '../../maintenance/widgets/bike_maintenance_section.dart';
import '../../maintenance/widgets/mileage_overdue_banner.dart';
import '../../ride_log/widgets/ride_log_tile.dart';
import '../providers/bike_provider.dart';
import '../widgets/bike_card.dart';

/// バイク一覧画面（下部メニューの「ホーム」）。
///
/// バイクの追加ボタンは置かない。追加はめったに使わず、よく押すバイクのカードや
/// ＋ ボタンの近くに置くとグローブで押し間違えるため、設定から行う
class BikeListScreen extends ConsumerWidget {
  const BikeListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bikesAsync = ref.watch(bikeListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('マイバイク')),
      body: bikesAsync.when(
        data: (bikes) {
          // バイクが 0 件のときはルーターがバイクの登録の入口へ移すので、ここでは一覧だけを扱う
          return _buildBikeList(context, bikes);
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('エラーが発生しました: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(bikeListProvider),
                child: const Text('再読み込み'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBikeList(BuildContext context, List<Bike> bikes) {
    return ListView.builder(
      // 最後のカードが ＋ ボタンに隠れないよう、下に余白をとる
      padding: const EdgeInsets.only(top: 8, bottom: 96),
      itemCount: bikes.length + 2,
      itemBuilder: (context, index) {
        if (index == 0) return const ActiveRideBanner();
        if (index == 1) return const MileageOverdueBanner();
        return _BikeListItem(bike: bikes[index - 2]);
      },
    );
  }
}

class _BikeListItem extends ConsumerWidget {
  final Bike bike;

  const _BikeListItem({required this.bike});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 記録は新しい順に並んでいる
    final lastRecord =
        ref.watch(maintenanceRecordsProvider(bike.id)).value?.firstOrNull;
    // バイク詳細の「次のメンテナンス」の先頭と同じ項目を出す。過ぎている項目ほど先に並ぶ
    final nextReminder =
        ref.watch(maintenanceRemindersProvider(bike.id)).value?.firstOrNull;

    return BikeCard(
      bike: bike,
      onTap: () => context.push('/bikes/${bike.id}'),
      lastMaintenanceDate: lastRecord == null
          ? null
          : DateFormat('yyyy/MM/dd').format(lastRecord.date),
      nextMaintenanceInfo: nextReminder == null
          ? null
          : '${nextReminder.category.name}（${remainingLabel(nextReminder)}）',
      nextMaintenanceOverdue: nextReminder?.status == ReminderStatus.overdue,
    );
  }
}
