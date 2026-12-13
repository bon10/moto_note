import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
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
    expect(
        cam.visibleBounds
            .contains(LatLng(route.first.latitude, route.first.longitude)),
        isTrue);
    expect(
        cam.visibleBounds
            .contains(LatLng(route.last.latitude, route.last.longitude)),
        isTrue);
  });

  group('停車の印のタップ', () {
    RideStop stop(int id, double lat, double lng) => RideStop(
          id: id,
          startedAt: DateTime(2026, 12, 8, 20, id),
          latitude: lat,
          longitude: lng,
        );

    Future<List<List<int>>> pumpAndTapEach(
        WidgetTester tester, List<RideStop> stops) async {
      final tapped = <List<int>>[];
      await tester.pumpWidget(MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 320,
            height: 320,
            child: RideRouteMap(
              points: route,
              stops: stops,
              onStopsTap: (s) => tapped.add([for (final x in s) x.id]),
            ),
          ),
        ),
      ));
      await tester.pump();
      final marks = find.byIcon(Icons.local_parking);
      for (var i = 0; i < stops.length; i++) {
        await tester.tap(marks.at(i), warnIfMissed: false);
      }
      return tapped;
    }

    testWidgets('離れた印をタップすると、その停車だけを渡す', (tester) async {
      // 経路（約 2km）の両端近く。320px の地図では 100px 以上離れる
      final tapped = await pumpAndTapEach(
          tester, [stop(1, 35.684, 139.770), stop(2, 35.692, 139.777)]);
      expect(tapped, [
        [1],
        [2]
      ]);
    });

    testWidgets('重なって見える印をタップすると、重なっている停車をすべて古い順に渡す', (tester) async {
      // 1 と 2 は約 20m しか離れておらず、経路全体を出す倍率では同じ場所に重なる。
      // 重なった印は上の 1 つ（後に描く 2）がタップを受ける
      final tapped = await pumpAndTapEach(tester, [
        stop(1, 35.6880, 139.7735),
        stop(2, 35.6881, 139.7736),
        stop(3, 35.684, 139.770),
      ]);
      expect(tapped, [
        [1, 2],
        [1, 2],
        [3]
      ]);
    });

    testWidgets('onStopsTap を渡さなければ、印は押せない', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: RideRouteMap(points: route, stops: [stop(1, 35.688, 139.7735)]),
      ));
      await tester.pump();
      expect(
        find.ancestor(
            of: find.byIcon(Icons.local_parking),
            matching: find.byType(GestureDetector)),
        findsNothing,
      );
    });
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
}
