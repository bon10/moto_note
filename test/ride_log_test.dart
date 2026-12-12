import 'dart:async';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moto_note/core/providers/database_provider.dart';
import 'package:moto_note/core/router/app_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:moto_note/core/database/app_database.dart';
import 'package:moto_note/features/bikes/providers/bike_provider.dart';
import 'package:moto_note/features/records/record_entry.dart';
import 'package:moto_note/features/ride_log/location_permission.dart';
import 'package:moto_note/features/ride_log/providers/ride_log_provider.dart';
import 'package:moto_note/features/ride_log/ride_math.dart';
import 'package:moto_note/features/ride_log/ride_recorder.dart';
import 'package:moto_note/features/ride_log/ride_tracker.dart';
import 'package:moto_note/features/ride_log/screens/ride_detail_screen.dart';
import 'package:moto_note/features/ride_log/widgets/ride_route_map.dart';
import 'package:moto_note/features/ride_log/widgets/ride_stop_sheet.dart';
import 'package:moto_note/features/shell/record_kind.dart';
import 'package:moto_note/features/shell/record_usage.dart';
import 'package:moto_note/features/statistics/review_summary.dart';
import 'package:moto_note/models/bike.dart';
import 'package:moto_note/models/ride_log.dart';

/// 位置の取得側の偽物。届ける出来事をテストから積む
class FakeRideTracker implements RideTracker {
  bool active = false;
  bool? lastAfterGap;
  final queued = <RideTrackerEvent>[];
  final _available = StreamController<void>.broadcast();

  void push(List<RideTrackerEvent> events) {
    queued.addAll(events);
    _available.add(null);
  }

  /// 端末の位置情報の許可。許可が無いときの案内を確かめるテストで変える
  LocationAuthorization auth = LocationAuthorization.always;

  @override
  Future<LocationAuthorization> authorization() async => auth;
  @override
  Future<LocationAuthorization> requestWhenInUse() async =>
      LocationAuthorization.whenInUse;
  @override
  Future<LocationAuthorization> requestAlways() async =>
      LocationAuthorization.always;
  @override
  Future<void> start(RideTrackingConfig config, {bool afterGap = false}) async {
    active = true;
    lastAfterGap = afterGap;
  }

  @override
  Future<void> stop() async => active = false;
  @override
  Future<bool> isActive() async => active;
  @override
  Future<List<RideTrackerEvent>> takeEvents() async {
    final events = [...queued];
    queued.clear();
    return events;
  }

  @override
  Stream<void> get eventsAvailable => _available.stream;
}

