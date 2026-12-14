import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/database_provider.dart';
import '../../../models/fuel_record.dart';
import '../fuel_economy.dart';

final fuelRepositoryProvider = Provider<FuelRepository>((ref) {
  return FuelRepository(ref.watch(appDatabaseProvider));
});

/// バイクごとの給油記録（新しい順）
final fuelRecordsProvider =
    StreamProvider.family<List<FuelRecord>, String>((ref, bikeId) {
  return ref.watch(fuelRepositoryProvider).watchRecords(bikeId);
});

/// 全バイクの給油記録。「記録」タブと「ふりかえり」タブで、バイクをまたいで並べるため
final allFuelRecordsProvider = StreamProvider<List<FuelRecord>>((ref) {
  return ref.watch(fuelRepositoryProvider).watchAllRecords();
});

final fuelRecordProvider =
    StreamProvider.family<FuelRecord?, String>((ref, recordId) {
  return ref.watch(fuelRepositoryProvider).watchRecord(recordId);
});

/// バイクごとの燃費の区間（古い順）
final fuelIntervalsProvider =
    Provider.family<AsyncValue<List<FuelEconomyInterval>>, String>(
        (ref, bikeId) {
  return ref.watch(fuelRecordsProvider(bikeId)).whenData(computeFuelIntervals);
});

/// 端末内 DB に対して給油記録を読み書きするリポジトリ
class FuelRepository {
  final AppDatabase _db;
  final _uuid = const Uuid();

  FuelRepository(this._db);

  Stream<List<FuelRecord>> watchRecords(String bikeId) {
    return _recordsQuery(bikeId)
        .watch()
        .map((rows) => rows.map(_toRecord).toList());
  }

  Stream<List<FuelRecord>> watchAllRecords() {
    return _db
        .select(_db.fuelRecords)
        .watch()
        .map((rows) => rows.map(_toRecord).toList());
  }

  Future<List<FuelRecord>> getRecords(String bikeId) async {
    final rows = await _recordsQuery(bikeId).get();
    return rows.map(_toRecord).toList();
  }

  Stream<FuelRecord?> watchRecord(String recordId) {
    return (_db.select(_db.fuelRecords)..where((t) => t.id.equals(recordId)))
        .watchSingleOrNull()
        .map((row) => row == null ? null : _toRecord(row));
  }

  SimpleSelectStatement<$FuelRecordsTable, FuelRecordRow> _recordsQuery(
      String bikeId) {
    return _db.select(_db.fuelRecords)
      ..where((t) => t.bikeId.equals(bikeId))
      ..orderBy([
        (t) => OrderingTerm.desc(t.mileage),
        (t) => OrderingTerm.desc(t.date),
        // 推定の走行距離は同じ日の記録どうしで同じ値になることがあるため、時刻で並びを決める。
        // 時刻が無い記録は 0 時として扱う（compareFuelRecords と同じ並び）
        (t) => OrderingTerm.desc(coalesce([t.minuteOfDay, const Constant(0)])),
        // 時刻も同じ記録どうしは、入力した順で並びを決める
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
  }

  /// 給油記録を保存する（id が空なら新規作成）。
  ///
  /// 給油時の走行距離がバイクの現在の走行距離より大きい場合は、バイクの走行距離も
  /// その値に更新する。給油のたびに走行距離が記録されるので、距離で決まる
  /// メンテナンスの時期をバイク側の走行距離を手で直さずに判定できるようにするため。
  /// 走行距離が推定値（[FuelRecord.isMileageEstimated]）の記録でも同じく更新する。
  /// 満タンからの距離だけを入力する利用者でも、メンテナンスの時期の判定が進むようにするため。
  Future<FuelRecord> saveRecord(FuelRecord record) async {
    final now = DateTime.now();
    final isNew = record.id.isEmpty;
    final saved = FuelRecord(
      id: isNew ? _uuid.v4() : record.id,
      bikeId: record.bikeId,
      date: DateTime(record.date.year, record.date.month, record.date.day),
      minuteOfDay: record.minuteOfDay,
      mileage: record.mileage,
      tripDistance: record.tripDistance,
      isMileageEstimated: record.isMileageEstimated,
      liters: record.liters,
      cost: record.cost,
      isFullTank: record.isFullTank,
      createdAt: isNew ? now : record.createdAt,
      updatedAt: now,
    );

    await _db.transaction(() async {
      final companion = FuelRecordsCompanion(
        id: Value(saved.id),
        bikeId: Value(saved.bikeId),
        date: Value(saved.date),
        minuteOfDay: Value(saved.minuteOfDay),
        mileage: Value(saved.mileage),
        tripDistance: Value(saved.tripDistance),
        isMileageEstimated: Value(saved.isMileageEstimated),
        liters: Value(saved.liters),
        cost: Value(saved.cost),
        isFullTank: Value(saved.isFullTank),
        createdAt: Value(saved.createdAt),
        updatedAt: Value(saved.updatedAt),
      );
      if (isNew) {
        await _db.into(_db.fuelRecords).insert(companion);
      } else {
        await (_db.update(_db.fuelRecords)..where((t) => t.id.equals(saved.id)))
            .write(companion.copyWith(createdAt: const Value.absent()));
      }

      await (_db.update(_db.bikes)
            ..where((t) =>
                t.id.equals(saved.bikeId) &
                t.currentMileage.isSmallerThanValue(saved.mileage)))
          .write(BikesCompanion(
        currentMileage: Value(saved.mileage),
        updatedAt: Value(now),
      ));
    });
    return saved;
  }

  Future<void> deleteRecord(String recordId) async {
    await (_db.delete(_db.fuelRecords)..where((t) => t.id.equals(recordId)))
        .go();
  }

  FuelRecord _toRecord(FuelRecordRow row) {
    return FuelRecord(
      id: row.id,
      bikeId: row.bikeId,
      date: row.date,
      minuteOfDay: row.minuteOfDay,
      mileage: row.mileage,
      tripDistance: row.tripDistance,
      isMileageEstimated: row.isMileageEstimated,
      liters: row.liters,
      cost: row.cost,
      isFullTank: row.isFullTank,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
