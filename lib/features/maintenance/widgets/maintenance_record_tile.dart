import '../../../core/utils/distance.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../models/maintenance_category.dart';
import '../../../models/maintenance_record.dart';

/// メンテナンス記録 1 件分の一覧表示
class MaintenanceRecordTile extends StatelessWidget {
  final MaintenanceRecord record;
  final MaintenanceCategory? category;

  /// 全バイクの記録を並べるときだけ、どのバイクの記録かを表示する
  final String? bikeName;

  const MaintenanceRecordTile({
    super.key,
    required this.record,
    required this.category,
    this.bikeName,
  });

  @override
  Widget build(BuildContext context) {
    final number = NumberFormat('#,###');
    final details = <String>[
      DateFormat('yyyy/MM/dd').format(record.date),
      if (record.mileage != null) '${formatDistanceKm(record.mileage!)}km',
      if (record.cost != null) '¥${number.format(record.cost)}',
      if (bikeName != null) bikeName!,
    ];

    return ListTile(
      leading: Icon(
        category?.isCustomPart == true ? Icons.auto_fix_high : Icons.build,
      ),
      title: Text(recordTitle(record, category)),
      subtitle: Text(details.join('・')),
      trailing: record.workType == WorkType.self
          ? const Chip(label: Text('セルフ'), visualDensity: VisualDensity.compact)
          : null,
      onTap: () => context.push('/maintenance/${record.id}'),
    );
  }
}

/// 一覧や詳細に出す記録の名前。カスタム記録はパーツ名も添える
String recordTitle(MaintenanceRecord record, MaintenanceCategory? category) {
  final name = category?.name ?? '（削除された項目）';
  final part = record.partName;
  return (part != null && part.isNotEmpty) ? '$name：$part' : name;
}
