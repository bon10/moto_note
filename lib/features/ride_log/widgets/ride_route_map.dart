import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart';
import '../../../models/ride_log.dart';
import '../map_style.dart';
import '../ride_math.dart';

/// 経路の線の色。画面の色合い（ライト・ダーク）に合わせると、ダークモードでは薄い水色になり、
/// 明るい地図の上で目立たなかったため、どちらでも同じ濃い青にする
const _routeColor = Color(0xFF1565C0);

/// 停車の印（P）の直径
const _stopDotSize = 28.0;

/// 押せる停車の印の、タップを受ける範囲の一辺。印そのもの（[_stopDotSize]）は指で押すには小さいため広げる
const _stopTapSize = 44.0;

/// 移動ログの経路を地図に描く。
///
/// 地図は OpenFreeMap（[loadRideMapStyle]）。地図の真下に出典を出す。地図の上に重ねると経路や
/// 到着の印が隠れるため。地図の隣に出すことは OpenStreetMap Foundation の指針で認められている
/// （https://osmfoundation.org/wiki/Licence/Attribution_Guidelines の「Interactive maps」、2026-12-12 に確認）。
/// 通った道が分からない区間（[isRouteUnknown]。アプリが終了されていた間と、トンネルなどで位置が
/// 長く届かなかった区間）は、通った道と見分けられるよう点線で結ぶ。色を変えて目立たせる区間も同じ。
/// 地図が読み込めない（電波が無い）ときも、経路の線は描く
class RideRouteMap extends StatefulWidget {
  final List<RidePoint> points;
  final List<RideStop> stops;

  /// 色を変えて目立たせる区間（感想を付ける区間など）。点の記録日時で指す
  final (DateTime, DateTime)? highlight;

  /// 地図を指で動かせるか。一覧の中に置くときは、スクロールと取り合わないよう false にする
  final bool interactive;

  /// 点が増えたら、最後の点が真ん中に来るよう地図を動かすか。記録中の画面で使う
  final bool follow;

  /// 停車の印（P）がタップされたときに呼ぶ。null なら印は押せない。
  /// 渡すのは、タップされた停車と、今の倍率でその印に重なって見える停車（始まりの古い順）。
  /// 重なった印は上の 1 つしか押せないため、呼ぶ側でどの停車かを選べるようにする
  final void Function(List<RideStop> stops)? onStopsTap;

  const RideRouteMap({
    super.key,
    required this.points,
    this.stops = const [],
    this.highlight,
    this.interactive = true,
    this.follow = false,
    this.onStopsTap,
  });

  @override
  State<RideRouteMap> createState() => _RideRouteMapState();
}

class _RideRouteMapState extends State<RideRouteMap> {
  final _controller = MapController();
  bool _ready = false;
  Style? _style;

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
    loadRideMapStyle().then((style) {
      if (mounted) setState(() => _style = style);
    }, onError: (Object e) {
      debugPrint('地図の読み込みに失敗しました: $e');
    });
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

