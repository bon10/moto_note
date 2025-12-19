import 'package:flutter/material.dart';

/// メンテナンス記録作成・編集フォーム画面（プレースホルダー）
class MaintenanceFormScreen extends StatelessWidget {
  final String? recordId;
  final String? bikeId;

  const MaintenanceFormScreen({
    super.key,
    this.recordId,
    this.bikeId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(recordId != null ? 'メンテナンス編集' : 'メンテナンス記録'),
      ),
      body: Center(
        child: Text(
          recordId != null
              ? 'メンテナンス編集（ID: $recordId）\n実装予定'
              : 'メンテナンス記録作成（BikeID: $bikeId）\n実装予定',
        ),
      ),
    );
  }
}
