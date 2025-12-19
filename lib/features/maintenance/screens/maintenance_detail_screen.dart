import 'package:flutter/material.dart';

/// メンテナンス記録詳細画面（プレースホルダー）
class MaintenanceDetailScreen extends StatelessWidget {
  final String recordId;

  const MaintenanceDetailScreen({
    super.key,
    required this.recordId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('メンテナンス詳細'),
      ),
      body: Center(
        child: Text('メンテナンス詳細（ID: $recordId）\n実装予定'),
      ),
    );
  }
}
