import '../../core/utils/distance.dart';
import '../../models/bike.dart';
import '../../models/maintenance_category.dart';
import '../../models/maintenance_record.dart';

enum ReminderStatus {
  /// 距離・期間のどちらかが次回の時期を過ぎた
  overdue,

  /// 次回の時期が近い（残りが間隔の 1 割以下、または 14 日以内）
  soon,
  ok,
}

/// あるバイクのある項目について、次回のメンテナンス時期
class MaintenanceReminder {
  final MaintenanceCategory category;
  final MaintenanceRecord lastRecord;

  /// 次回の走行距離（km）。前回の記録に走行距離が無いか、距離の間隔が無い項目では null
  final double? dueMileage;

  /// 次回の日付。期間の間隔が無い項目では null
  final DateTime? dueDate;

  /// 次回までの残り距離（km）。過ぎていれば 0 以下
  final double? remainingKm;

  /// 次回までの残り日数。過ぎていれば負の値
  final int? remainingDays;
  final ReminderStatus status;

  const MaintenanceReminder({
    required this.category,
    required this.lastRecord,
    required this.dueMileage,
    required this.dueDate,
    required this.remainingKm,
    required this.remainingDays,
    required this.status,
  });

  bool get isOverdueByMileage => remainingKm != null && remainingKm! <= 0;
}

const _soonDays = 14;

/// バイクごとに、間隔を設定した項目の次回時期を求める。
///
/// 前回の記録が無い項目は、起点が分からないため結果に含めない。
/// 並び順は「過ぎている → 近い → 余裕あり」。
List<MaintenanceReminder> computeReminders({
  required Bike bike,
  required List<MaintenanceCategory> categories,
  required List<MaintenanceRecord> records,
  required DateTime now,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final reminders = <MaintenanceReminder>[];

  for (final category in categories.where((c) => c.hasInterval)) {
    final last = latestRecord(
      records.where((r) => r.bikeId == bike.id && r.categoryId == category.id),
    );
    if (last == null) continue;

    final dueMileage = (category.intervalKm != null && last.mileage != null)
        ? roundToTenthKm(last.mileage! + category.intervalKm!)
        : null;
    final dueDate = category.intervalMonths != null
        ? addMonths(last.date, category.intervalMonths!)
        : null;
    final remainingKm = dueMileage != null
        ? roundToTenthKm(dueMileage - bike.currentMileage)
        : null;
    final remainingDays = dueDate?.difference(today).inDays;

    reminders.add(MaintenanceReminder(
      category: category,
      lastRecord: last,
      dueMileage: dueMileage,
      dueDate: dueDate,
      remainingKm: remainingKm,
      remainingDays: remainingDays,
      status: _status(category, remainingKm, remainingDays),
    ));
  }

  reminders.sort((a, b) => a.status.index.compareTo(b.status.index));
  return reminders;
}

ReminderStatus _status(
  MaintenanceCategory category,
  double? remainingKm,
  int? remainingDays,
) {
  final kmOverdue = remainingKm != null && remainingKm <= 0;
  final daysOverdue = remainingDays != null && remainingDays < 0;
  if (kmOverdue || daysOverdue) return ReminderStatus.overdue;

  final kmSoon = remainingKm != null &&
      category.intervalKm != null &&
      remainingKm <= category.intervalKm! / 10;
  final daysSoon = remainingDays != null && remainingDays <= _soonDays;
  if (kmSoon || daysSoon) return ReminderStatus.soon;

  return ReminderStatus.ok;
}

/// 日付が新しい記録を返す。同じ日なら走行距離が大きい方
MaintenanceRecord? latestRecord(Iterable<MaintenanceRecord> records) {
  MaintenanceRecord? latest;
  for (final r in records) {
    if (latest == null) {
      latest = r;
      continue;
    }
    final byDate = r.date.compareTo(latest.date);
    if (byDate > 0 ||
        (byDate == 0 && (r.mileage ?? 0) > (latest.mileage ?? 0))) {
      latest = r;
    }
  }
  return latest;
}

/// [months] か月後の同じ日。その月に同じ日が無ければ月末にする（1/31 + 1 か月 → 2/28 など）
DateTime addMonths(DateTime date, int months) {
  final monthIndex = date.month - 1 + months;
  final year = date.year + monthIndex ~/ 12;
  final month = monthIndex % 12 + 1;
  final lastDay = DateTime(year, month + 1, 0).day;
  final day = date.day > lastDay ? lastDay : date.day;
  return DateTime(year, month, day);
}
