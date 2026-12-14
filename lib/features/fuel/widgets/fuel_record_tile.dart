import '../../../core/utils/distance.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../models/fuel_record.dart';
import '../fuel_format.dart';

/// 給油記録 1 件分の一覧表示。押すと編集の画面を開く（給油記録には詳細の画面が無いため）
class FuelRecordTile extends StatelessWidget {
  final FuelRecord record;

  /// 全バイクの記録を並べるときだけ、どのバイクの記録かを表示する
  final String? bikeName;

  /// メンテナンス記録と同じ一覧に並べるときだけ、給油の記録だと分かるよう名前に「給油」を付ける
  final bool showKind;

  const FuelRecordTile({
    super.key,
    required this.record,
    this.bikeName,
    this.showKind = false,
  });

  @override
  Widget build(BuildContext context) {
    final details = <String>[
      // 時刻が無い記録では、入力していない 0:00 を給油した時刻のように見せないため、日付だけを出す
      DateFormat(record.minuteOfDay == null ? 'yyyy/MM/dd' : 'yyyy/MM/dd H:mm')
          .format(record.dateTime),
      // 走行距離が推定値の記録では、利用者が入力した満タンからの距離を出す。
      // 推定値を入力した値のように見せないため
      if (!record.isMileageEstimated)
        '${formatDistanceKm(record.mileage)}km'
      else if (record.tripDistance != null)
        '満タンから ${formatDistanceKm(record.tripDistance!)}km',
      if (record.cost != null) formatYen(record.cost!),
      if (bikeName != null) bikeName!,
    ];
    final amount = '${formatLiters(record.liters)} L';
    return ListTile(
      leading: const Icon(Icons.local_gas_station),
      title: Text(showKind ? '給油 $amount' : amount),
      subtitle: Text(details.join('・')),
      trailing: record.isFullTank
          ? null
          : const Chip(
              label: Text('満タンでない'), visualDensity: VisualDensity.compact),
      onTap: () => context.push('/fuel/${record.id}/edit'),
    );
  }
}
