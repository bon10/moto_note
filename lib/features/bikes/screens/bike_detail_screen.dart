import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../../models/bike.dart';
import '../providers/bike_provider.dart';
import '../../../core/services/storage_service.dart';

/// バイク詳細画面
class BikeDetailScreen extends ConsumerWidget {
  final String bikeId;

  const BikeDetailScreen({
    super.key,
    required this.bikeId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bikeAsync = ref.watch(bikeProvider(bikeId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('バイク詳細'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/bikes/$bikeId/edit'),
            tooltip: '編集',
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _showDeleteDialog(context, ref),
            tooltip: '削除',
          ),
        ],
      ),
      body: bikeAsync.when(
        data: (bike) {
          if (bike == null) {
            return const Center(
              child: Text('バイクが見つかりません'),
            );
          }
          return _buildContent(context, ref, bike);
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
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/maintenance/new?bikeId=$bikeId'),
        icon: const Icon(Icons.add),
        label: const Text('メンテナンスを記録'),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, Bike bike) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // バイク画像
          _buildImage(bike),

          // 基本情報
          _buildBasicInfo(context, bike),

          const Divider(height: 32),

          // メンテナンス履歴
          _buildMaintenanceHistory(context),

          const SizedBox(height: 80), // FABのスペース
        ],
      ),
    );
  }

  Widget _buildImage(Bike bike) {
    if (bike.imageUrl != null) {
      return CachedNetworkImage(
        imageUrl: bike.imageUrl!,
        height: 250,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          height: 250,
          color: Colors.grey[200],
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        ),
        errorWidget: (context, url, error) => _buildPlaceholderImage(),
      );
    } else {
      return _buildPlaceholderImage();
    }
  }

  Widget _buildPlaceholderImage() {
    return Container(
      height: 250,
      color: Colors.grey[200],
      child: Icon(
        Icons.motorcycle,
        size: 100,
        color: Colors.grey[400],
      ),
    );
  }

  Widget _buildBasicInfo(BuildContext context, Bike bike) {
    final dateFormat = DateFormat('yyyy年MM月dd日');

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // バイク名
          Text(
            bike.name,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),

          // メーカー・車種
          Text(
            '${bike.manufacturer ?? ''} ${bike.model}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 24),

          // 詳細情報
          _buildInfoRow(
            context,
            Icons.calendar_today,
            '年式',
            bike.year?.toString() ?? '未設定',
          ),
          _buildInfoRow(
            context,
            Icons.speed,
            '排気量',
            bike.displacement != null ? '${bike.displacement}cc' : '未設定',
          ),
          _buildInfoRow(
            context,
            Icons.route,
            '走行距離',
            '${NumberFormat('#,###').format(bike.currentMileage)}km',
          ),
          if (bike.purchaseDate != null)
            _buildInfoRow(
              context,
              Icons.shopping_cart,
              '購入日',
              dateFormat.format(bike.purchaseDate!),
            ),
          if (bike.purchasePrice != null)
            _buildInfoRow(
              context,
              Icons.attach_money,
              '購入価格',
              '¥${NumberFormat('#,###').format(bike.purchasePrice)}',
            ),
          if (bike.licensePlate != null)
            _buildInfoRow(
              context,
              Icons.credit_card,
              'ナンバー',
              bike.licensePlate!,
            ),
          if (bike.color != null)
            _buildInfoRow(
              context,
              Icons.palette,
              'カラー',
              bike.color!,
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaintenanceHistory(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'メンテナンス履歴',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              TextButton(
                onPressed: () => context.push('/maintenance?bikeId=$bikeId'),
                child: const Text('すべて見る'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // TODO: 最新5件のメンテナンス履歴を表示
          Center(
            child: Text(
              'メンテナンス記録はまだありません',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showDeleteDialog(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('バイクを削除'),
        content: const Text(
          'このバイクを削除しますか？\n関連するメンテナンス記録もすべて削除されます。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('削除'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        final bike = await ref.read(bikeProvider(bikeId).future);
        if (bike != null && bike.imageUrl != null) {
          // 画像を削除
          await StorageService.instance.deleteBikeImage(bike.imageUrl!);
        }

        // バイクを削除
        await ref.read(bikeRepositoryProvider).deleteBike(bikeId);

        if (context.mounted) {
          context.pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('バイクを削除しました')),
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
}
