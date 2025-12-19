import 'package:flutter/material.dart';

/// 設定画面（プレースホルダー）
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('設定'),
      ),
      body: const Center(
        child: Text('設定画面（実装予定）'),
      ),
    );
  }
}
