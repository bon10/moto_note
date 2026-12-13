import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:moto_note/features/ride_log/ride_math.dart';
import 'package:moto_note/features/ride_log/widgets/ride_route_map.dart';
import 'package:moto_note/models/ride_log.dart';

void main() {
  RidePoint point(int i, double lat, double lng) => RidePoint(
        id: i,
        recordedAt: DateTime(2026, 12, 8, 20, i),
        latitude: lat,
        longitude: lng,
        accuracy: 5,
      );

  // 東京駅から約 2km 北東まで
  final route = [point(0, 35.681, 139.767), point(1, 35.695, 139.780)];

  Widget map(List<RidePoint> points) => MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 320,
            height: 320,
            child: RideRouteMap(points: points),
          ),
        ),
      );

  MapCamera camera(WidgetTester tester) =>
      tester.widget<FlutterMap>(find.byType(FlutterMap)).mapController!.camera;

  testWidgets('点の読み込みが地図より後に終わっても、経路全体が収まる範囲に合わせる', (tester) async {
    // 保存した移動ログの画面は、最初は点が空のまま地図を作る
    await tester.pumpWidget(map(const []));
    await tester.pump();
    expect(camera(tester).zoom, 5);

    await tester.pumpWidget(map(route));
    await tester.pump();
    final cam = camera(tester);
    expect(cam.zoom, greaterThan(12));
    expect(cam.visibleBounds.contains(LatLng(route.first.latitude, route.first.longitude)), isTrue);
    expect(cam.visibleBounds.contains(LatLng(route.last.latitude, route.last.longitude)), isTrue);
  });

  testWidgets('出典を、地図に重ねず地図の真下に出す', (tester) async {
    await tester.pumpWidget(map(route));
    await tester.pump();
    final attribution = find.text('© OpenMapTiles Data from OpenStreetMap');
    expect(attribution, findsOneWidget);
    expect(find.textContaining('flutter_map'), findsNothing);
    expect(
      tester.getTopLeft(attribution).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.byType(FlutterMap)).dy),
    );
  });

  group('通った道が分からない区間', () {
    final t0 = DateTime(2026, 12, 12, 15, 33);

    // 緯度 0.001 度が約 111m
    RidePoint at(int seconds, double lat, {bool afterGap = false}) => RidePoint(
          id: seconds,
          recordedAt: t0.add(Duration(seconds: seconds)),
          latitude: lat,
          longitude: 139.0,
          accuracy: 5,
          afterGap: afterGap,
        );

    test('時間も距離も大きく空いた区間（トンネルなど）は、通った道が分からないとする', () {
      // 2026-12-12 に実機で取った区間：170 秒・2,882m
      expect(isRouteUnknown(at(0, 35.0), at(170, 35.0259)), isTrue);
      expect(isRouteUnknown(at(0, 35.0), at(30, 35.003)), isTrue);
    });

    test('止まっていただけの区間と、位置のズレで飛んだ区間は、通った道が分かるとする', () {
      // 信号待ち：時間は空くが、距離は空かない
      expect(isRouteUnknown(at(0, 35.0), at(245, 35.0002)), isFalse);
      // 長い停車の間の位置のズレ：実機では最大 195m
      expect(isRouteUnknown(at(0, 35.0), at(1248, 35.0018)), isFalse);
      // 位置のズレで飛んだ点：距離は空くが、時間は空かない
      expect(isRouteUnknown(at(0, 35.0), at(3, 35.003)), isFalse);
      expect(isRouteUnknown(at(0, 35.0), at(29, 35.003)), isFalse);
    });

    test('記録が途切れたあとの点の手前は、近くても通った道が分からないとする', () {
      expect(
          isRouteUnknown(at(0, 35.0), at(5, 35.0001, afterGap: true)), isTrue);
    });

    test('経路に通った道が分からない区間があるかを返す', () {
      expect(hasUnknownRoute([at(0, 35.0), at(2, 35.0002)]), isFalse);
      expect(
          hasUnknownRoute([at(0, 35.0), at(2, 35.0002), at(172, 35.026)]),
          isTrue);
      expect(hasUnknownRoute(const []), isFalse);
    });

    // トンネルの手前 2 点、トンネル（170 秒・約 2.9km）、トンネルのあと 2 点
    final tunnel = [
      at(0, 35.0),
      at(2, 35.0002),
      at(172, 35.026),
      at(174, 35.0262),
    ];

    List<Polyline> lines(WidgetTester tester) => tester
        .widget<PolylineLayer>(find.byType(PolylineLayer))
        .polylines
        .toList();

    LatLng latLng(RidePoint p) => LatLng(p.latitude, p.longitude);

    testWidgets('位置が届かなかった区間は点線で、その前後は実線で描く', (tester) async {
      await tester.pumpWidget(map(tunnel));
      await tester.pump();
      final dashed =
          lines(tester).where((l) => l.pattern != const StrokePattern.solid());
      final solid =
          lines(tester).where((l) => l.pattern == const StrokePattern.solid());
      expect(dashed.single.points, [latLng(tunnel[1]), latLng(tunnel[2])]);
      expect(solid.map((l) => l.points), [
        [latLng(tunnel[0]), latLng(tunnel[1])],
        [latLng(tunnel[2]), latLng(tunnel[3])],
      ]);
    });

    testWidgets('色を変えて目立たせる区間でも、位置が届かなかった区間は点線で描く', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: RideRouteMap(
          points: tunnel,
          highlight: (tunnel[0].recordedAt, tunnel[2].recordedAt),
        ),
      ));
      await tester.pump();
      final orange = lines(tester).where((l) => l.color == Colors.orange);
      final dashed =
          orange.where((l) => l.pattern != const StrokePattern.solid());
      final solid =
          orange.where((l) => l.pattern == const StrokePattern.solid());
      expect(dashed.single.points, [latLng(tunnel[1]), latLng(tunnel[2])]);
      // トンネルのあとは 1 点だけが区間に入るため、線にならない
      expect(solid.single.points, [latLng(tunnel[0]), latLng(tunnel[1])]);
    });
  });
}
