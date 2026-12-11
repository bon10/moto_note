import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../models/bike.dart';
import '../../app_lock/app_lock.dart';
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
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('通知'),
            subtitle: const Text('走行距離がメンテナンス項目の次回の目安距離を超えたときの通知'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/notifications'),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.lock_outline),
            title: const Text('アプリのロック'),
            subtitle: const Text('開くときに Face ID・指紋・パスコードで本人確認する'),
            value: ref.watch(appLockEnabledProvider).value ?? false,
            onChanged: (on) => _setAppLock(context, ref, on),
          ),
          // 本アプリが使っている部品（flutter_map など）のライセンスは、著作権の表示とライセンスの文を
          // アプリと一緒に示すことを求めている。Flutter が集めた全部品の分をここで示す
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('ライセンス'),
            subtitle: const Text('本アプリが使っているソフトウェアのライセンス'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'MotoNote',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _setAppLock(BuildContext context, WidgetRef ref, bool on) async {
    if (on) {
      // 本人確認が通ることを確かめてから有効にする。通らない端末で有効にすると、アプリを開けなくなるため
      final result = await ref.read(deviceAuthenticatorProvider).authenticate();
      if (result != UnlockResult.success) {
        if (result == UnlockResult.notAvailable && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('この端末に Face ID・指紋・パスコードが設定されていないため、ロックを使えません'),
          ));
        }
        return;
      }
    }
    await ref.read(appLockEnabledProvider.notifier).set(on);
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

