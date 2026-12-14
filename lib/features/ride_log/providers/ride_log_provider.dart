import '../../../core/utils/distance.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/database_provider.dart';
import '../../../models/ride_log.dart';
import '../ride_math.dart';
import '../ride_tracker.dart';

final rideLogRepositoryProvider = Provider<RideLogRepository>((ref) {
  return RideLogRepository(ref.watch(appDatabaseProvider));
});

/// 全バイクの移動ログ（新しい順）。記録中のものを含む
final allRideLogsProvider = StreamProvider<List<RideLog>>((ref) {
  return ref.watch(rideLogRepositoryProvider).watchRides();
});

/// 記録中の移動ログ。無ければ null
final activeRideLogProvider = StreamProvider<RideLog?>((ref) {
  return ref.watch(rideLogRepositoryProvider).watchActiveRide();
});

final rideLogProvider = StreamProvider.family<RideLog?, String>((ref, rideId) {
  return ref.watch(rideLogRepositoryProvider).watchRide(rideId);
});

final ridePointsProvider =
    StreamProvider.family<List<RidePoint>, String>((ref, rideId) {
  return ref.watch(rideLogRepositoryProvider).watchPoints(rideId);
});

final rideStopsProvider =
    StreamProvider.family<List<RideStop>, String>((ref, rideId) {
  return ref.watch(rideLogRepositoryProvider).watchStops(rideId);
});

final rideCommentsProvider =
    StreamProvider.family<List<RideSegmentComment>, String>((ref, rideId) {
  return ref.watch(rideLogRepositoryProvider).watchComments(rideId);
});

/// 移動ログを記録中に、別の移動ログを始めようとしたときに投げる
class RideAlreadyActiveException implements Exception {
  final RideLog active;
  const RideAlreadyActiveException(this.active);
}

/// 端末内 DB に対して移動ログを読み書きするリポジトリ
class RideLogRepository {
  final AppDatabase _db;
  final _uuid = const Uuid();

  RideLogRepository(this._db);

  // ---- 移動ログ ----

