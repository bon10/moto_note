import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/database_provider.dart';
import '../../../models/maintenance_category.dart';
import '../../../models/maintenance_record.dart';
import '../../bikes/providers/bike_provider.dart';
import '../reminder.dart';

final maintenanceRepositoryProvider = Provider<MaintenanceRepository>((ref) {
  return MaintenanceRepository(ref.watch(appDatabaseProvider));
});

/// メンテナンス項目の一覧（並び順どおり）
final maintenanceCategoriesProvider =
    StreamProvider<List<MaintenanceCategory>>((ref) {
  return ref.watch(maintenanceRepositoryProvider).watchCategories();
});

/// メンテナンス記録の一覧（新しい順）。bikeId が null なら全バイク分
final maintenanceRecordsProvider =
    StreamProvider.family<List<MaintenanceRecord>, String?>((ref, bikeId) {
  return ref.watch(maintenanceRepositoryProvider).watchRecords(bikeId: bikeId);
});

final maintenanceRecordProvider =
    StreamProvider.family<MaintenanceRecord?, String>((ref, recordId) {
  return ref.watch(maintenanceRepositoryProvider).watchRecord(recordId);
});

/// バイクごとの次回メンテナンス時期
final maintenanceRemindersProvider =
    Provider.family<AsyncValue<List<MaintenanceReminder>>, String>(
        (ref, bikeId) {
  final bike = ref.watch(bikeProvider(bikeId));
  final categories = ref.watch(maintenanceCategoriesProvider);
  final records = ref.watch(maintenanceRecordsProvider(bikeId));

  if (bike.hasError) return AsyncValue.error(bike.error!, bike.stackTrace!);
  if (categories.hasError) {
    return AsyncValue.error(categories.error!, categories.stackTrace!);
  }
  if (records.hasError) {
    return AsyncValue.error(records.error!, records.stackTrace!);
  }
  if (!bike.hasValue || !categories.hasValue || !records.hasValue) {
    return const AsyncValue.loading();
  }
  final bikeValue = bike.value;
  if (bikeValue == null) return const AsyncValue.data([]);

  return AsyncValue.data(computeReminders(
    bike: bikeValue,
    categories: categories.value!,
    records: records.value!,
    now: DateTime.now(),
  ));
});

/// 走行距離が次回の目安距離を超え、まだ「確認した」を押していない項目
final unacknowledgedMileageOverduesProvider =
    StreamProvider<List<MileageOverdueNotice>>((ref) {
  return ref.watch(maintenanceRepositoryProvider).watchUnacknowledgedMileageOverdues();
});

/// ホームに出すお知らせ 1 件分
class MileageOverdueNotice {
  final String bikeId;
  final String categoryId;
  final String bikeName;
  final String categoryName;

  const MileageOverdueNotice({
    required this.bikeId,
    required this.categoryId,
    required this.bikeName,
    required this.categoryName,
  });
}

/// 使用中のメンテナンス項目を削除しようとしたときのエラー
class CategoryInUseException implements Exception {
  final int recordCount;
  CategoryInUseException(this.recordCount);

  @override
  String toString() => 'この項目の記録が $recordCount 件あるため削除できません';
}

/// 端末内 DB に対してメンテナンス記録と項目を読み書きするリポジトリ
class MaintenanceRepository {
  final AppDatabase _db;
  final _uuid = const Uuid();

  MaintenanceRepository(this._db);

  // ---- 項目 ----

  Stream<List<MaintenanceCategory>> watchCategories() {
    return _categoriesQuery().watch().map((rows) => rows.map(_toCategory).toList());
  }

  Future<List<MaintenanceCategory>> getCategories() async {
    final rows = await _categoriesQuery().get();
    return rows.map(_toCategory).toList();
  }

  SimpleSelectStatement<$MaintenanceCategoriesTable, MaintenanceCategoryRow>
      _categoriesQuery() {
    return _db.select(_db.maintenanceCategories)
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
  }

  /// 項目を追加する。並び順は末尾
  Future<MaintenanceCategory> addCategory({
    required String name,
    int? intervalKm,
    int? intervalMonths,
  }) async {
    final maxOrder = _db.maintenanceCategories.sortOrder.max();
    final current = await (_db.selectOnly(_db.maintenanceCategories)
          ..addColumns([maxOrder]))
        .map((r) => r.read(maxOrder))
        .getSingle();
    final category = MaintenanceCategory(
      id: _uuid.v4(),
      name: name,
      intervalKm: intervalKm,
      intervalMonths: intervalMonths,
      sortOrder: (current ?? -1) + 1,
    );
    await _db.into(_db.maintenanceCategories).insert(
          MaintenanceCategoriesCompanion.insert(
            id: category.id,
            name: category.name,
            intervalKm: Value(category.intervalKm),
            intervalMonths: Value(category.intervalMonths),
            sortOrder: Value(category.sortOrder),
          ),
        );
    return category;
  }

