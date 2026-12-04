import 'package:flutter/material.dart';
import '../../../core/services/image_store.dart';
import '../../../models/bike.dart';

/// バイク一覧で使用するカードウィジェット
class BikeCard extends StatelessWidget {
  final Bike bike;
  final VoidCallback onTap;
  final String? lastMaintenanceDate;
  final String? nextMaintenanceInfo;

  /// 次回の時期を過ぎているか。過ぎていれば赤で出し、まだの項目と見分けられるようにする
  final bool nextMaintenanceOverdue;

  const BikeCard({
    super.key,
    required this.bike,
    required this.onTap,
    this.lastMaintenanceDate,
    this.nextMaintenanceInfo,
    this.nextMaintenanceOverdue = false,
  });

  @override
  Widget build(BuildContext context) {
    // バイク詳細の「次のメンテナンス」で過ぎた項目に使う色と揃える
    final nextColor = nextMaintenanceOverdue
        ? Colors.red
        : Theme.of(context).colorScheme.primary;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // バイク画像
              _buildImage(),
              const SizedBox(width: 16),

              // バイク情報
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // バイク名
                    Text(
                      bike.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // 車種
                    Text(
                      '${bike.manufacturer ?? ''} ${bike.model}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),

                    // 最終メンテナンス日
                    if (lastMaintenanceDate != null) ...[
                      Row(
                        children: [
                          Icon(
                            Icons.build,
                            size: 16,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '最終: $lastMaintenanceDate',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],

                    // 次回メンテナンス予定
                    if (nextMaintenanceInfo != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            nextMaintenanceOverdue ? Icons.error : Icons.notifications_active,
                            size: 16,
                            color: nextColor,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '次回: $nextMaintenanceInfo',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: nextColor,
                                  ),
                              // 項目名のあとに残りの距離・日数が続く。1 行では残りが切れて見えないため 2 行まで出す
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              // 矢印アイコン
              Icon(
                Icons.chevron_right,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (bike.imageFileName != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          ImageStore.instance.bikeImageFile(bike.imageFileName!),
          width: 80,
          height: 80,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
        ),
      );
    } else {
      return _buildPlaceholder();
    }
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        Icons.motorcycle,
        size: 40,
        color: Colors.grey[400],
      ),
    );
  }
}
