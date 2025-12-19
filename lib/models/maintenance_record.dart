/// メンテナンス記録モデル
class MaintenanceRecord {
  final String id;
  final String userId;
  final String bikeId;
  final String categoryId;
  final DateTime date;
  final String? title;
  final String? description;
  final int cost;
  final String? location;
  final int? mileage;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  MaintenanceRecord({
    required this.id,
    required this.userId,
    required this.bikeId,
    required this.categoryId,
    required this.date,
    this.title,
    this.description,
    this.cost = 0,
    this.location,
    this.mileage,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
  });

  /// JSONからMaintenanceRecordオブジェクトを生成
  factory MaintenanceRecord.fromJson(Map<String, dynamic> json) {
    return MaintenanceRecord(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      bikeId: json['bike_id'] as String,
      categoryId: json['category_id'] as String,
      date: DateTime.parse(json['date'] as String),
      title: json['title'] as String?,
      description: json['description'] as String?,
      cost: json['cost'] as int? ?? 0,
      location: json['location'] as String?,
      mileage: json['mileage'] as int?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      isDeleted: json['is_deleted'] as bool? ?? false,
    );
  }

  /// MaintenanceRecordオブジェクトをJSONに変換
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'bike_id': bikeId,
      'category_id': categoryId,
      'date': date.toIso8601String().split('T')[0],
      'title': title,
      'description': description,
      'cost': cost,
      'location': location,
      'mileage': mileage,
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
  MaintenanceRecord copyWith({
    String? id,
    String? userId,
    String? bikeId,
    String? categoryId,
    DateTime? date,
    String? title,
    String? description,
    int? cost,
    String? location,
    int? mileage,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return MaintenanceRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      bikeId: bikeId ?? this.bikeId,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      title: title ?? this.title,
      description: description ?? this.description,
      cost: cost ?? this.cost,
      location: location ?? this.location,
      mileage: mileage ?? this.mileage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
