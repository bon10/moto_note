/// メンテナンス画像モデル
class MaintenanceImage {
  final String id;
  final String userId;
  final String recordId;
  final String imageUrl;
  final String? thumbnailUrl;
  final String? caption;
  final int sortOrder;
  final DateTime createdAt;
  final bool isDeleted;

  MaintenanceImage({
    required this.id,
    required this.userId,
    required this.recordId,
    required this.imageUrl,
    this.thumbnailUrl,
    this.caption,
    this.sortOrder = 0,
    required this.createdAt,
    this.isDeleted = false,
  });

  /// JSONからMaintenanceImageオブジェクトを生成
  factory MaintenanceImage.fromJson(Map<String, dynamic> json) {
    return MaintenanceImage(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      recordId: json['record_id'] as String,
      imageUrl: json['image_url'] as String,
      thumbnailUrl: json['thumbnail_url'] as String?,
      caption: json['caption'] as String?,
      sortOrder: json['sort_order'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      isDeleted: json['is_deleted'] as bool? ?? false,
    );
  }

  /// MaintenanceImageオブジェクトをJSONに変換
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'record_id': recordId,
      'image_url': imageUrl,
      'thumbnail_url': thumbnailUrl,
      'caption': caption,
      'sort_order': sortOrder,
      'created_at': createdAt.toIso8601String(),
      'is_deleted': isDeleted,
    };
  }

  /// 挿入用のJSONに変換（IDなし）
  Map<String, dynamic> toInsertJson() {
    final json = toJson();
    json.remove('id');
    json.remove('created_at');
    return json;
  }

  /// コピーを作成
  MaintenanceImage copyWith({
    String? id,
    String? userId,
    String? recordId,
    String? imageUrl,
    String? thumbnailUrl,
    String? caption,
    int? sortOrder,
    DateTime? createdAt,
    bool? isDeleted,
  }) {
    return MaintenanceImage(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      recordId: recordId ?? this.recordId,
      imageUrl: imageUrl ?? this.imageUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      caption: caption ?? this.caption,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
