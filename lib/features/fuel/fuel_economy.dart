import '../../models/fuel_record.dart';
import '../../models/maintenance_record.dart';

/// 満タンから次の満タンまでの 1 区間の燃費
class FuelEconomyInterval {
  /// 区間の始まり（満タンにした給油）
  final FuelRecord start;

  /// 区間の終わり（次に満タンにした給油）
  final FuelRecord end;

  /// 区間内で入れた量の合計（L）。始まりの給油は含めず、終わりの給油までを含める
  final double liters;

  FuelEconomyInterval(
      {required this.start, required this.end, required this.liters});

  int get distanceKm => end.mileage - start.mileage;

  double get kmPerLiter => distanceKm / liters;
}

/// 給油記録から燃費の区間を求める（古い順）。
///
/// 区間は満タンから次の満タンまで。始まりの満タン給油で入れた量は、それより前に
/// 走った分の補充なので区間に含めず、間の満タンでない給油と終わりの満タン給油の量を足す。
/// 最初の満タンより前の給油は、タンクの残量が分からず燃費を出せないので使わない。
/// 走行距離が増えていない区間（入力ミスと考えられる）は除く。
List<FuelEconomyInterval> computeFuelIntervals(List<FuelRecord> records) {
  final sorted = [...records]..sort((a, b) {
      final byMileage = a.mileage.compareTo(b.mileage);
      return byMileage != 0 ? byMileage : a.date.compareTo(b.date);
    });

  final intervals = <FuelEconomyInterval>[];
  FuelRecord? start;
  var liters = 0.0;
  for (final record in sorted) {
    if (start == null) {
      if (record.isFullTank) start = record;
      continue;
    }
    liters += record.liters;
    if (!record.isFullTank) continue;

    if (record.mileage > start.mileage && liters > 0) {
      intervals
          .add(FuelEconomyInterval(start: start, end: record, liters: liters));
    }
    start = record;
    liters = 0;
  }
  return intervals;
}

/// 複数区間をまとめた燃費（km/L）。区間ごとの燃費の単純平均ではなく、
/// 距離の合計を給油量の合計で割る。短い区間の燃費が平均を大きく動かさないようにするため。
/// 区間が無ければ null
double? averageKmPerLiter(Iterable<FuelEconomyInterval> intervals) {
  var distance = 0;
  var liters = 0.0;
  for (final i in intervals) {
    distance += i.distanceKm;
    liters += i.liters;
  }
  return liters > 0 ? distance / liters : null;
}

/// 金額を入力した給油の平均単価（円/L）。金額付きの記録が無ければ null
double? averagePricePerLiter(Iterable<FuelRecord> records) {
  var cost = 0;
  var liters = 0.0;
  for (final r in records) {
    if (r.cost == null) continue;
    cost += r.cost!;
    liters += r.liters;
  }
  return liters > 0 ? cost / liters : null;
}

/// メンテナンス記録の前後の燃費
class FuelEconomyComparison {
  final MaintenanceRecord record;

  /// 記録より前に終わった区間（記録に近い順に最大 [comparisonIntervalCount] 件）
  final List<FuelEconomyInterval> before;

  /// 記録より後に始まった区間（記録に近い順に最大 [comparisonIntervalCount] 件）
  final List<FuelEconomyInterval> after;

  FuelEconomyComparison(
      {required this.record, required this.before, required this.after});

  double? get beforeKmPerLiter => averageKmPerLiter(before);
  double? get afterKmPerLiter => averageKmPerLiter(after);

  /// 前に対する後の増減率（%）。どちらかの区間が無ければ null
  double? get changePercent {
    final b = beforeKmPerLiter;
    final a = afterKmPerLiter;
    if (a == null || b == null || b == 0) return null;
    return (a - b) / b * 100;
  }
}

/// 前後それぞれで比べる区間の数。記録から離れた区間ほど季節や走り方の違いが
/// 混ざるため、記録に近い区間に絞る
const comparisonIntervalCount = 3;

/// メンテナンス記録の前後で燃費を比べる。
///
/// 記録に走行距離があれば走行距離で、無ければ日付で前後を分ける。
/// 記録をまたぐ区間は、変更前と変更後の走行が混ざるので、どちらにも入れない。
FuelEconomyComparison compareFuelEconomy(
  MaintenanceRecord record,
  List<FuelEconomyInterval> intervals,
) {
  final mileage = record.mileage;
  final date = record.date;
  bool isBefore(FuelEconomyInterval i) =>
      mileage != null ? i.end.mileage <= mileage : !i.end.date.isAfter(date);
  // 日付で分けるとき、記録と同じ日に始まって同じ日に終わる区間は前後を決められない。
  // 前に入れた区間は後に入れない
  bool isAfter(FuelEconomyInterval i) =>
      !isBefore(i) &&
      (mileage != null
          ? i.start.mileage >= mileage
          : !i.start.date.isBefore(date));

  // intervals は古い順なので、前は後ろから、後は前から取ると記録に近い順になる
  final before =
      intervals.where(isBefore).toList().reversed.take(comparisonIntervalCount);
  final after = intervals.where(isAfter).take(comparisonIntervalCount);
  return FuelEconomyComparison(
    record: record,
    before: before.toList(),
    after: after.toList(),
  );
}
