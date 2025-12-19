/// メンテナンスカテゴリモデル
class MaintenanceCategory {
  final String id;
  final String? userId;
  final String name;
  final String icon;
  final String color;
  final bool notificationEnabled;
  final int notificationIntervalDays;
  final int sortOrder;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  MaintenanceCategory({
    required this.id,
    this.userId,
    required this.name,
    this.icon = 'wrench',
    this.color = '#666666',
    this.notificationEnabled = true,
    this.notificationIntervalDays = 90,
    this.sortOrder = 0,
    this.isDefault = false,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
  });

  /// JSONからMaintenanceCategoryオブジェクトを生成
  factory MaintenanceCategory.fromJson(Map<String, dynamic> json) {
    return MaintenanceCategory(
      id: json['id'] as String,
      userId: json['user_id'] as String?,
      name: json['name'] as String,
      icon: json['icon'] as String? ?? 'wrench',
      color: json['color'] as String? ?? '#666666',
      notificationEnabled: json['notification_enabled'] as bool? ?? true,
      notificationIntervalDays: json['notification_interval_days'] as int? ?? 90,
      sortOrder: json['sort_order'] as int? ?? 0,
      isDefault: json['is_default'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      isDeleted: json['is_deleted'] as bool? ?? false,
    );
  }

  /// MaintenanceCategoryオブジェクトをJSONに変換
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'icon': icon,
      'color': color,
      'notification_enabled': notificationEnabled,
      'notification_interval_days': notificationIntervalDays,
      'sort_order': sortOrder,
      'is_default': isDefault,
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
  MaintenanceCategory copyWith({
    String? id,
    String? userId,
    String? name,
    String? icon,
    String? color,
    bool? notificationEnabled,
    int? notificationIntervalDays,
    int? sortOrder,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return MaintenanceCategory(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
      notificationIntervalDays: notificationIntervalDays ?? this.notificationIntervalDays,
      sortOrder: sortOrder ?? this.sortOrder,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
