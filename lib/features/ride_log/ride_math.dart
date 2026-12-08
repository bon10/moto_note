import 'dart:math';

import '../../models/ride_log.dart';

/// 2 点間の距離（m）。地球を半径 6,371km の球とみなす（haversine の式）。
///
/// 20m おきに取った点どうしの距離を足すため、楕円体との差（0.5% 未満）は問題にならない
double distanceMeters(double lat1, double lng1, double lat2, double lng2) {
  const earthRadius = 6371000.0;
  double rad(double deg) => deg * pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a = pow(sin(dLat / 2), 2) +
      cos(rad(lat1)) * cos(rad(lat2)) * pow(sin(dLng / 2), 2);
  return 2 * earthRadius * asin(min(1, sqrt(a)));
}

/// 経路の点を順に結んだ距離（m）
double pathDistanceMeters(List<RidePoint> points) {
  var total = 0.0;
  for (var i = 1; i < points.length; i++) {
    total += distanceMeters(points[i - 1].latitude, points[i - 1].longitude,
        points[i].latitude, points[i].longitude);
  }
  return total;
}

/// 移動ログの時間の内訳
class RideDurations {
  /// 開始から保存まで（記録中なら [now] まで）
  final Duration total;

  /// 停車していた時間の合計
  final Duration stopped;

  const RideDurations({required this.total, required this.stopped});

  /// 走っていた時間。合計から停車していた時間を引く
  Duration get moving => total - stopped;
}

/// 合計・走行・停車の時間を求める。記録中の移動ログと、まだ動き出していない停車は [now] までで数える
RideDurations computeDurations(
  RideLog ride,
  List<RideStop> stops, {
  required DateTime now,
}) {
  final end = ride.endedAt ?? now;
  var stopped = Duration.zero;
  for (final stop in stops) {
    final stopEnd = stop.endedAt ?? end;
    if (stopEnd.isAfter(stop.startedAt)) {
      stopped += stopEnd.difference(stop.startedAt);
    }
  }
  final total = end.isAfter(ride.startedAt)
      ? end.difference(ride.startedAt)
      : Duration.zero;
  return RideDurations(
    total: total,
    stopped: stopped > total ? total : stopped,
  );
}

/// 「1時間23分」のように表す
String formatRideDuration(Duration d) {
  final hours = d.inHours;
  final minutes = d.inMinutes % 60;
  if (hours == 0) return '$minutes分';
  return '$hours時間$minutes分';
}

/// 「12.3 km」のように表す
String formatRideDistance(double meters) =>
    '${(meters / 1000).toStringAsFixed(1)} km';

/// 走行中の平均速度を「22 km/h」のように表す。停車していた時間は含めない。
/// 走行時間が 0 のときは速度を求められないため「—」を返す
String formatAverageSpeed(double meters, Duration moving) {
  if (moving.inSeconds <= 0) return '—';
  final kmh = meters / moving.inSeconds * 3.6;
  return '${kmh.round()} km/h';
}