  Stream<List<RideLog>> watchRides() {
    return (_db.select(_db.rideLogs)
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
        .watch()
        .map((rows) => rows.map(_toRide).toList());
  }

  Stream<RideLog?> watchRide(String rideId) {
    return (_db.select(_db.rideLogs)..where((t) => t.id.equals(rideId)))
        .watchSingleOrNull()
        .map((row) => row == null ? null : _toRide(row));
  }

  Future<RideLog?> getRide(String rideId) async {
    final row = await (_db.select(_db.rideLogs)
          ..where((t) => t.id.equals(rideId)))
        .getSingleOrNull();
    return row == null ? null : _toRide(row);
  }

  SimpleSelectStatement<$RideLogsTable, RideLogRow> _activeQuery() {
    return _db.select(_db.rideLogs)
      ..where((t) => t.status.equalsValue(RideStatus.saved).not())
      ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
      ..limit(1);
  }

  Stream<RideLog?> watchActiveRide() {
    return _activeQuery()
        .watchSingleOrNull()
        .map((row) => row == null ? null : _toRide(row));
  }

  Future<RideLog?> getActiveRide() async {
    final row = await _activeQuery().getSingleOrNull();
    return row == null ? null : _toRide(row);
  }

  /// 移動ログを始める。
  ///
  /// 同時に記録できる移動ログは 1 本だけにする。2 本同時に記録すると、同じ距離を
  /// バイクの走行距離へ 2 回足してしまうため。記録中のものがあれば [RideAlreadyActiveException] を投げる
  Future<RideLog> startRide(String bikeId, {DateTime? now}) async {
    final at = now ?? DateTime.now();
    return _db.transaction(() async {
      final active = await getActiveRide();
      if (active != null) throw RideAlreadyActiveException(active);
      final ride = RideLog(
        id: _uuid.v4(),
        bikeId: bikeId,
        status: RideStatus.moving,
        startedAt: at,
        createdAt: at,
        updatedAt: at,
      );
      await _db.into(_db.rideLogs).insert(RideLogsCompanion.insert(
            id: ride.id,
            bikeId: bikeId,
            status: RideStatus.moving,
            startedAt: at,
            createdAt: at,
            updatedAt: at,
          ));
      return ride;
    });
  }

  /// 位置の取得側から届いた出来事を、記録中の移動ログに書き込む。
  ///
  /// 距離は、直前の点からの直線距離を足していく。途切れたあとの点も、通った道は分からないが
  /// 走ったことは確かなので、直線で結んだ距離を足す（実際より短めになる）。
  ///
  /// 走り出す前は、点を書き込むたびに [_findDeparture] で走り出したかを確かめる。
  /// 走り出したら、それより前の点と停車を消し、時間をその日時から数える。
  /// 利用者が「記録を始める」を押してからバイクで走り出すまで、自宅や店で待ったり歩いたりした分を
  /// 時間と距離に入れないため
  Future<void> applyEvents(
    String rideId,
    List<RideTrackerEvent> events, {
    RideTrackingConfig config = RideTrackingConfig.standard,
  }) async {
    if (events.isEmpty) return;
    await _db.transaction(() async {
      final ride = await getRide(rideId);
      if (ride == null || !ride.isRecording) return;
      var startedAt = ride.startedAt;
      var departedAt = ride.departedAt;

      final lastRow = await (_db.select(_db.ridePoints)
            ..where((t) => t.rideLogId.equals(rideId))
            ..orderBy([(t) => OrderingTerm.desc(t.recordedAt)])
            ..limit(1))
          .getSingleOrNull();
      var last = lastRow == null ? null : (lastRow.latitude, lastRow.longitude);
      var distance = ride.distanceMeters;
      var status = ride.status;

      for (final event in events) {
        // 記録を始める前の位置（iOS が最後に取った位置を最初に届けることがある）は使わない
        if (event.at.isBefore(startedAt)) continue;
        switch (event) {
          case RidePointEvent():
            if (last != null) {
              distance += distanceMeters(
                  last.$1, last.$2, event.latitude, event.longitude);
            }
            last = (event.latitude, event.longitude);
            await _db.into(_db.ridePoints).insert(RidePointsCompanion.insert(
                  rideLogId: rideId,
                  recordedAt: event.at,
                  latitude: event.latitude,
                  longitude: event.longitude,
                  accuracy: event.accuracy,
                  afterGap: Value(event.afterGap),
                ));
            if (departedAt == null) {
              final origin = await _findDeparture(rideId, event, config);
              if (origin != null) {
                departedAt = origin;
                startedAt = origin;
                distance = await _dropBeforeDeparture(rideId, origin);
              }
            }
          case RideStopEvent():
            if (status == RideStatus.stopped) continue;
            status = RideStatus.stopped;
            await _db.into(_db.rideStops).insert(RideStopsCompanion.insert(
                  rideLogId: rideId,
                  startedAt: event.at,
                  latitude: event.latitude,
                  longitude: event.longitude,
                ));
          case RideResumeEvent():
            if (status != RideStatus.stopped) continue;
            status = RideStatus.moving;
            await _closeOpenStops(rideId, event.at);
        }
      }

      await (_db.update(_db.rideLogs)..where((t) => t.id.equals(rideId)))
          .write(RideLogsCompanion(
        status: Value(status),
        startedAt: Value(startedAt),
        departedAt: Value(departedAt),
        distanceMeters: Value(distance),
        updatedAt: Value(DateTime.now()),
      ));
    });
  }

  /// [latest] までの [RideTrackingConfig.departWithin] の間の点のうち、[latest] から
  /// [RideTrackingConfig.departDistanceMeters] 以上離れた最も古い点を探し、その日時を返す。無ければ null。
  ///
  /// 進んだ距離は、点をつないだ道のりではなく [latest] との直線距離で測る。止まっている間の位置のズレは
  /// 行ったり来たりするので、道のりで測ると止まっていても走り出したことになるため
  Future<DateTime?> _findDeparture(
    String rideId,
    RidePointEvent latest,
    RideTrackingConfig config,
  ) async {
    final from = latest.at.subtract(config.departWithin);
    final rows = await (_db.select(_db.ridePoints)
          ..where((t) =>
              t.rideLogId.equals(rideId) &
              t.recordedAt.isBiggerOrEqualValue(from) &
              t.recordedAt.isSmallerThanValue(latest.at))
          ..orderBy([(t) => OrderingTerm.asc(t.recordedAt)]))
        .get();
    for (final row in rows) {
      final d = distanceMeters(
          row.latitude, row.longitude, latest.latitude, latest.longitude);
      if (d >= config.departDistanceMeters) return row.recordedAt;
    }
    return null;
  }

  /// 走り出した日時 [departedAt] より前の点と停車を消し、残った点で距離を数え直して返す
  Future<double> _dropBeforeDeparture(
      String rideId, DateTime departedAt) async {
    await (_db.delete(_db.ridePoints)
          ..where((t) =>
              t.rideLogId.equals(rideId) &
              t.recordedAt.isSmallerThanValue(departedAt)))
        .go();
    await (_db.delete(_db.rideStops)
          ..where((t) =>
              t.rideLogId.equals(rideId) &
              t.startedAt.isSmallerThanValue(departedAt)))
        .go();
    final points = await getPoints(rideId);
    var distance = 0.0;
    for (var i = 1; i < points.length; i++) {
      distance += distanceMeters(points[i - 1].latitude,
          points[i - 1].longitude, points[i].latitude, points[i].longitude);
    }
    return distance;
  }

  Future<void> _closeOpenStops(String rideId, DateTime at) {
    return (_db.update(_db.rideStops)
          ..where((t) => t.rideLogId.equals(rideId) & t.endedAt.isNull()))
        .write(RideStopsCompanion(endedAt: Value(at)));
  }

  /// 移動ログを保存し、その距離をバイクの走行距離に足す。
  ///
  /// 足す距離は km に四捨五入する。バイクの走行距離は km 単位の整数で持つため
  Future<RideLog> saveRide(String rideId, {DateTime? now}) async {
    final at = now ?? DateTime.now();
    await _db.transaction(() async {
      final ride = await getRide(rideId);
      if (ride == null || !ride.isRecording) return;
      await _closeOpenStops(rideId, at);

      final bike = await (_db.select(_db.bikes)
            ..where((t) => t.id.equals(ride.bikeId)))
          .getSingle();
      // バイクの走行距離と同じ 100 m の位まで足す
      final addedKm = roundToTenthKm(ride.distanceMeters / 1000);
      final mileage = roundToTenthKm(bike.currentMileage + addedKm);
      await (_db.update(_db.bikes)..where((t) => t.id.equals(bike.id)))
          .write(BikesCompanion(
        currentMileage: Value(mileage),
        updatedAt: Value(at),
      ));
      await (_db.update(_db.rideLogs)..where((t) => t.id.equals(rideId)))
          .write(RideLogsCompanion(
        status: const Value(RideStatus.saved),
        endedAt: Value(at),
        addedKm: Value(addedKm),
        mileageAtEnd: Value(mileage),
        updatedAt: Value(at),
      ));
    });
    return (await getRide(rideId))!;
  }

  /// 移動ログを削除し、保存したときに足した距離をバイクの走行距離から引く（0 より下にはしない）。
  ///
  /// 引くのは、電車の中で記録してしまった等の、走っていない移動ログを消すことが多いと見込むため
  Future<void> deleteRide(String rideId) async {
    await _db.transaction(() async {
      final ride = await getRide(rideId);
      if (ride == null) return;
      final addedKm = ride.addedKm ?? 0.0;
      if (addedKm > 0) {
        final bike = await (_db.select(_db.bikes)
              ..where((t) => t.id.equals(ride.bikeId)))
            .getSingleOrNull();
        if (bike != null) {
          final mileage = roundToTenthKm(bike.currentMileage - addedKm);
          await (_db.update(_db.bikes)..where((t) => t.id.equals(bike.id)))
              .write(BikesCompanion(
            currentMileage: Value(mileage < 0 ? 0.0 : mileage),
            updatedAt: Value(DateTime.now()),
          ));
        }
      }
      await (_db.delete(_db.rideLogs)..where((t) => t.id.equals(rideId))).go();
    });
  }

  // ---- 位置・停車 ----

  Stream<List<RidePoint>> watchPoints(String rideId) {
    return (_db.select(_db.ridePoints)
          ..where((t) => t.rideLogId.equals(rideId))
          ..orderBy([(t) => OrderingTerm.asc(t.recordedAt)]))
        .watch()
        .map((rows) => rows.map(_toPoint).toList());
  }

  Future<List<RidePoint>> getPoints(String rideId) async {
    final rows = await (_db.select(_db.ridePoints)
          ..where((t) => t.rideLogId.equals(rideId))
          ..orderBy([(t) => OrderingTerm.asc(t.recordedAt)]))
        .get();
    return rows.map(_toPoint).toList();
  }

  Stream<List<RideStop>> watchStops(String rideId) {
    return (_db.select(_db.rideStops)
          ..where((t) => t.rideLogId.equals(rideId))
          ..orderBy([(t) => OrderingTerm.asc(t.startedAt)]))
        .watch()
        .map((rows) => rows.map(_toStop).toList());
  }

  Future<List<RideStop>> getStops(String rideId) async {
    final rows = await (_db.select(_db.rideStops)
          ..where((t) => t.rideLogId.equals(rideId))
          ..orderBy([(t) => OrderingTerm.asc(t.startedAt)]))
        .get();
    return rows.map(_toStop).toList();
  }

  /// 停車のメモを保存する。前後の空白は除き、空にすればメモを消す
  Future<void> saveStopMemo(int stopId, String memo) async {
    await (_db.update(_db.rideStops)..where((t) => t.id.equals(stopId)))
        .write(RideStopsCompanion(memo: Value(memo.trim())));
  }

  // ---- 区間の感想 ----

  Stream<List<RideSegmentComment>> watchComments(String rideId) {
    return (_db.select(_db.rideSegmentComments)
          ..where((t) => t.rideLogId.equals(rideId))
          ..orderBy([(t) => OrderingTerm.asc(t.startAt)]))
        .watch()
        .map((rows) => rows.map(_toComment).toList());
  }

  /// 区間の感想を保存する（id が空なら新規作成）
  Future<RideSegmentComment> saveComment(RideSegmentComment comment) async {
    final now = DateTime.now();
    final isNew = comment.id.isEmpty;
    final saved = RideSegmentComment(
      id: isNew ? _uuid.v4() : comment.id,
      rideLogId: comment.rideLogId,
      startAt: comment.startAt,
      endAt: comment.endAt,
      body: comment.body,
      createdAt: isNew ? now : comment.createdAt,
      updatedAt: now,
    );
    await _db.into(_db.rideSegmentComments).insertOnConflictUpdate(
          RideSegmentCommentsCompanion.insert(
            id: saved.id,
            rideLogId: saved.rideLogId,
            startAt: saved.startAt,
            endAt: saved.endAt,
            body: saved.body,
            createdAt: saved.createdAt,
            updatedAt: saved.updatedAt,
          ),
        );
    return saved;
  }

  Future<void> deleteComment(String commentId) async {
    await (_db.delete(_db.rideSegmentComments)
          ..where((t) => t.id.equals(commentId)))
        .go();
  }

  // ---- 変換 ----

  RideLog _toRide(RideLogRow row) => RideLog(
        id: row.id,
        bikeId: row.bikeId,
        status: row.status,
        startedAt: row.startedAt,
        departedAt: row.departedAt,
        endedAt: row.endedAt,
        distanceMeters: row.distanceMeters,
        addedKm: row.addedKm,
        mileageAtEnd: row.mileageAtEnd,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );

  RidePoint _toPoint(RidePointRow row) => RidePoint(
        id: row.id,
        recordedAt: row.recordedAt,
        latitude: row.latitude,
        longitude: row.longitude,
        accuracy: row.accuracy,
        afterGap: row.afterGap,
      );

  RideStop _toStop(RideStopRow row) => RideStop(
        id: row.id,
        startedAt: row.startedAt,
        endedAt: row.endedAt,
        latitude: row.latitude,
        longitude: row.longitude,
        memo: row.memo,
      );

  RideSegmentComment _toComment(RideSegmentCommentRow row) =>
      RideSegmentComment(
        id: row.id,
        rideLogId: row.rideLogId,
        startAt: row.startAt,
        endAt: row.endAt,
        body: row.body,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );
}
