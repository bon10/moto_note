import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/app_database.dart';
import '../../core/providers/database_provider.dart';
import 'record_kind.dart';

final recordUsageRepositoryProvider = Provider<RecordUsageRepository>((ref) {
  return RecordUsageRepository(ref.watch(appDatabaseProvider));
});

/// ＋ ボタンのメニューを開くときに使う、記録の付け方の傾向
class RecordUsage {
  /// 直近 [RecordUsageRepository.recentDays] 日に保存した件数
  final Map<RecordKind, int> recentCounts;

  /// 入力画面で最初から選んでおくバイク。バイクが無ければ null
  final String? defaultBikeId;

  const RecordUsage({required this.recentCounts, required this.defaultBikeId});
}

/// 端末内 DB から、記録の種類ごとの件数と直前に記録したバイクを調べる
class RecordUsageRepository {
  final AppDatabase _db;

  RecordUsageRepository(this._db);

  /// 件数を数える期間。季節の変わり目に並び順が追いつく程度の長さにする
  static const recentDays = 30;

  /// [mainBikeId] にはメインのバイクを渡す。そのバイクがあれば、入力画面ではそれを選ぶ
  Future<RecordUsage> load({DateTime? now, String? mainBikeId}) async {
    final since =
        (now ?? DateTime.now()).subtract(const Duration(days: recentDays));

    final maintenanceCount = _db.maintenanceRecords.id.count();
    final maintenance = await (_db.selectOnly(_db.maintenanceRecords)
          ..addColumns([maintenanceCount])
          ..where(_db.maintenanceRecords.createdAt.isBiggerOrEqualValue(since)))
        .map((row) => row.read(maintenanceCount) ?? 0)
        .getSingle();

    final fuelCount = _db.fuelRecords.id.count();
    final fuel = await (_db.selectOnly(_db.fuelRecords)
          ..addColumns([fuelCount])
          ..where(_db.fuelRecords.createdAt.isBiggerOrEqualValue(since)))
        .map((row) => row.read(fuelCount) ?? 0)
        .getSingle();

    return RecordUsage(
      recentCounts: {
        RecordKind.maintenance: maintenance,
        RecordKind.fuel: fuel,
        // 移動ログは未実装
        RecordKind.rideLog: 0,
      },
      defaultBikeId: await _defaultBikeId(mainBikeId),
    );
  }

  /// 入力画面で最初から選んでおくバイク。次の順に決める。
  ///
  /// 1. メインのバイク（設定していて、削除されていない場合）
  /// 2. 直前に記録したバイク
  /// 3. 記録が 1 件も無ければ、最後に登録したバイク
  Future<String?> _defaultBikeId(String? mainBikeId) async {
    if (mainBikeId != null) {
      final mainBike = await (_db.select(_db.bikes)
            ..where((t) => t.id.equals(mainBikeId)))
          .getSingleOrNull();
      if (mainBike != null) return mainBike.id;
    }

    final lastMaintenance = await (_db.select(_db.maintenanceRecords)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(1))
        .getSingleOrNull();
    final lastFuel = await (_db.select(_db.fuelRecords)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(1))
        .getSingleOrNull();

    if (lastMaintenance != null || lastFuel != null) {
      if (lastFuel == null) return lastMaintenance!.bikeId;
      if (lastMaintenance == null) return lastFuel.bikeId;
      return lastFuel.createdAt.isAfter(lastMaintenance.createdAt)
          ? lastFuel.bikeId
          : lastMaintenance.bikeId;
    }

    final lastBike = await (_db.select(_db.bikes)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(1))
        .getSingleOrNull();
    return lastBike?.id;
  }
}
