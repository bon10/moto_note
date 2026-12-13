import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/database_provider.dart';
import '../../../models/bike.dart';

/// バイク一覧を取得するプロバイダー（登録日の新しい順）
final bikeListProvider = StreamProvider<List<Bike>>((ref) {
  return ref.watch(bikeRepositoryProvider).watchBikes();
});

/// 特定のバイクを取得するプロバイダー
final bikeProvider = StreamProvider.family<Bike?, String>((ref, bikeId) {
  return ref.watch(bikeRepositoryProvider).watchBike(bikeId);
});

/// バイク操作を提供するプロバイダー
final bikeRepositoryProvider = Provider<BikeRepository>((ref) {
  return BikeRepository(ref.watch(appDatabaseProvider));
});

/// 端末内 DB に対してバイクの CRUD 操作を行うリポジトリ
class BikeRepository {
  final AppDatabase _db;
  final _uuid = const Uuid();

  BikeRepository(this._db);

  Stream<List<Bike>> watchBikes() {
    final query = _db.select(_db.bikes)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch().map((rows) => rows.map(_toBike).toList());
  }

  Stream<Bike?> watchBike(String bikeId) {
    final query = _db.select(_db.bikes)..where((t) => t.id.equals(bikeId));
    return query
        .watchSingleOrNull()
        .map((row) => row == null ? null : _toBike(row));
  }

  Future<Bike?> getBike(String bikeId) async {
    final row = await (_db.select(_db.bikes)..where((t) => t.id.equals(bikeId)))
        .getSingleOrNull();
    return row == null ? null : _toBike(row);
  }

  Future<List<Bike>> getBikes() async {
    final rows = await _db.select(_db.bikes).get();
    return rows.map(_toBike).toList();
  }

  /// バイクを作成する。引数の id・作成日時・更新日時は無視して採番し直す
  Future<Bike> createBike(Bike bike) async {
    final now = DateTime.now();
    final created =
        bike.copyWith(id: _uuid.v4(), createdAt: now, updatedAt: now);
    await _db.into(_db.bikes).insert(_toCompanion(created));
    return created;
  }

  /// バイクを更新する。作成日時は保存済みの値を残し、更新日時は現在時刻にする
  Future<Bike> updateBike(Bike bike) async {
    final updated = bike.copyWith(updatedAt: DateTime.now());
    await (_db.update(_db.bikes)..where((t) => t.id.equals(bike.id)))
        .write(_toCompanion(updated).copyWith(createdAt: const Value.absent()));
    return updated;
  }

  Future<void> deleteBike(String bikeId) async {
    await (_db.delete(_db.bikes)..where((t) => t.id.equals(bikeId))).go();
  }

  Future<void> updateMileage(String bikeId, double mileage) async {
    await (_db.update(_db.bikes)..where((t) => t.id.equals(bikeId))).write(
      BikesCompanion(
        currentMileage: Value(mileage),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Bike _toBike(BikeRow row) {
    return Bike(
      id: row.id,
      name: row.name,
      manufacturer: row.manufacturer,
      model: row.model,
      year: row.year,
      displacement: row.displacement,
      purchaseDate: row.purchaseDate,
      purchasePrice: row.purchasePrice,
      licensePlate: row.licensePlate,
      vin: row.vin,
      color: row.color,
      currentMileage: row.currentMileage,
      imageFileName: row.imageFileName,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  BikesCompanion _toCompanion(Bike bike) {
    return BikesCompanion(
      id: Value(bike.id),
      name: Value(bike.name),
      manufacturer: Value(bike.manufacturer),
      model: Value(bike.model),
      year: Value(bike.year),
      displacement: Value(bike.displacement),
      purchaseDate: Value(bike.purchaseDate),
      purchasePrice: Value(bike.purchasePrice),
      licensePlate: Value(bike.licensePlate),
      vin: Value(bike.vin),
      color: Value(bike.color),
      currentMileage: Value(bike.currentMileage),
      imageFileName: Value(bike.imageFileName),
      createdAt: Value(bike.createdAt),
      updatedAt: Value(bike.updatedAt),
    );
  }
}
