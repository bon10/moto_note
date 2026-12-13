/// バイク情報モデル
class Bike {
  final String id;
  final String name;
  final String? manufacturer;
  final String model;
  final int? year;
  final int? displacement;
  final DateTime? purchaseDate;
  final int? purchasePrice;
  final String? licensePlate;
  final String? vin;
  final String? color;
  final double currentMileage;

  /// 端末内に保存した画像のファイル名（ImageStore で実ファイルに解決する）
  final String? imageFileName;
  final DateTime createdAt;
  final DateTime updatedAt;

  Bike({
    required this.id,
    required this.name,
    this.manufacturer,
    required this.model,
    this.year,
    this.displacement,
    this.purchaseDate,
    this.purchasePrice,
    this.licensePlate,
    this.vin,
    this.color,
    this.currentMileage = 0,
    this.imageFileName,
    required this.createdAt,
    required this.updatedAt,
  });

  /// コピーを作成
  Bike copyWith({
    String? id,
    String? name,
    String? manufacturer,
    String? model,
    int? year,
    int? displacement,
    DateTime? purchaseDate,
    int? purchasePrice,
    String? licensePlate,
    String? vin,
    String? color,
    double? currentMileage,
    String? imageFileName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Bike(
      id: id ?? this.id,
      name: name ?? this.name,
      manufacturer: manufacturer ?? this.manufacturer,
      model: model ?? this.model,
      year: year ?? this.year,
      displacement: displacement ?? this.displacement,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      licensePlate: licensePlate ?? this.licensePlate,
      vin: vin ?? this.vin,
      color: color ?? this.color,
      currentMileage: currentMileage ?? this.currentMileage,
      imageFileName: imageFileName ?? this.imageFileName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
