import '../../core/utils/distance.dart';
import 'dart:math';

import '../../models/fuel_record.dart';
import '../../models/maintenance_record.dart';
import '../../models/ride_log.dart';
import '../fuel/fuel_economy.dart';

/// ふりかえりの期間の単位
enum ReviewUnit {
  month('月'),
  year('年');

  final String label;
  const ReviewUnit(this.label);
}

/// ふりかえりで数字をまとめる期間（1 か月または 1 年）
class ReviewPeriod {
  final ReviewUnit unit;

  /// 期間の初日
  final DateTime start;

  ReviewPeriod._(this.unit, this.start);

  /// [date] を含む期間
  factory ReviewPeriod.containing(ReviewUnit unit, DateTime date) {
    return ReviewPeriod._(
      unit,
      unit == ReviewUnit.month
          ? DateTime(date.year, date.month)
          : DateTime(date.year),
    );
  }

  /// 期間の翌日の 0 時。この日時は期間に含めない
  DateTime get end => unit == ReviewUnit.month
      ? DateTime(start.year, start.month + 1)
      : DateTime(start.year + 1);

  ReviewPeriod get previous => unit == ReviewUnit.month
      ? ReviewPeriod._(unit, DateTime(start.year, start.month - 1))
      : ReviewPeriod._(unit, DateTime(start.year - 1));

  ReviewPeriod get next => ReviewPeriod._(unit, end);

  bool contains(DateTime date) => !date.isBefore(start) && date.isBefore(end);

  String get label => unit == ReviewUnit.month
      ? '${start.year}年${start.month}月'
      : '${start.year}年';

  @override
  bool operator ==(Object other) =>
      other is ReviewPeriod && other.unit == unit && other.start == start;

  @override
  int get hashCode => Object.hash(unit, start);
}

/// ふりかえりの画面に出す数字
class ReviewSummary {
  /// 金額を入れたメンテナンス記録の金額の合計（円）
  final int maintenanceCost;

  /// 金額を入れた給油記録の金額の合計（円）
  final int fuelCost;

  /// 走った距離（km）。期間内に走行距離の記録が 1 件も無ければ null
  final double? distanceKm;

  /// 平均燃費（km/L）。期間内に終わった燃費の区間が無ければ null
  final double? kmPerLiter;

  /// 給油した回数
  final int fuelCount;

  /// 期間内に始めて保存した移動ログの数
  final int rideCount;

  const ReviewSummary({
    required this.maintenanceCost,
    required this.fuelCost,
    required this.distanceKm,
    required this.kmPerLiter,
    required this.fuelCount,
    this.rideCount = 0,
  });

  int get totalCost => maintenanceCost + fuelCost;
}

/// [period] の記録をまとめる。[bikeId] が null なら全バイクの記録をまとめる。
///
/// 求め方は doc/08_navigation.md 6 章
ReviewSummary summarizeReview({
  required List<MaintenanceRecord> maintenance,
  required List<FuelRecord> fuel,
  List<RideLog> rides = const [],
  required ReviewPeriod period,
  String? bikeId,
}) {
  bool forBike(String id) => bikeId == null || id == bikeId;
  final bikeMaintenance = maintenance.where((r) => forBike(r.bikeId)).toList();
  final bikeFuel = fuel.where((r) => forBike(r.bikeId)).toList();
  final bikeRides =
      rides.where((r) => forBike(r.bikeId) && !r.isRecording).toList();
  final periodMaintenance =
      bikeMaintenance.where((r) => period.contains(r.date));
  final periodFuel = bikeFuel.where((r) => period.contains(r.date)).toList();

  // 燃費の区間はバイクごとに求める。別のバイクの給油を 1 つの区間にしないため
  final fuelByBike = <String, List<FuelRecord>>{};
  for (final r in bikeFuel) {
    (fuelByBike[r.bikeId] ??= []).add(r);
  }
  final intervals = fuelByBike.values
      .expand(computeFuelIntervals)
      .where((i) => period.contains(i.end.date));

  return ReviewSummary(
    maintenanceCost: periodMaintenance.fold(0, (sum, r) => sum + (r.cost ?? 0)),
    fuelCost: periodFuel.fold(0, (sum, r) => sum + (r.cost ?? 0)),
    distanceKm: _distanceKm(bikeMaintenance, bikeFuel, bikeRides, period),
    kmPerLiter: averageKmPerLiter(intervals),
    fuelCount: periodFuel.length,
    rideCount: bikeRides.where((r) => period.contains(r.startedAt)).length,
  );
}

/// 期間内に走った距離。走行距離は給油記録・走行距離を入れたメンテナンス記録・保存した移動ログから取る。
/// バイクごとに、期間内の走行距離の最大値から、期間より前の
/// 走行距離の最大値を引いて足し合わせる。期間より前に記録が無いバイクは、期間内の最小値から引く。
///
/// 最後に入力した値ではなく最大値を使うのは、古い日付の記録を後から入力しても
/// 距離が負にならないようにするため
double? _distanceKm(
  List<MaintenanceRecord> maintenance,
  List<FuelRecord> fuel,
  List<RideLog> rides,
  ReviewPeriod period,
) {
  // バイクごとの走行距離の記録（日付と走行距離）
  final readings = <String, List<(DateTime, double)>>{};
  void add(String bikeId, DateTime date, double mileage) =>
      (readings[bikeId] ??= []).add((date, mileage));
  for (final r in fuel) {
    add(r.bikeId, r.date, r.mileage);
  }
  for (final r in maintenance) {
    if (r.mileage != null) add(r.bikeId, r.date, r.mileage!);
  }
  // 移動ログは保存した時点の走行距離を、保存した日時の値として使う
  for (final r in rides) {
    if (r.mileageAtEnd != null && r.endedAt != null) {
      add(r.bikeId, r.endedAt!, r.mileageAtEnd!);
    }
  }

  double? total;
  for (final bikeReadings in readings.values) {
    final inPeriod = [
      for (final (date, km) in bikeReadings)
        if (period.contains(date)) km
    ];
    if (inPeriod.isEmpty) continue;
    final before = [
      for (final (date, km) in bikeReadings)
        if (date.isBefore(period.start)) km
    ];
    final from = before.isNotEmpty ? before.reduce(max) : inPeriod.reduce(min);
    total =
        roundToTenthKm((total ?? 0) + max(0.0, inPeriod.reduce(max) - from));
  }
  return total;
}