  /// 項目の名前と間隔を更新する（カスタム項目かどうかと並び順は変えない）
  Future<void> updateCategory(MaintenanceCategory category) async {
    await (_db.update(_db.maintenanceCategories)
          ..where((t) => t.id.equals(category.id)))
        .write(MaintenanceCategoriesCompanion(
      name: Value(category.name),
      intervalKm: Value(category.intervalKm),
      intervalMonths: Value(category.intervalMonths),
    ));
  }

  /// 項目を削除する。記録が残っている項目は削除せず [CategoryInUseException] を投げる
  /// （記録の項目が分からなくなるのを防ぐため）
  Future<void> deleteCategory(String categoryId) async {
    final count = _db.maintenanceRecords.id.count();
    final used = await (_db.selectOnly(_db.maintenanceRecords)
          ..addColumns([count])
          ..where(_db.maintenanceRecords.categoryId.equals(categoryId)))
        .map((r) => r.read(count) ?? 0)
        .getSingle();
    if (used > 0) throw CategoryInUseException(used);

    await (_db.delete(_db.maintenanceCategories)
          ..where((t) => t.id.equals(categoryId)))
        .go();
  }

  // ---- 記録 ----

  Stream<List<MaintenanceRecord>> watchRecords({String? bikeId}) {
    return _recordsQuery(bikeId: bikeId).watch().map(_toRecords);
  }

  Future<List<MaintenanceRecord>> getRecords({String? bikeId}) async {
    return _toRecords(await _recordsQuery(bikeId: bikeId).get());
  }

  Stream<MaintenanceRecord?> watchRecord(String recordId) {
    final query = _recordsQuery()
      ..where(_db.maintenanceRecords.id.equals(recordId));
    return query.watch().map((rows) {
      final records = _toRecords(rows);
      return records.isEmpty ? null : records.first;
    });
  }

  JoinedSelectStatement<HasResultSet, dynamic> _recordsQuery({String? bikeId}) {
    final r = _db.maintenanceRecords;
    final c = _db.maintenanceComments;
    final query = _db.select(r).join([
      leftOuterJoin(c, c.recordId.equalsExp(r.id)),
    ]);
    if (bikeId != null) query.where(r.bikeId.equals(bikeId));
    query.orderBy([OrderingTerm.desc(r.date), OrderingTerm.desc(r.mileage)]);
    return query;
  }

  /// 記録を保存する（id が空なら新規作成）。
  ///
  /// 記録の走行距離がバイクの現在の走行距離より大きい場合は、バイクの走行距離も
  /// その値に更新する。記録を付けるたびにバイク側の走行距離を別途更新しなくて済むようにするため。
  Future<MaintenanceRecord> saveRecord(MaintenanceRecord record) async {
    final now = DateTime.now();
    final isNew = record.id.isEmpty;
    final saved = MaintenanceRecord(
      id: isNew ? _uuid.v4() : record.id,
      bikeId: record.bikeId,
      categoryId: record.categoryId,
      date: DateTime(record.date.year, record.date.month, record.date.day),
      mileage: record.mileage,
      workType: record.workType,
      shopName: record.workType == WorkType.shop ? record.shopName : null,
      cost: record.cost,
      partName: record.partName,
      comment: record.comment,
      createdAt: isNew ? now : record.createdAt,
      updatedAt: now,
    );

    await _db.transaction(() async {
      final companion = MaintenanceRecordsCompanion(
        id: Value(saved.id),
        bikeId: Value(saved.bikeId),
        categoryId: Value(saved.categoryId),
        date: Value(saved.date),
        mileage: Value(saved.mileage),
        workType: Value(saved.workType),
        shopName: Value(saved.shopName),
        cost: Value(saved.cost),
        partName: Value(saved.partName),
        createdAt: Value(saved.createdAt),
        updatedAt: Value(saved.updatedAt),
      );
      if (isNew) {
        await _db.into(_db.maintenanceRecords).insert(companion);
      } else {
        await (_db.update(_db.maintenanceRecords)
              ..where((t) => t.id.equals(saved.id)))
            .write(companion.copyWith(createdAt: const Value.absent()));
      }

      final comment = saved.comment?.trim();
      if (comment == null || comment.isEmpty) {
        await (_db.delete(_db.maintenanceComments)
              ..where((t) => t.recordId.equals(saved.id)))
            .go();
      } else {
        await _db.into(_db.maintenanceComments).insertOnConflictUpdate(
              MaintenanceCommentsCompanion.insert(
                recordId: saved.id,
                body: comment,
                updatedAt: now,
              ),
            );
      }

      final mileage = saved.mileage;
      if (mileage != null) {
        await (_db.update(_db.bikes)
              ..where((t) =>
                  t.id.equals(saved.bikeId) &
                  t.currentMileage.isSmallerThanValue(mileage)))
            .write(BikesCompanion(
          currentMileage: Value(mileage),
          updatedAt: Value(now),
        ));
      }
    });
    return saved;
  }

