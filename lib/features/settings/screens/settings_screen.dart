import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// 設定画面
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
}
