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

/// 位置が届かなかった区間とみなす、連続する 2 点の間の時間の下限。
///
/// 走っている間、位置は 20m 進むごとに届く。信号待ちなどで止まっていた区間は、時間は空くが
/// 距離は空かない。位置のズレで飛んだ点は、距離は空くが時間は空かない。両方が空いた区間だけが、
/// トンネルや電波の届かない道を走っていて、通った道が分からない区間に当たる。
/// 2026-12-08〜12 に実機で取った 4 本（計 5,867 点）では、30 秒以上かつ 300m 以上空いたのは
/// トンネルの 1 区間（170 秒・2,882m）だけで、30 秒以上空いたそれ以外の区間は 195m 以下だった
const unreceivedMinDuration = Duration(seconds: 30);

/// 位置が届かなかった区間とみなす、連続する 2 点の間の直線距離（m）の下限。[unreceivedMinDuration] を参照
const unreceivedMinMeters = 300.0;

/// [previous] から、その次の点 [point] までの通った道が分からないか。
///
/// 記録が途切れたあとの最初の点（[RidePoint.afterGap]。アプリが終了されていた間）の手前と、
/// 位置が長く届かなかった区間（[unreceivedMinDuration] 以上かつ [unreceivedMinMeters] 以上）が当たる。
/// 地図では、通った道と見分けられるよう点線で結ぶ。距離は、どちらも前後の点を直線で結んで数える
bool isRouteUnknown(RidePoint previous, RidePoint point) {
  if (point.afterGap) return true;
  if (point.recordedAt.difference(previous.recordedAt) <
      unreceivedMinDuration) {
    return false;
  }
  return distanceMeters(previous.latitude, previous.longitude, point.latitude,
          point.longitude) >=
      unreceivedMinMeters;
}

/// 経路に、通った道が分からない区間（[isRouteUnknown]）があるか
bool hasUnknownRoute(List<RidePoint> points) {
  for (var i = 1; i < points.length; i++) {
    if (isRouteUnknown(points[i - 1], points[i])) return true;
  }
  return false;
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