/// 緯度 0.001 度はおよそ 111m
RidePointEvent point(DateTime at, double lat,
        {double lng = 139.0, bool gap = false}) =>
    RidePointEvent(
        at: at, latitude: lat, longitude: lng, accuracy: 5, afterGap: gap);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late RideLogRepository rides;
  late BikeRepository bikes;
  late Bike bike;
  final t0 = DateTime(2026, 12, 6, 9);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    rides = RideLogRepository(db);
    bikes = BikeRepository(db);
    bike = await bikes.createBike(Bike(
      id: '',
      name: 'CB400SF',
      model: 'NC42',
      currentMileage: 10000,
      createdAt: t0,
      updatedAt: t0,
    ));
  });

  tearDown(() => db.close());

  group('distanceMeters', () {
    test('緯度 1 度はおよそ 111km', () {
      expect(distanceMeters(35, 139, 36, 139), closeTo(111195, 10));
    });
  });

  group('RideLogRepository', () {
    test('記録中の移動ログがあれば、別の移動ログは始められない', () async {
      final ride = await rides.startRide(bike.id, now: t0);
      expect(ride.status, RideStatus.moving);
      expect(
        () => rides.startRide(bike.id, now: t0),
        throwsA(isA<RideAlreadyActiveException>()),
      );
    });

    test('点の間の距離を足し、始める前の点は使わない', () async {
      final ride = await rides.startRide(bike.id, now: t0);
      await rides.applyEvents(ride.id, [
        point(t0.subtract(const Duration(minutes: 1)), 34.0),
        point(t0.add(const Duration(seconds: 10)), 35.000),
        point(t0.add(const Duration(seconds: 20)), 35.001),
      ]);
      await rides.applyEvents(ride.id, [
        point(t0.add(const Duration(seconds: 30)), 35.002),
      ]);
      final saved = (await rides.getRide(ride.id))!;
      expect(saved.distanceMeters, closeTo(222.4, 1));
      expect(await rides.getPoints(ride.id), hasLength(3));
    });

    test('停車と走り出しを記録し、停車中の状態を持つ', () async {
      final ride = await rides.startRide(bike.id, now: t0);
      final stopAt = t0.add(const Duration(minutes: 10));
      await rides.applyEvents(ride.id, [
        point(t0.add(const Duration(minutes: 1)), 35.0),
        RideStopEvent(at: stopAt, latitude: 35.0, longitude: 139.0),
      ]);
      expect((await rides.getRide(ride.id))!.status, RideStatus.stopped);

      final resumeAt = t0.add(const Duration(minutes: 25));
      await rides.applyEvents(ride.id, [RideResumeEvent(resumeAt)]);
      expect((await rides.getRide(ride.id))!.status, RideStatus.moving);
      final stops = await rides.getStops(ride.id);
      expect(stops, hasLength(1));
      expect(stops.single.startedAt, stopAt);
      expect(stops.single.endedAt, resumeAt);
    });

    test('途切れたあとの点も、直線で結んだ距離を足して印を残す', () async {
      final ride = await rides.startRide(bike.id, now: t0);
      await rides.applyEvents(ride.id, [
        point(t0.add(const Duration(minutes: 1)), 35.0),
        point(t0.add(const Duration(minutes: 30)), 35.01, gap: true),
      ]);
      expect((await rides.getRide(ride.id))!.distanceMeters, closeTo(1112, 2));
      expect((await rides.getPoints(ride.id)).last.afterGap, isTrue);
    });

    test('保存すると距離を km に四捨五入して走行距離に足し、停車を閉じる', () async {
      final ride = await rides.startRide(bike.id, now: t0);
      await rides.applyEvents(ride.id, [
        point(t0.add(const Duration(minutes: 1)), 35.0),
        point(t0.add(const Duration(minutes: 30)), 35.025), // 約 2.78km
        RideStopEvent(
            at: t0.add(const Duration(minutes: 31)),
            latitude: 35.025,
            longitude: 139),
      ]);
      final end = t0.add(const Duration(hours: 1));
      final saved = await rides.saveRide(ride.id, now: end);

      expect(saved.status, RideStatus.saved);
      expect(saved.endedAt, end);
      expect(saved.addedKm, 3);
      expect(saved.mileageAtEnd, 10003);
      expect((await bikes.getBike(bike.id))!.currentMileage, 10003);
      expect((await rides.getStops(ride.id)).single.endedAt, end);
      expect(await rides.getActiveRide(), isNull);
    });

    test('削除すると足した距離を走行距離から引き、0 より下にはしない', () async {
      final ride = await rides.startRide(bike.id, now: t0);
      await rides.applyEvents(ride.id, [
        point(t0.add(const Duration(minutes: 1)), 35.0),
        point(t0.add(const Duration(minutes: 30)), 35.05), // 約 5.56km
      ]);
      final saved = await rides.saveRide(ride.id, now: t0);
      expect(saved.addedKm, 6);

      await rides.deleteRide(ride.id);
      expect((await bikes.getBike(bike.id))!.currentMileage, 10000);
      expect(await rides.getRide(ride.id), isNull);

      // 手で走行距離を小さく直したあとに消しても、負にはしない
      final ride2 = await rides.startRide(bike.id, now: t0);
      await rides.applyEvents(ride2.id, [
        point(t0.add(const Duration(minutes: 1)), 35.0),
        point(t0.add(const Duration(minutes: 30)), 35.05),
      ]);
      await rides.saveRide(ride2.id, now: t0);
      await bikes.updateMileage(bike.id, 2);
      await rides.deleteRide(ride2.id);
      expect((await bikes.getBike(bike.id))!.currentMileage, 0);
    });

    test('区間の感想は別テーブルに保存し、移動ログを消すと一緒に消える', () async {
      final ride = await rides.startRide(bike.id, now: t0);
      final comment = await rides.saveComment(RideSegmentComment(
        id: '',
        rideLogId: ride.id,
        startAt: t0,
        endAt: t0.add(const Duration(minutes: 5)),
        body: 'ここはワインディングがよい',
        createdAt: t0,
        updatedAt: t0,
      ));
      expect(await rides.watchComments(ride.id).first, hasLength(1));

      await rides.saveComment(RideSegmentComment(
        id: comment.id,
        rideLogId: ride.id,
        startAt: t0,
        endAt: t0.add(const Duration(minutes: 5)),
        body: 'この道は面白くない',
        createdAt: comment.createdAt,
        updatedAt: t0,
      ));
      final comments = await rides.watchComments(ride.id).first;
      expect(comments.single.body, 'この道は面白くない');

      await rides.deleteRide(ride.id);
      expect(await db.select(db.rideSegmentComments).get(), isEmpty);
    });

    test('バイクを削除すると移動ログと位置も消える', () async {
      final ride = await rides.startRide(bike.id, now: t0);
      await rides.applyEvents(
          ride.id, [point(t0.add(const Duration(minutes: 1)), 35.0)]);
      await bikes.deleteBike(bike.id);
      expect(await db.select(db.rideLogs).get(), isEmpty);
      expect(await db.select(db.ridePoints).get(), isEmpty);
    });
  });

  group('走り出しの判定', () {
    Duration s(int seconds) => Duration(seconds: seconds);

    test('歩く速さで動いても走り出しとせず、点はそのまま残す', () async {
      final ride = await rides.startRide(bike.id, now: t0);
      // 1 分に約 78m（時速約 4.7km）
      await rides.applyEvents(ride.id, [
        for (var i = 0; i <= 5; i++)
          point(t0.add(s(10 + i * 60)), 35.0 + i * 0.0007),
      ]);
      final saved = (await rides.getRide(ride.id))!;
      expect(saved.isWaitingToDepart, isTrue);
      expect(saved.startedAt, t0);
      expect(await rides.getPoints(ride.id), hasLength(6));
    });

    test('1 分以内に 200m 進んだら、その動き始めを時間の始まりにし、それより前の点と停車を捨てる', () async {
      final ride = await rides.startRide(bike.id, now: t0);
      // 自宅で待つ → 停車 → 歩いてバイクへ
      await rides.applyEvents(ride.id, [
        point(t0.add(s(10)), 35.0),
        RideStopEvent(at: t0.add(s(10)), latitude: 35.0, longitude: 139.0),
        RideResumeEvent(t0.add(s(3600))),
        point(t0.add(s(3600)), 35.0005),
        point(t0.add(s(3660)), 35.0012),
      ]);
      expect((await rides.getRide(ride.id))!.isWaitingToDepart, isTrue);

      // バイクで走り出す。20 秒ごとに約 111m
      final departAt = t0.add(s(3720));
      await rides.applyEvents(ride.id, [
        point(departAt, 35.0013),
        point(t0.add(s(3740)), 35.0023),
        point(t0.add(s(3760)), 35.0033),
      ]);

      final saved = (await rides.getRide(ride.id))!;
      expect(saved.isWaitingToDepart, isFalse);
      expect(saved.departedAt, departAt);
      expect(saved.startedAt, departAt);
      expect(saved.status, RideStatus.moving);
      expect(saved.distanceMeters, closeTo(222.4, 1));
      final points = await rides.getPoints(ride.id);
      expect(points.map((p) => p.recordedAt), [
        departAt,
        t0.add(s(3740)),
        t0.add(s(3760)),
      ]);
      expect(await rides.getStops(ride.id), isEmpty);
    });

    test('走り出したあとの停車は捨てない', () async {
      final ride = await rides.startRide(bike.id, now: t0);
      await rides.applyEvents(ride.id, [
        point(t0.add(s(10)), 35.0),
        point(t0.add(s(30)), 35.001),
        point(t0.add(s(50)), 35.002),
        RideStopEvent(at: t0.add(s(50)), latitude: 35.002, longitude: 139.0),
        RideResumeEvent(t0.add(s(1000))),
        point(t0.add(s(1000)), 35.003),
      ]);
      final saved = (await rides.getRide(ride.id))!;
      expect(saved.departedAt, t0.add(s(10)));
      expect(await rides.getStops(ride.id), hasLength(1));
      expect(await rides.getPoints(ride.id), hasLength(4));
    });
  });

  group('computeDurations', () {
    test('停車していた時間を合計から引いて、走っていた時間を求める', () {
      final ride = RideLog(
        id: 'r',
        bikeId: 'b',
        status: RideStatus.saved,
        startedAt: t0,
        endedAt: t0.add(const Duration(hours: 2)),
        createdAt: t0,
        updatedAt: t0,
      );
      final d = computeDurations(
          ride,
          [
            RideStop(
                id: 1,
                startedAt: t0.add(const Duration(minutes: 30)),
                endedAt: t0.add(const Duration(minutes: 50)),
                latitude: 0,
                longitude: 0),
          ],
          now: t0);
      expect(d.total, const Duration(hours: 2));
      expect(d.stopped, const Duration(minutes: 20));
      expect(d.moving, const Duration(minutes: 100));
    });

    test('記録中で停車中なら、今までを停車として数える', () {
      final ride = RideLog(
        id: 'r',
        bikeId: 'b',
        status: RideStatus.stopped,
        startedAt: t0,
        createdAt: t0,
        updatedAt: t0,
      );
      final d = computeDurations(
          ride,
          [
            RideStop(
                id: 1,
                startedAt: t0.add(const Duration(minutes: 40)),
                latitude: 0,
                longitude: 0),
          ],
          now: t0.add(const Duration(hours: 1)));
      expect(d.total, const Duration(hours: 1));
      expect(d.stopped, const Duration(minutes: 20));
    });
  });

  group('RideRecorder', () {
    late FakeRideTracker tracker;
    late RideRecorder recorder;
    late List<String> refreshed;

    setUp(() {
      tracker = FakeRideTracker();
      refreshed = [];
      recorder = RideRecorder(
        rides: rides,
        tracker: tracker,
        refreshBike: (bikeId) async {
          refreshed.add(bikeId);
          return [];
        },
      );
    });

    tearDown(() => recorder.dispose());

    test('始めて、届いた位置を書き込み、保存すると位置の取得をやめて時期を判定し直す', () async {
      // 前の記録の取り残しは新しい移動ログに混ぜない
      tracker.queued.add(point(DateTime.now(), 10));
      final ride = await recorder.start(bike.id);
      expect(tracker.active, isTrue);
      expect(tracker.lastAfterGap, isFalse);

      // 20 秒ごとに約 111m 進んで走り出す
      final now = DateTime.now();
      tracker.queued.addAll([
        point(now.add(const Duration(seconds: 1)), 35.0),
        point(now.add(const Duration(seconds: 21)), 35.001),
        point(now.add(const Duration(seconds: 41)), 35.002),
      ]);
      final result = await recorder.finish(ride.id);
      expect(tracker.active, isFalse);
      expect(result!.ride.distanceMeters, closeTo(222.4, 1));
      expect(await rides.getPoints(ride.id), hasLength(3));
      expect(refreshed, [bike.id]);
    });

    test('一度も走り出さないまま終えると、移動ログを残さず、走行距離にも足さない', () async {
      final ride = await recorder.start(bike.id);
      // 1 分に約 78m（時速約 4.7km）で歩く
      final now = DateTime.now();
      tracker.queued.addAll([
        for (var i = 0; i <= 30; i++)
          point(now.add(Duration(seconds: 1 + i * 60)), 35.0 + i * 0.0007),
      ]);
      final result = await recorder.finish(ride.id);
      expect(result, isNull);
      expect(tracker.active, isFalse);
      expect(await rides.getRide(ride.id), isNull);
      expect((await bikes.getBike(bike.id))!.currentMileage, 10000);
      expect(refreshed, isEmpty);
    });

    test('位置の取得側が走り出さないまま記録をやめたら、移動ログを消す', () async {
      final ride = await recorder.start(bike.id);
      final now = DateTime.now();
      tracker.queued.addAll([
        point(now.add(const Duration(seconds: 1)), 35.0),
        RideAbandonEvent(now.add(const Duration(minutes: 30))),
      ]);
      tracker.active = false;
      await recorder.sync();
      expect(await rides.getRide(ride.id), isNull);
      expect(await rides.getActiveRide(), isNull);
    });

    test('アプリ側で走り出したと判定していれば、記録をやめた知らせが来ても消さない', () async {
      final ride = await recorder.start(bike.id);
      final now = DateTime.now();
      await rides.applyEvents(ride.id, [
        point(now.add(const Duration(seconds: 1)), 35.0),
        point(now.add(const Duration(seconds: 21)), 35.001),
        point(now.add(const Duration(seconds: 41)), 35.002),
      ]);
      tracker.queued
          .add(RideAbandonEvent(now.add(const Duration(minutes: 30))));
      await recorder.sync();
      expect((await rides.getRide(ride.id))!.isRecording, isTrue);
    });

    test('起動時、走り出さないまま 30 分たった記録は、位置の取得を再開せずに消す', () async {
      final ride = await rides.startRide(bike.id, now: t0);
      await recorder.restore(now: t0.add(const Duration(minutes: 30)));
      expect(tracker.active, isFalse);
      expect(await rides.getRide(ride.id), isNull);
    });

    test('起動時、走り出す前でも 30 分たっていなければ、位置の取得を再開する', () async {
      final ride = await rides.startRide(bike.id, now: t0);
      await recorder.restore(now: t0.add(const Duration(minutes: 29)));
      expect(tracker.active, isTrue);
      expect(await rides.getRide(ride.id), isNotNull);
    });

    test('出来事が届いたら DB に移す', () async {
      final ride = await recorder.start(bike.id);
      await recorder.restore();
      tracker.push([point(DateTime.now().add(const Duration(seconds: 1)), 35)]);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await recorder.sync();
      expect(await rides.getPoints(ride.id), hasLength(1));
    });

    test('起動時、記録中なのに位置の取得が止まっていれば、途切れたあととして再開する', () async {
      await rides.startRide(bike.id);
      await recorder.restore();
      expect(tracker.active, isTrue);
      expect(tracker.lastAfterGap, isTrue);
    });

    test('起動時、記録中の移動ログが無いのに位置を取っていれば止める', () async {
      tracker.active = true;
      await recorder.restore();
      expect(tracker.active, isFalse);
    });

    test('記録中の移動ログを消すと、位置の取得もやめる', () async {
      final ride = await recorder.start(bike.id);
      await recorder.delete(ride);
      expect(tracker.active, isFalse);
      expect(await rides.getRide(ride.id), isNull);
      // 足した距離が無いので、時期の判定はし直さない
      expect(refreshed, isEmpty);
    });
  });

  group('一覧・ふりかえり・＋ ボタン', () {
    RideLog savedRide(String bikeId, DateTime start, double meters,
            {int? mileageAtEnd}) =>
        RideLog(
          id: 'ride-$bikeId-${start.toIso8601String()}',
          bikeId: bikeId,
          status: RideStatus.saved,
          startedAt: start,
          endedAt: start.add(const Duration(hours: 1)),
          distanceMeters: meters,
          mileageAtEnd: mileageAtEnd,
          createdAt: start,
          updatedAt: start,
        );

    test('「記録」タブで移動ログだけに絞り込める', () {
      final ride = savedRide('a', DateTime(2026, 12, 1, 9), 1000);
      expect(
          mergeRecords(maintenance: [], fuel: [], rides: [ride]), hasLength(1));
      expect(
        mergeRecords(
            maintenance: [],
            fuel: [],
            rides: [ride],
            filter: RecordFilter.fuel),
        isEmpty,
      );
      expect(
        mergeRecords(
                maintenance: [],
                fuel: [],
                rides: [ride],
                filter: RecordFilter.rideLog)
            .single,
        isA<RideLogEntry>(),
      );
    });

    test('ふりかえりで移動ログの回数を数え、保存時の走行距離を走った距離に使う', () {
      final period =
          ReviewPeriod.containing(ReviewUnit.month, DateTime(2026, 12));
      final summary = summarizeReview(
        maintenance: [],
        fuel: [],
        rides: [
          savedRide('a', DateTime(2026, 11, 20), 0, mileageAtEnd: 10000),
          savedRide('a', DateTime(2026, 12, 1), 0, mileageAtEnd: 10120),
          savedRide('a', DateTime(2026, 12, 5), 0, mileageAtEnd: 10200),
        ],
        period: period,
      );
      expect(summary.rideCount, 2);
      expect(summary.distanceKm, 200);
    });

    test('＋ ボタンの並び順と、最初に選ぶバイクに移動ログを使う', () async {
      final now = DateTime(2026, 12, 6, 12);
      final ride = await rides.startRide(bike.id, now: now);
      await (db.update(db.rideLogs)..where((t) => t.id.equals(ride.id)))
          .write(RideLogsCompanion(createdAt: Value(now)));
      final usage = await RecordUsageRepository(db).load(now: now);
      expect(usage.recentCounts[RecordKind.rideLog], 1);
      expect(usage.defaultBikeId, bike.id);
    });
  });

  group('位置情報が使えないときの案内', () {
    /// 「記録を始める」を押して許可を確かめる。返す関数で、確かめた結果を読む
    Future<LocationAuthorization? Function()> start(
        WidgetTester tester, LocationAuthorization auth) async {
      final tracker = FakeRideTracker()..auth = auth;
      LocationAuthorization? result = LocationAuthorization.always;
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                result = await ensureRideLocationPermission(context, tracker),
            child: const Text('記録を始める'),
          ),
        ),
      ));
      await tester.tap(find.text('記録を始める'));
      await tester.pumpAndSettle();
      return () => result;
    }

    testWidgets('このアプリに許可が無いときは、このアプリの位置情報を変えるよう案内し、記録を始めない', (tester) async {
      final result = await start(tester, LocationAuthorization.denied);
      expect(find.text('位置情報が許可されていません'), findsOneWidget);
      expect(find.textContaining('このアプリの位置情報を「常に」'), findsOneWidget);
      await tester.tap(find.text('閉じる'));
      await tester.pumpAndSettle();
      expect(result(), isNull);
    });

    testWidgets('端末全体の位置情報サービスがオフのときは、位置情報サービスをオンにするよう案内し、記録を始めない',
        (tester) async {
      final result = await start(tester, LocationAuthorization.servicesOff);
      expect(find.text('位置情報サービスがオフになっています'), findsOneWidget);
      expect(find.textContaining('「プライバシーとセキュリティ」→「位置情報サービス」'), findsOneWidget);
      await tester.tap(find.text('閉じる'));
      await tester.pumpAndSettle();
      expect(result(), isNull);
    });
  });

  testWidgets('移動ログを記録中に ＋ から移動ログを選ぶと、保存して新しく始めるかを尋ねる', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final ride =
        (await tester.runAsync(() => rides.startRide(bike.id, now: t0)))!;
    final container = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      rideTrackerProvider.overrideWithValue(FakeRideTracker()),
    ]);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: container.read(routerProvider)),
    ));
    await _settle(tester);
    // ホームの上部に記録中のお知らせを出す。まだ走り出していないので出発準備中
    expect(find.text('移動ログを記録中（出発準備中）'), findsOneWidget);

    await tester.tap(find.byTooltip('記録する'));
    await _settle(tester);
    await tester.tap(find.text('移動ログ'));
    await _settle(tester);
    expect(find.text('すでに移動ログを記録中です。今の記録を保存して終え、新しく始めますか？'), findsOneWidget);

    // やめれば今の記録はそのまま
    await tester.tap(find.text('やめる'));
    await _settle(tester);
    expect((await tester.runAsync(() => rides.getRide(ride.id)))!.isRecording,
        isTrue);

    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 1));
  });

  group('停車のメモ', () {
    /// 保存した移動ログを、[count] 回の停車（15 分ずつ、1 時間おき）と一緒に作る
    Future<RideLog> savedRideWithStops(int count) async {
      final ride = await rides.startRide(bike.id, now: t0);
      await db.batch((b) {
        b.insertAll(db.ridePoints, [
          for (var i = 0; i <= count; i++)
            RidePointsCompanion.insert(
              rideLogId: ride.id,
              recordedAt: t0.add(Duration(hours: i)),
              latitude: 35.0 + 0.1 * i,
              longitude: 139,
              accuracy: 5,
            ),
        ]);
        b.insertAll(db.rideStops, [
          for (var i = 0; i < count; i++)
            RideStopsCompanion.insert(
              rideLogId: ride.id,
              startedAt: t0.add(Duration(hours: i, minutes: 30)),
              endedAt: Value(t0.add(Duration(hours: i, minutes: 45))),
              latitude: 35.05 + 0.1 * i,
              longitude: 139,
            ),
        ]);
      });
      await (db.update(db.rideLogs)..where((t) => t.id.equals(ride.id)))
          .write(RideLogsCompanion(
        status: const Value(RideStatus.saved),
        departedAt: Value(t0),
        endedAt: Value(t0.add(Duration(hours: count))),
      ));
      return (await rides.getRide(ride.id))!;
    }

    Future<ProviderContainer> pumpDetail(
        WidgetTester tester, RideLog ride) async {
      final container = ProviderContainer(overrides: [
        appDatabaseProvider.overrideWithValue(db),
        rideTrackerProvider.overrideWithValue(FakeRideTracker()),
      ]);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: RideDetailScreen(rideId: ride.id)),
      ));
      await _settle(tester);
      return container;
    }

    Future<void> close(WidgetTester tester, ProviderContainer container) async {
      await tester.pumpWidget(const SizedBox());
      container.dispose();
      await tester.pump(const Duration(seconds: 1));
    }

    test('メモは前後の空白を除いて保存し、空にすると消える。付けていない停車は空文字', () async {
      final ride = await rides.startRide(bike.id, now: t0);
      await rides.applyEvents(ride.id, [
        point(t0.add(const Duration(minutes: 1)), 35.0),
        point(t0.add(const Duration(minutes: 2)), 35.01),
        RideStopEvent(
            at: t0.add(const Duration(minutes: 3)),
            latitude: 35.01,
            longitude: 139),
      ]);
      final stop = (await rides.getStops(ride.id)).single;
      expect(stop.memo, '');

      await rides.saveStopMemo(stop.id, ' クレープ\n');
      expect((await rides.getStops(ride.id)).single.memo, 'クレープ');

      // 記録中に付けたメモは、走り出して停車が閉じても、保存しても残る
      await rides.applyEvents(
          ride.id, [RideResumeEvent(t0.add(const Duration(minutes: 20)))]);
      await rides.saveRide(ride.id, now: t0.add(const Duration(hours: 1)));
      final closed = (await rides.getStops(ride.id)).single;
      expect(closed.endedAt, t0.add(const Duration(minutes: 20)));
      expect(closed.memo, 'クレープ');

      await rides.saveStopMemo(stop.id, '  ');
      expect((await rides.getStops(ride.id)).single.memo, '');
    });

    test('停車の時刻と長さの表し方。動き出していない停車は「停車中」', () {
      RideStop stop(DateTime? end) => RideStop(
          id: 1,
          startedAt: DateTime(2026, 12, 12, 14, 44),
          endedAt: end,
          latitude: 35,
          longitude: 139);
      expect(formatRideStopTime(stop(DateTime(2026, 12, 12, 14, 59))),
          '14:44 〜 14:59（15分）');
      expect(formatRideStopTime(stop(null)), '14:44 〜（停車中）');
    });

    testWidgets('保存した移動ログの画面に停車を一覧で出し、行からメモを書いて保存できる', (tester) async {
      final ride = (await tester.runAsync(() => savedRideWithStops(2)))!;
      final container = await pumpDetail(tester, ride);

      expect(find.text('停車 2 回・計 30分'), findsOneWidget);
      expect(find.text('9:30 〜 9:45（15分）'), findsOneWidget);
      final second = find.text('10:30 〜 10:45（15分）');
      await tester.ensureVisible(second);
      await tester.pump();
      await tester.tap(second);
      await _settle(tester);

      // 下から出る画面に、その停車の時刻と長さが出る
      expect(second, findsNWidgets(2));
      await tester.enterText(find.byType(TextField), 'トイレ休憩');
      await tester.tap(find.text('保存'));
      await _settle(tester);

      expect(find.byType(TextField), findsNothing);
      expect(find.text('トイレ休憩'), findsOneWidget);
      final stops = (await tester.runAsync(() => rides.getStops(ride.id)))!;
      expect([for (final s in stops) s.memo], ['', 'トイレ休憩']);

      // 書いたメモを開き直すと、入力欄に入っている
      await tester.tap(find.text('トイレ休憩'));
      await _settle(tester);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
          'トイレ休憩');

      await close(tester, container);
    });

    testWidgets('地図の P の印をタップすると、その停車のメモを書く画面が出る', (tester) async {
      final ride = (await tester.runAsync(() => savedRideWithStops(2)))!;
      final container = await pumpDetail(tester, ride);

      final marks = find.descendant(
          of: find.byType(RideRouteMap),
          matching: find.byIcon(Icons.local_parking));
      expect(marks, findsNWidgets(2));
      await tester.tap(marks.first);
      await _settle(tester);

      expect(find.text('9:30 〜 9:45（15分）'), findsNWidgets(2));
      await tester.enterText(find.byType(TextField), 'クレープ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await _settle(tester);
      final stops = (await tester.runAsync(() => rides.getStops(ride.id)))!;
      expect(stops.first.memo, 'クレープ');

      await close(tester, container);
    });

    testWidgets('停車が 5 回より多いときは、最初の 5 回だけを出し、残りはボタンで開く', (tester) async {
      final ride = (await tester.runAsync(() => savedRideWithStops(7)))!;
      final container = await pumpDetail(tester, ride);

      expect(find.byType(RideStopTile, skipOffstage: false), findsNWidgets(5));
      final more = find.text('残り 2 回を表示', skipOffstage: false);
      await tester.ensureVisible(more);
      await tester.pump();
      await tester.tap(more);
      await tester.pump();
      expect(find.byType(RideStopTile, skipOffstage: false), findsNWidgets(7));
      expect(find.text('たたむ', skipOffstage: false), findsOneWidget);

      await close(tester, container);
    });

    testWidgets('記録中の画面でも、走り出したあとは P の印からメモを書ける。走り出す前は押せない', (tester) async {
      final ride =
          (await tester.runAsync(() => rides.startRide(bike.id, now: t0)))!;
      await tester.runAsync(() => db.into(db.rideStops).insert(
          RideStopsCompanion.insert(
              rideLogId: ride.id,
              startedAt: t0.add(const Duration(minutes: 5)),
              latitude: 35,
              longitude: 139)));
      await tester.runAsync(() => db.into(db.ridePoints).insert(
          RidePointsCompanion.insert(
              rideLogId: ride.id,
              recordedAt: t0.add(const Duration(minutes: 4)),
              latitude: 35,
              longitude: 139,
              accuracy: 5)));
      final container = await pumpDetail(tester, ride);
      final mark = find.descendant(
          of: find.byType(RideRouteMap),
          matching: find.byIcon(Icons.local_parking));

      // 走り出す前の停車は、走り出したときに消すので、メモを書かせない
      await tester.tap(mark, warnIfMissed: false);
      await _settle(tester);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('メモ'), findsNothing);

      await tester.runAsync(() => (db.update(db.rideLogs)
            ..where((t) => t.id.equals(ride.id)))
          .write(RideLogsCompanion(
              departedAt: Value(t0), status: const Value(RideStatus.stopped))));
      await _settle(tester);
      await tester.tap(mark);
      await _settle(tester);
      expect(find.text('9:05 〜（停車中）'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '道の駅');
      await tester.tap(find.text('保存'));
      await _settle(tester);
      final stops = (await tester.runAsync(() => rides.getStops(ride.id)))!;
      expect(stops.single.memo, '道の駅');

      // 今の停車の印は今いる地点の旗の下に隠れるので、「停車中」の横のボタンからも書ける
      await tester.tap(find.text('メモ'));
      await _settle(tester);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
          '道の駅');
      await tester.tapAt(const Offset(10, 10));
      await _settle(tester);

      await close(tester, container);
    });
  });

  test('平均速度は停車を除いた走行時間で求め、走行時間が 0 なら「—」', () {
    expect(formatAverageSpeed(11000, const Duration(minutes: 30)), '22 km/h');
    expect(formatAverageSpeed(0, Duration.zero), '—');
  });
}

/// drift の監視クエリは実際の非同期処理で結果を返すため、fake async の外で少し待ってから描画する
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}
