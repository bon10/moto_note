/// メンテナンス項目（オイル交換・タイヤ交換・カスタムなど）
///
/// [intervalKm] と [intervalMonths] は次回の時期を知らせる間隔。
/// どちらも null の項目はリマインドしない。
class MaintenanceCategory {
  final String id;
  final String name;
  final int? intervalKm;
  final int? intervalMonths;

  /// true の項目（カスタム）では、記録ごとにパーツ名を入力する
  final bool isCustomPart;
  final int sortOrder;

  const MaintenanceCategory({
    required this.id,
    required this.name,
    this.intervalKm,
    this.intervalMonths,
    this.isCustomPart = false,
    this.sortOrder = 0,
  });

  bool get hasInterval => intervalKm != null || intervalMonths != null;
}
