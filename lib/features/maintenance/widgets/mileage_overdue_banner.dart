import '../../../core/utils/distance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/maintenance_provider.dart';
import '../reminder.dart';

/// 記録を保存した直後のメッセージ。保存で走行距離が次回の目安距離を超えた項目があれば、あわせて知らせる。
///
/// 走行距離を入力した本人は画面を見ているので、端末の通知ではなくここで知らせる
void showSavedSnackBar(
  BuildContext context,
  String message,
  List<MaintenanceReminder> newlyOverdue,
) {
  final messenger = ScaffoldMessenger.of(context);
  if (newlyOverdue.isEmpty) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
    return;
  }
  final names = newlyOverdue.map((r) => r.category.name).join('・');
  messenger.showSnackBar(SnackBar(
    content: Text('$message\n走行距離が$namesの次回の目安距離を超えました'),
    duration: const Duration(seconds: 6),
  ));
}

/// ホームの上部に出す、走行距離が次回の目安距離を超えた項目のお知らせ。
///
/// 「確認した」を押すまで出し続ける。保存直後のメッセージは数秒で消えるため、見逃しても後から気付けるようにする
class MileageOverdueBanner extends ConsumerWidget {
  const MileageOverdueBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notices =
        ref.watch(unacknowledgedMileageOverduesProvider).value ?? [];
    if (notices.isEmpty) return const SizedBox.shrink();

    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      color: colors.errorContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.error, color: colors.onErrorContainer),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '走行距離がメンテナンス項目の次回の目安距離を超えました',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(color: colors.onErrorContainer),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            for (final n in notices) _NoticeRow(notice: n),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => ref
                    .read(maintenanceRepositoryProvider)
                    .acknowledgeMileageOverdues(notices),
                child: const Text('確認した'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoticeRow extends ConsumerWidget {
  const _NoticeRow({required this.notice});

  final MileageOverdueNotice notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 何 km 超えたかを添えて、どれくらい急ぐべきかが分かるようにする
    final reminders =
        ref.watch(maintenanceRemindersProvider(notice.bikeId)).value ?? [];
    final km = reminders
        .where((r) => r.category.id == notice.categoryId)
        .firstOrNull
        ?.remainingKm;
    final over = km != null && km <= 0 ? '（${formatDistanceKm(-km)}km 超過）' : '';
    return InkWell(
      onTap: () => context.push('/bikes/${notice.bikeId}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          '${notice.bikeName}：${notice.categoryName}$over',
          style:
              TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
        ),
      ),
    );
  }
}
