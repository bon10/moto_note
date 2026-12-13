/// 作業をした人
enum WorkType {
  /// ショップに依頼した
  shop,

  /// 自分で作業した（セルフメンテナンス）
  self,
}

/// メンテナンス記録（カスタム記録を含む）
class MaintenanceRecord {
  final String id;
  final String bikeId;
  final String categoryId;
  final DateTime date;

  /// 実施時のオドメーターの値（km）
  final double? mileage;
  final WorkType workType;

  /// ショップ名。[workType] が [WorkType.shop] のときだけ使う
  final String? shopName;

  /// 費用（円）。セルフの場合は部品代などの実費
  final int? cost;

  /// パーツ名。カスタム項目（isCustomPart）のときだけ使う
  final String? partName;

  /// 感想。DB では記録本体と別のテーブルに保存する。
  /// バイクを譲渡するときに、感想だけを除いて記録を渡せるようにするため
  final String? comment;
  final DateTime createdAt;
  final DateTime updatedAt;

  MaintenanceRecord({
    required this.id,
    required this.bikeId,
    required this.categoryId,
    required this.date,
    this.mileage,
    this.workType = WorkType.shop,
    this.shopName,
    this.cost,
    this.partName,
    this.comment,
    required this.createdAt,
    required this.updatedAt,
  });
}
