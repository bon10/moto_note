/// 給油記録
class FuelRecord {
  final String id;
  final String bikeId;

  /// 給油した日。時刻は持たず、その日の 0 時
  final DateTime date;

  /// 給油した時刻（その日の 0 時からの分）。同じ日に何回か給油したときに、順序が分かるようにするため。
  /// 時刻を入力できるようになる前（スキーマ 9 以前）に保存した記録では null
  final int? minuteOfDay;

  /// 給油時のオドメーターの値（km）。給油記録を走った順に並べるため必須。
  /// オドメーターが 100 m の位まで表示する車両があるため、小数第 1 位まで持つ。
  /// [isMileageEstimated] の記録では、利用者が入力した値ではなく本アプリが入れた推定値
  final double mileage;

  /// 前回の満タンから今回の給油までに走った距離（km、トリップメーターの値）。
  /// トリップメーターが 100 m の位まで表示するため、小数第 1 位まで持つ。
  /// 満タンからの距離で入力した満タンの記録だけが持つ。
  /// この値がある記録の燃費は、走行距離の差ではなくこの値から求める
  final double? tripDistance;

  /// [mileage] が、満タンからの距離で入力したときに本アプリが入れた推定値か。
  /// 推定値は給油を 1 回記録し忘れると実際の値からずれるため、燃費の計算に走行距離の差として使わない
  final bool isMileageEstimated;

  /// 給油量（L）
  final double liters;

  /// 支払った金額（円）
  final int? cost;

  /// 満タンにしたか。燃費は満タンから次の満タンまでの区間で求めるため、
  /// 満タンにしなかった給油は区間の給油量に足すだけで、区間の区切りにしない
  final bool isFullTank;

  final DateTime createdAt;
  final DateTime updatedAt;

  FuelRecord({
    required this.id,
    required this.bikeId,
    required this.date,
    this.minuteOfDay,
    required this.mileage,
    this.tripDistance,
    this.isMileageEstimated = false,
    required this.liters,
    this.cost,
    this.isFullTank = true,
    required this.createdAt,
    required this.updatedAt,
  });

  /// 給油した日時。時刻が無い記録では、その日の 0 時。
  /// 時刻が無い記録を、同じ日の時刻がある記録より前に並べるため
  DateTime get dateTime =>
      DateTime(date.year, date.month, date.day, 0, minuteOfDay ?? 0);

  /// 1 L あたりの単価（円）。金額が無い記録では null
  double? get pricePerLiter =>
      (cost == null || liters <= 0) ? null : cost! / liters;
}
