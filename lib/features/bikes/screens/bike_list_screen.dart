import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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

  Widget _buildBikeList(BuildContext context, List bikes) {
    return ListView.builder(
      // 最後のカードが ＋ ボタンに隠れないよう、下に余白をとる
      padding: const EdgeInsets.only(top: 8, bottom: 96),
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
}
