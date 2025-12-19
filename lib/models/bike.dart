/// バイク情報モデル
class Bike {
  final String id;
  final String userId;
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
  final int currentMileage;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  Bike({
    required this.id,
    required this.userId,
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
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
  });

  /// JSONからBikeオブジェクトを生成
  factory Bike.fromJson(Map<String, dynamic> json) {
    return Bike(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      manufacturer: json['manufacturer'] as String?,
      model: json['model'] as String,
      year: json['year'] as int?,
      displacement: json['displacement'] as int?,
      purchaseDate: json['purchase_date'] != null
          ? DateTime.parse(json['purchase_date'] as String)
          : null,
      purchasePrice: json['purchase_price'] as int?,
      licensePlate: json['license_plate'] as String?,
      vin: json['vin'] as String?,
      color: json['color'] as String?,
      currentMileage: json['current_mileage'] as int? ?? 0,
      imageUrl: json['image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      isDeleted: json['is_deleted'] as bool? ?? false,
    );
  }

  /// BikeオブジェクトをJSONに変換
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'manufacturer': manufacturer,
      'model': model,
      'year': year,
      'displacement': displacement,
      'purchase_date': purchaseDate?.toIso8601String().split('T')[0],
      'purchase_price': purchasePrice,
      'license_plate': licensePlate,
      'vin': vin,
      'color': color,
      'current_mileage': currentMileage,
      'image_url': imageUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted,
    };
  }

  /// 挿入用のJSONに変換（IDなし）
  Map<String, dynamic> toInsertJson() {
    final json = toJson();
    json.remove('id');
    json.remove('created_at');
    json.remove('updated_at');
    return json;
  }

  /// コピーを作成
  Bike copyWith({
    String? id,
    String? userId,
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
    int? currentMileage,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return Bike(
      id: id ?? this.id,
      userId: userId ?? this.userId,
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
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
