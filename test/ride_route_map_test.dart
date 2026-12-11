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
}