  /// [tapped] と、画面の上で [tapped] の印に重なって見える停車
  List<RideStop> _stopsOverlapping(RideStop tapped) {
    final camera = _controller.camera;
    Offset onScreen(RideStop s) =>
        camera.latLngToScreenOffset(LatLng(s.latitude, s.longitude));
    final at = onScreen(tapped);
    return [
      for (final stop in widget.stops)
        if (stop.id == tapped.id ||
            (onScreen(stop) - at).distance < _stopDotSize)
          stop,
    ];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.points;
    final highlight = widget.highlight;
    final coords = [for (final p in points) LatLng(p.latitude, p.longitude)];

    final solid = <List<LatLng>>[[]];
    final gaps = <List<LatLng>>[];
    final highlightedSolid = <List<LatLng>>[[]];
    final highlightedGaps = <List<LatLng>>[];
    bool inHighlight(RidePoint p) =>
        highlight != null &&
        !p.recordedAt.isBefore(highlight.$1) &&
        !p.recordedAt.isAfter(highlight.$2);
    for (var i = 0; i < points.length; i++) {
      final unknown = i > 0 && isRouteUnknown(points[i - 1], points[i]);
      if (unknown) {
        gaps.add([coords[i - 1], coords[i]]);
        solid.add([]);
      }
      solid.last.add(coords[i]);
      if (!inHighlight(points[i])) continue;
      if (unknown && inHighlight(points[i - 1])) {
        highlightedGaps.add([coords[i - 1], coords[i]]);
        highlightedSolid.add([]);
      }
      highlightedSolid.last.add(coords[i]);
    }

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _buildMap(
            options,
            gaps,
            solid,
            highlightedGaps,
            highlightedSolid,
            coords,
          ),
        ),
        const _Attribution(),
      ],
    );
  }

  Widget _buildMap(
    MapOptions options,
    List<List<LatLng>> gaps,
    List<List<LatLng>> solid,
    List<List<LatLng>> highlightedGaps,
    List<List<LatLng>> highlightedSolid,
    List<LatLng> coords,
  ) {
    final stops = widget.stops;
    final onStopsTap = widget.onStopsTap;
    return FlutterMap(
      mapController: _controller,
      options: options,
      children: [
        if (_style case final style?)
          VectorTileLayer(
            theme: style.theme,
            sprites: style.sprites,
            tileProviders: style.providers,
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
          for (final line in highlightedGaps)
            Polyline(
              points: line,
              strokeWidth: 6,
              color: Colors.orange,
              pattern: StrokePattern.dashed(segments: const [10, 8]),
            ),
          for (final line in highlightedSolid)
            if (line.length >= 2)
              Polyline(
                points: line,
                strokeWidth: 8,
                color: Colors.orange,
                borderStrokeWidth: 1.5,
                borderColor: Colors.white,
              ),
        ]),
        MarkerLayer(markers: [
          for (final stop in stops)
            if (onStopsTap == null)
              Marker(
                point: LatLng(stop.latitude, stop.longitude),
                width: _stopDotSize,
                height: _stopDotSize,
                child:
                    const _Dot(color: Colors.grey, icon: Icons.local_parking),
              )
            else
              Marker(
                point: LatLng(stop.latitude, stop.longitude),
                width: _stopTapSize,
                height: _stopTapSize,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onStopsTap(_stopsOverlapping(stop)),
                  child: const Padding(
                    padding: EdgeInsets.all((_stopTapSize - _stopDotSize) / 2),
                    child: _Dot(color: Colors.grey, icon: Icons.local_parking),
                  ),
                ),
              ),
          // 出発・到着の旗はタップを受けず、下に隠れた停車の印へ通す。
          // 到着した地点での停車は、印が到着の旗の下に隠れるため
          if (coords.isNotEmpty)
            Marker(
              point: coords.first,
              width: 28,
              height: 28,
              child: const IgnorePointer(
                child: _Dot(color: Colors.green, icon: Icons.flag),
              ),
            ),
          if (coords.length >= 2)
            Marker(
              point: coords.last,
              width: 28,
              height: 28,
              child: const IgnorePointer(
                child: _Dot(color: Colors.red, icon: Icons.sports_score),
              ),
            ),
        ]),
      ],
    );
  }

  InteractionOptions get _interaction => InteractionOptions(
        flags: widget.interactive
            ? InteractiveFlag.all & ~InteractiveFlag.rotate
            : InteractiveFlag.none,
      );
}

/// 地図の出典。タップすると OpenStreetMap の著作権とライセンスのページを開く
class _Attribution extends StatelessWidget {
  const _Attribution();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => launchUrl(openStreetMapCopyrightUrl),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          openFreeMapAttribution,
          textAlign: TextAlign.end,
          style: theme.textTheme.labelSmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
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
