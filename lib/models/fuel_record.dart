/// 給油記録
class FuelRecord {
  final String id;
  final String bikeId;
  final DateTime date;

  /// 給油時のオドメーターの値（km）。燃費は給油どうしの走行距離の差から求めるため必須
  final int mileage;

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
    required this.mileage,
    required this.liters,
    this.cost,
    this.isFullTank = true,
    required this.createdAt,
    required this.updatedAt,
  });

  /// 1 L あたりの単価（円）。金額が無い記録では null
  double? get pricePerLiter =>
      (cost == null || liters <= 0) ? null : cost! / liters;
}
