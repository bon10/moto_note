import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../models/ride_log.dart';

/// 地理院タイル（淡色地図）。無料・申請不要で、出典として「国土地理院」と
/// 地理院タイル一覧へのリンクを示せば、アプリ上でリアルタイムに読み込んで使える
/// （https://maps.gsi.go.jp/development/ichiran.html 「1. 基本測量成果」の「ご利用について」）。
/// 範囲は日本とその周辺で、ズームレベルは 5〜18。
///
/// 標準地図ではなく淡色地図を使うのは、標準地図は建物や地名が濃い色で細かく描かれ、
/// 経路の線が埋もれて見づらかったため（2026-12-08 に実機で試したとき）
const _gsiTileUrl = 'https://cyberjapandata.gsi.go.jp/xyz/pale/{z}/{x}/{y}.png';

/// 経路の線の色。画面の色合い（ライト・ダーク）に合わせると、ダークモードでは薄い水色になり、
/// 明るい地図の上で目立たなかったため、どちらでも同じ濃い青にする
const _routeColor = Color(0xFF1565C0);
final _gsiListUrl =
    Uri.parse('https://maps.gsi.go.jp/development/ichiran.html');

/// 移動ログの経路を地図に描く。
///
/// 記録が途切れた区間（アプリが終了されていた間）は、通った道が分からないため点線で結ぶ。
/// 地図の画像が読み込めない（電波が無い）ときも、経路の線は描く
class RideRouteMap extends StatefulWidget {
  final List<RidePoint> points;
  final List<RideStop> stops;

  /// 色を変えて目立たせる区間（感想を付ける区間など）。点の記録日時で指す
  final (DateTime, DateTime)? highlight;

  /// 地図を指で動かせるか。一覧の中に置くときは、スクロールと取り合わないよう false にする
  final bool interactive;

  /// 点が増えたら、最後の点が真ん中に来るよう地図を動かすか。記録中の画面で使う
  final bool follow;

  const RideRouteMap({
    super.key,
    required this.points,
    this.stops = const [],
    this.highlight,
    this.interactive = true,
    this.follow = false,
  });

  @override
  State<RideRouteMap> createState() => _RideRouteMapState();
}

class _RideRouteMapState extends State<RideRouteMap> {
  final _controller = MapController();
  bool _ready = false;

  /// 経路全体が収まる範囲に地図を合わせたか。
  /// 保存した移動ログの画面は、地図を作った時点では点の読み込みが終わっておらず、
  /// 最初に表示する範囲（日本全体）のまま残っていたため、点が届いたあとで一度だけ合わせる
  bool _fitted = false;

  @override
  void didUpdateWidget(RideRouteMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final points = widget.points;
    if (_ready) _fitToRoute();
    if (widget.follow &&
        _ready &&
        points.isNotEmpty &&
        points.length != oldWidget.points.length) {
      final last = points.last;
      final zoom =
          _controller.camera.zoom < 14 ? 16.0 : _controller.camera.zoom;
      _controller.move(LatLng(last.latitude, last.longitude), zoom);
    }
  }

  @override
  void initState() {
    super.initState();
    // 地図を作る時点で点がそろっていれば、最初に表示する範囲（initialCameraFit）で合わせる
    _fitted = !widget.follow && widget.points.length >= 2;
  }

  /// 記録中の画面（follow）は最後の点を追うため、合わせない
  void _fitToRoute() {
    final points = widget.points;
    if (widget.follow || _fitted || points.length < 2) return;
    _fitted = true;
    _controller.fitCamera(_routeFit(points));
  }

  static CameraFit _routeFit(List<RidePoint> points) => CameraFit.coordinates(
        coordinates: [for (final p in points) LatLng(p.latitude, p.longitude)],
        padding: const EdgeInsets.all(32),
        maxZoom: 17,
      );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.points;
    final stops = widget.stops;
    final highlight = widget.highlight;
    final coords = [for (final p in points) LatLng(p.latitude, p.longitude)];

    final solid = <List<LatLng>>[[]];
    final gaps = <List<LatLng>>[];
    for (var i = 0; i < points.length; i++) {
      if (points[i].afterGap && i > 0) {
        gaps.add([coords[i - 1], coords[i]]);
        solid.add([]);
      }
      solid.last.add(coords[i]);
    }

    final highlighted = highlight == null
        ? <LatLng>[]
        : [
            for (var i = 0; i < points.length; i++)
              if (!points[i].recordedAt.isBefore(highlight.$1) &&
                  !points[i].recordedAt.isAfter(highlight.$2))
                coords[i],
          ];

    // 最初に表示する範囲。点が無ければ日本全体を出し、点が届いたら _fitToRoute で経路に合わせる
    void onReady() {
      _ready = true;
      _fitToRoute();
    }

    final options = coords.length >= 2 && !widget.follow
        ? MapOptions(
            onMapReady: onReady,
            initialCameraFit: _routeFit(points),
            minZoom: 5,
            maxZoom: 18,
            interactionOptions: _interaction,
          )
        : MapOptions(
            onMapReady: onReady,
            initialCenter:
                coords.isEmpty ? const LatLng(36.5, 138.0) : coords.last,
            initialZoom: coords.isEmpty ? 5 : 16,
            minZoom: 5,
            maxZoom: 18,
            interactionOptions: _interaction,
          );

    return FlutterMap(
      mapController: _controller,
      options: options,
      children: [
        TileLayer(
          urlTemplate: _gsiTileUrl,
          userAgentPackageName: 'com.bon10.motonote',
          minNativeZoom: 5,
          maxNativeZoom: 18,
        ),
        PolylineLayer(polylines: [
          for (final line in gaps)
            Polyline(
              points: line,
              strokeWidth: 4,
              color: _routeColor.withValues(alpha: 0.7),
              pattern: StrokePattern.dashed(segments: const [10, 8]),
            ),
          for (final line in solid)
            if (line.length >= 2)
              Polyline(
                points: line,
                strokeWidth: 5,
                color: _routeColor,
                borderStrokeWidth: 1.5,
                borderColor: Colors.white,
              ),
          if (highlighted.length >= 2)
            Polyline(
              points: highlighted,
              strokeWidth: 8,
              color: Colors.orange,
              borderStrokeWidth: 1.5,
              borderColor: Colors.white,
            ),
        ]),
        MarkerLayer(markers: [
          for (final stop in stops)
            Marker(
              point: LatLng(stop.latitude, stop.longitude),
              width: 28,
              height: 28,
              child: const _Dot(color: Colors.grey, icon: Icons.local_parking),
            ),
          if (coords.isNotEmpty)
            Marker(
              point: coords.first,
              width: 28,
              height: 28,
              child: const _Dot(color: Colors.green, icon: Icons.flag),
            ),
          if (coords.length >= 2)
            Marker(
              point: coords.last,
              width: 28,
              height: 28,
              child: const _Dot(color: Colors.red, icon: Icons.sports_score),
            ),
        ]),
        SimpleAttributionWidget(
          source: const Text('出典：国土地理院（地理院タイル）'),
          onTap: () => launchUrl(_gsiListUrl),
        ),
      ],
    );
  }

  InteractionOptions get _interaction => InteractionOptions(
        flags: widget.interactive
            ? InteractiveFlag.all & ~InteractiveFlag.rotate
            : InteractiveFlag.none,
      );
}

class _Dot extends StatelessWidget {
  final Color color;
  final IconData icon;

  const _Dot({required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Icon(icon, size: 16, color: Colors.white),
    );
  }
}