  // ---- 走行距離が次回の目安距離を超えた日 ----

  /// バイク 1 台分。項目 ID → 超えた日
  Future<Map<String, DateTime>> getMileageOverdues(String bikeId) async {
    final t = _db.mileageOverdues;
    final rows = await (_db.select(t)..where((r) => r.bikeId.equals(bikeId))).get();
    return {for (final r in rows) r.categoryId: r.since};
  }

  Future<void> setMileageOverdue(String bikeId, String categoryId, DateTime since) {
    return _db.into(_db.mileageOverdues).insertOnConflictUpdate(
          MileageOverduesCompanion.insert(
            bikeId: bikeId,
            categoryId: categoryId,
            since: since,
          ),
        );
  }

  /// まだ「確認した」を押していない項目。バイク名・項目名の順に並べる
  Stream<List<MileageOverdueNotice>> watchUnacknowledgedMileageOverdues() {
    final o = _db.mileageOverdues;
    final b = _db.bikes;
    final c = _db.maintenanceCategories;
    final query = _db.select(o).join([
      innerJoin(b, b.id.equalsExp(o.bikeId)),
      innerJoin(c, c.id.equalsExp(o.categoryId)),
    ])
      ..where(o.acknowledged.equals(false))
      ..orderBy([OrderingTerm.asc(b.name), OrderingTerm.asc(c.sortOrder)]);
    return query.watch().map((rows) => [
          for (final row in rows)
            MileageOverdueNotice(
              bikeId: row.readTable(o).bikeId,
              categoryId: row.readTable(o).categoryId,
              bikeName: row.readTable(b).name,
              categoryName: row.readTable(c).name,
            ),
        ]);
  }

  /// 指定した項目の「確認した」を記録する
  Future<void> acknowledgeMileageOverdues(Iterable<MileageOverdueNotice> notices) async {
    final o = _db.mileageOverdues;
    await _db.transaction(() async {
      for (final n in notices) {
        await (_db.update(o)
              ..where((r) => r.bikeId.equals(n.bikeId) & r.categoryId.equals(n.categoryId)))
            .write(const MileageOverduesCompanion(acknowledged: Value(true)));
      }
    });
  }

  Future<void> clearMileageOverdue(String bikeId, String categoryId) {
    final t = _db.mileageOverdues;
    return (_db.delete(t)
          ..where((r) => r.bikeId.equals(bikeId) & r.categoryId.equals(categoryId)))
        .go();
  }

  Future<void> deleteRecord(String recordId) async {
    await (_db.delete(_db.maintenanceRecords)
          ..where((t) => t.id.equals(recordId)))
        .go();
  }

  MaintenanceCategory _toCategory(MaintenanceCategoryRow row) {
    return MaintenanceCategory(
      id: row.id,
      name: row.name,
      intervalKm: row.intervalKm,
      intervalMonths: row.intervalMonths,
      isCustomPart: row.isCustomPart,
      sortOrder: row.sortOrder,
    );
  }

  List<MaintenanceRecord> _toRecords(List<TypedResult> rows) {
    return rows.map((row) {
      final r = row.readTable(_db.maintenanceRecords);
      final c = row.readTableOrNull(_db.maintenanceComments);
      return MaintenanceRecord(
        id: r.id,
        bikeId: r.bikeId,
        categoryId: r.categoryId,
        date: r.date,
        mileage: r.mileage,
        workType: r.workType,
        shopName: r.shopName,
        cost: r.cost,
        partName: r.partName,
        comment: c?.body,
        createdAt: r.createdAt,
        updatedAt: r.updatedAt,
      );
    }).toList();
  }
}
