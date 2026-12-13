/// 移動ログの状態
enum RideStatus {
  /// 走っている。位置を取り続けている
  moving,

  /// 同じ場所にしばらくとどまっている。動き出したら自動で [moving] に戻る
  stopped,

  /// 利用者が保存した。保存ボタンを押すまでを 1 回のツーリングとする
  saved,
}

/// 移動ログ 1 回分（保存ボタンを押すまでを 1 回のツーリングとする）
class RideLog {
  final String id;
  final String bikeId;
  final RideStatus status;

  /// 時間を数え始めた日時。走り出したと判定するまでは「記録を始める」を押した日時で、
  /// 判定したら走り出した日時に置き換える
  final DateTime startedAt;

  /// 走り出したと判定した日時。判定するまでは null。
  /// 判定しないまま保存した移動ログと、判定を入れる前に保存した移動ログも null
  final DateTime? departedAt;

  /// 保存した日時。記録中は null
  final DateTime? endedAt;

  /// 記録した経路の距離（m）。途切れた区間は直線で結んだ距離を含む
  final double distanceMeters;

  /// 保存したときにバイクの走行距離へ足した距離（km）。移動ログを消したときに引くために持つ
  final double? addedKm;

  /// 保存した時点のバイクの走行距離（km）。ふりかえりの「走った距離」に使う
  final double? mileageAtEnd;

  final DateTime createdAt;
  final DateTime updatedAt;

  const RideLog({
    required this.id,
    required this.bikeId,
    required this.status,
    required this.startedAt,
    this.departedAt,
    this.endedAt,
    this.distanceMeters = 0,
    this.addedKm,
    this.mileageAtEnd,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isRecording => status != RideStatus.saved;

  /// 記録中で、まだ走り出していない
  bool get isWaitingToDepart => isRecording && departedAt == null;

  double get distanceKm => distanceMeters / 1000;
}

/// 移動ログの位置 1 点
class RidePoint {
  final int id;
  final DateTime recordedAt;
  final double latitude;
  final double longitude;

  /// 位置の誤差の目安（m）
  final double accuracy;

  /// 記録が途切れたあと（アプリが終了されたあと等）の最初の点か。
  /// 直前の点からこの点までは通った道が分からないため、地図では点線で結ぶ
  final bool afterGap;

  const RidePoint({
    required this.id,
    required this.recordedAt,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    this.afterGap = false,
  });
}

/// 移動ログの中の停車 1 回分
class RideStop {
  final int id;
  final DateTime startedAt;

  /// 動き出した日時。停車中は null
  final DateTime? endedAt;
  final double latitude;
  final double longitude;

  /// 利用者がその停車に付けたメモ（立ち寄った店の名前など）。付けていなければ空文字
  final String memo;

  const RideStop({
    required this.id,
    required this.startedAt,
    this.endedAt,
    required this.latitude,
    required this.longitude,
    this.memo = '',
  });
}

/// 移動ログの区間に付けた感想
class RideSegmentComment {
  final String id;
  final String rideLogId;

  /// 区間の始まりと終わり。経路の点の記録日時で指す
  final DateTime startAt;
  final DateTime endAt;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;

  const RideSegmentComment({
    required this.id,
    required this.rideLogId,
    required this.startAt,
    required this.endAt,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
  });
}
