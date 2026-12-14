import '../../models/fuel_record.dart';
import '../../models/maintenance_record.dart';
import '../../core/utils/distance.dart';

/// 満タンから次の満タンまでの 1 区間の燃費
class FuelEconomyInterval {
  /// 区間の始まり（満タンにした給油）。満タンからの距離で入力した記録で終わる区間では、
  /// 始まりの給油が記録されていなくても区間になるため、無いことがある
  final FuelRecord? start;

  /// 区間の終わり（次に満タンにした給油）
  final FuelRecord end;

  /// 区間内で入れた量の合計（L）。始まりの給油は含めず、終わりの給油までを含める
  final double liters;

  /// 区間で走った距離（km）。終わりの記録に満タンからの距離があればその値、
  /// 無ければ始まりと終わりの走行距離の差
  final double distanceKm;

  FuelEconomyInterval({
    required this.start,
    required this.end,
    required this.liters,
    required this.distanceKm,
  });

  /// 区間の始まりの走行距離。始まりの給油が無い区間でも、終わりから距離を引いて求まる
  double get startMileage => roundToTenthKm(end.mileage - distanceKm);

  double get kmPerLiter => distanceKm / liters;
}

/// 給油記録から燃費の区間を求める（古い順）。
///
/// 区間は満タンから次の満タンまで。始まりの満タン給油で入れた量は、それより前に
/// 走った分の補充なので区間に含めず、間の満タンでない給油と終わりの満タン給油の量を足す。
/// 最初の満タンより前の給油は、タンクの残量が分からず燃費を出せないので使わない。
///
/// 区間の距離は、終わりの記録の入力のしかたで決まる。
/// - 満タンからの距離で入力した記録：その距離。始まりの満タンの記録が無くても区間になる
/// - 走行距離で入力した記録：始まりの記録との走行距離の差。ただし始まりの記録の走行距離が
///   推定値のときは、推定値のずれがそのまま燃費のずれになるため区間にしない
///
/// 距離が 0 以下の区間（入力ミスと考えられる）は除く。
List<FuelEconomyInterval> computeFuelIntervals(List<FuelRecord> records) {
  final sorted = [...records]..sort(compareFuelRecords);

  final intervals = <FuelEconomyInterval>[];
  FuelRecord? start;
  var liters = 0.0;
  for (final record in sorted) {
    if (!record.isFullTank) {
      if (start != null) liters += record.liters;
      continue;
    }
    liters += record.liters;

    final double? distance;
    if (record.tripDistance != null) {
      distance = record.tripDistance;
    } else if (start != null &&
        !start.isMileageEstimated &&
        !record.isMileageEstimated) {
      distance = roundToTenthKm(record.mileage - start.mileage);
    } else {
      distance = null;
    }
    if (distance != null && distance > 0 && liters > 0) {
      intervals.add(FuelEconomyInterval(
        start: start,
        end: record,
        liters: liters,
        distanceKm: distance,
      ));
    }
    start = record;
    liters = 0;
  }
  return intervals;
}

/// 給油記録を走った順（古い順）に並べる比較。
///
/// 燃費を走行距離の差で求めるため、まず走行距離で比べる。
/// 推定の走行距離は同じ日の記録どうしで同じ値になることがあるため、次に給油した日時で比べる。
/// 時刻が無い記録（[FuelRecord.minuteOfDay] が null）は、その日の 0 時として比べる。
/// 日時も同じ記録どうしは、入力した順で比べる
int compareFuelRecords(FuelRecord a, FuelRecord b) {
  final byMileage = a.mileage.compareTo(b.mileage);
  if (byMileage != 0) return byMileage;
  final byDateTime = a.dateTime.compareTo(b.dateTime);
  return byDateTime != 0 ? byDateTime : a.createdAt.compareTo(b.createdAt);
}

/// 満タンからの距離で入力する給油記録に入れる、走行距離の推定値を求める。
///
/// 利用者はオドメーターの値を控えていないが、給油記録は走行距離の順に並べ、保存時に
/// バイクの走行距離を引き上げる（メンテナンスの時期の判定に使う）ため、推定値を入れる。
///
/// 以下の「以前」「後」は、給油した日時（[date] の日と [minuteOfDay]）で比べる。
/// 時刻が無い記録は、その日の 0 時として比べる。
///
/// - [tripDistance] がある（満タンの給油）：この給油以前の最後の満タンの記録の走行距離に
///   [tripDistance] を足す。満タンの記録が無ければ [bikeMileage]
/// - [tripDistance] が無い（満タンでない給油）：この給油以前の記録の走行距離の最大値。
///   記録が無ければ [bikeMileage]
///
/// この給油より後の記録が無い（最新の記録になる）ときは、[bikeMileage] より小さくしない。
/// 給油を記録し忘れた回があっても、移動ログやメンテナンス記録で進んだバイクの走行距離より
/// 手前に戻らないようにするため。
/// この給油より後の記録があるときは、後の記録の走行距離の最小値より大きくしない。
/// 過去の日時で入力した記録が、後の記録より後ろに並ばないようにするため。
///
/// [others] は同じバイクの他の給油記録（編集中の記録自身は含めない）。
double estimateFuelMileage({
  required List<FuelRecord> others,
  required double bikeMileage,
  required DateTime date,
  int? minuteOfDay,
  double? tripDistance,
}) {
  final at = DateTime(date.year, date.month, date.day, 0, minuteOfDay ?? 0);
  final earlier = others.where((r) => !r.dateTime.isAfter(at)).toList();
  final later = others.where((r) => r.dateTime.isAfter(at)).toList();
  double maxMileage(Iterable<FuelRecord> rs) =>
      rs.map((r) => r.mileage).reduce((a, b) => a > b ? a : b);

  double estimate;
  if (tripDistance != null) {
    final fullTanks = earlier.where((r) => r.isFullTank);
    estimate = fullTanks.isEmpty
        ? bikeMileage
        : roundToTenthKm(maxMileage(fullTanks) + tripDistance);
  } else {
    estimate = earlier.isEmpty ? bikeMileage : maxMileage(earlier);
  }

  if (later.isEmpty) {
    return estimate > bikeMileage ? estimate : bikeMileage;
  }
  final laterMin = later.map((r) => r.mileage).reduce((a, b) => a < b ? a : b);
  return estimate < laterMin ? estimate : laterMin;
}

/// 複数区間をまとめた燃費（km/L）。区間ごとの燃費の単純平均ではなく、
/// 距離の合計を給油量の合計で割る。短い区間の燃費が平均を大きく動かさないようにするため。
/// 区間が無ければ null
double? averageKmPerLiter(Iterable<FuelEconomyInterval> intervals) {
  var distance = 0.0;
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
  // 前に入れた区間は後に入れない。
  // 始まりの給油が無い区間は、始まった日が分からないので、日付で分けるときは後に入れない
  bool isAfter(FuelEconomyInterval i) =>
      !isBefore(i) &&
      (mileage != null
          ? i.startMileage >= mileage
          : (i.start != null && !i.start!.date.isBefore(date)));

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
