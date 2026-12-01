import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../models/bike.dart';
import '../../bikes/providers/bike_provider.dart';
import '../providers/main_bike_provider.dart';

/// 設定画面
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bikes = ref.watch(bikeListProvider).value ?? [];
    final mainBikeId = ref.watch(mainBikeProvider).value;
    final mainBike = bikes.where((b) => b.id == mainBikeId).firstOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('設定')),
      body: ListView(
        children: [
          // 2 台目以降のバイクはここから追加する。ホームに置くとグローブで押し間違えるため
          ListTile(
            leading: const Icon(Icons.motorcycle),
            title: const Text('バイクを追加'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/bikes/new'),
          ),
          // 1 台だけなら ＋ ボタンは常にそのバイクを選ぶため、選ぶ意味が無い
          if (bikes.length > 1)
            ListTile(
              leading: const Icon(Icons.star_outline),
              title: const Text('メインのバイク'),
              subtitle: Text(mainBike?.name ?? '設定しない（直前に記録したバイクを選ぶ）'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _chooseMainBike(context, ref, bikes, mainBike?.id),
            ),
          ListTile(
            leading: const Icon(Icons.build),
            title: const Text('メンテナンス項目'),
            subtitle: const Text('項目の追加と、お知らせの間隔'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/categories'),
          ),
        ],
      ),
    );
  }

  Future<void> _chooseMainBike(
    BuildContext context,
    WidgetRef ref,
    List<Bike> bikes,
    String? currentId,
  ) async {
    // 「設定しない」を選んだときと、ダイアログを閉じたときを区別するため、選んだ値を包んで返す
    final choice = await showDialog<({String? bikeId})>(
      context: context,
      builder: (context) {
        Widget option(String label, String? bikeId) => ListTile(
              minTileHeight: 56,
              title: Text(label),
              trailing: bikeId == currentId ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(context, (bikeId: bikeId)),
            );
        return SimpleDialog(
          title: const Text('メインのバイク'),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text('＋ ボタンから記録するとき、最初からこのバイクを選んでおきます'),
            ),
            for (final b in bikes) option(b.name, b.id),
            option('設定しない', null),
          ],
        );
      },
    );
    if (choice != null) {
      await ref.read(mainBikeProvider.notifier).set(choice.bikeId);
    }
  }
}
