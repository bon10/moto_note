import 'package:flutter/material.dart';

/// ふりかえり画面（プレースホルダー）。
///
/// 走行距離・燃費・費用を期間ごとにまとめる予定。旧称「集計」
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ふりかえり'),
      ),
      body: const Center(
        child: Text('ふりかえり（準備中）'),
      ),
    );
  }
}
