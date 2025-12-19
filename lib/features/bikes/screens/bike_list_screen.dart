import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/bike_provider.dart';
import '../widgets/bike_card.dart';

/// バイク一覧画面
class BikeListScreen extends ConsumerWidget {
  const BikeListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bikesAsync = ref.watch(bikeListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('マイバイク'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
            tooltip: '設定',
          ),
        ],
      ),
      body: bikesAsync.when(
        data: (bikes) {
          if (bikes.isEmpty) {
            return _buildEmptyState(context);
          }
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/bikes/new'),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.motorcycle,
            size: 100,
            color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
          ),
          const SizedBox(height: 24),
          Text(
            'バイクを登録しましょう',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'まだバイクが登録されていません',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey,
                ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () => context.push('/bikes/new'),
            icon: const Icon(Icons.add),
            label: const Text('バイクを追加'),
          ),
        ],
      ),
    );
  }

  Widget _buildBikeList(BuildContext context, List bikes) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: bikes.length,
      itemBuilder: (context, index) {
        final bike = bikes[index];
        return BikeCard(
          bike: bike,
          onTap: () => context.push('/bikes/${bike.id}'),
          // TODO: 最終メンテナンス日と次回メンテナンス予定を取得
          lastMaintenanceDate: null,
          nextMaintenanceInfo: null,
        );
      },
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: 0,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.motorcycle),
          label: 'バイク',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.build),
          label: '記録',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart),
          label: '集計',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings),
          label: '設定',
        ),
      ],
      onTap: (index) {
        switch (index) {
          case 0:
            // Already on bike list screen
            break;
          case 1:
            context.push('/maintenance');
            break;
          case 2:
            context.push('/statistics');
            break;
          case 3:
            context.push('/settings');
            break;
        }
      },
    );
  }
}

