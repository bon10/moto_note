import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import '../../models/maintenance_record.dart';
import '../../models/ride_log.dart';

part 'app_database.g.dart';

/// バイク
@DataClassName('BikeRow')
class Bikes extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get manufacturer => text().nullable()();
  TextColumn get model => text()();
  IntColumn get year => integer().nullable()();
  IntColumn get displacement => integer().nullable()();
  DateTimeColumn get purchaseDate => dateTime().nullable()();
  IntColumn get purchasePrice => integer().nullable()();
  TextColumn get licensePlate => text().nullable()();
  TextColumn get vin => text().nullable()();
  TextColumn get color => text().nullable()();

  /// 現在の走行距離（km）。オドメーターが 100 m の位まで表示する車両があるため、小数で持つ
  RealColumn get currentMileage => real().withDefault(const Constant(0))();

  /// 画像のファイル名。フルパスを保存しないのは、iOS ではアプリ更新時に
  /// アプリのデータ領域のパスが変わるため（実体は ImageStore が解決する）
  TextColumn get imageFileName => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// メンテナンス項目
@DataClassName('MaintenanceCategoryRow')
class MaintenanceCategories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get intervalKm => integer().nullable()();
  IntColumn get intervalMonths => integer().nullable()();
  BoolColumn get isCustomPart => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// メンテナンス記録。バイクを削除すると記録も消える
@DataClassName('MaintenanceRecordRow')
class MaintenanceRecords extends Table {
  TextColumn get id => text()();
  TextColumn get bikeId =>
      text().references(Bikes, #id, onDelete: KeyAction.cascade)();
  TextColumn get categoryId => text().references(MaintenanceCategories, #id)();
  DateTimeColumn get date => dateTime()();
  RealColumn get mileage => real().nullable()();
  TextColumn get workType => textEnum<WorkType>()();
  TextColumn get shopName => text().nullable()();
  IntColumn get cost => integer().nullable()();
  TextColumn get partName => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// メンテナンス記録の感想。
/// 記録本体と分けているのは、バイクを譲渡するときに感想だけを除いて渡すため
@DataClassName('MaintenanceCommentRow')
class MaintenanceComments extends Table {
  TextColumn get recordId =>
      text().references(MaintenanceRecords, #id, onDelete: KeyAction.cascade)();
  TextColumn get body => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {recordId};
}

/// 給油記録。バイクを削除すると記録も消える
@DataClassName('FuelRecordRow')
class FuelRecords extends Table {
  TextColumn get id => text()();
  TextColumn get bikeId =>
      text().references(Bikes, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get date => dateTime()();

  /// 給油した時刻（その日の 0 時からの分）。スキーマ 9 以前に保存した記録では空
  IntColumn get minuteOfDay => integer().nullable()();

  /// 給油時のオドメーターの値（km）。オドメーターが 100 m の位まで表示する車両があるため、小数で持つ
  RealColumn get mileage => real()();

  /// 前回の満タンから走った距離（km）。満タンからの距離で入力した満タンの記録だけが持つ。
  /// トリップメーターが 100 m の位まで表示するため、小数で持つ
  RealColumn get tripDistance => real().nullable()();

  /// mileage が、満タンからの距離で入力したときに本アプリが入れた推定値か
  BoolColumn get isMileageEstimated =>
      boolean().withDefault(const Constant(false))();
  RealColumn get liters => real()();
  IntColumn get cost => integer().nullable()();
  BoolColumn get isFullTank => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 走行距離が次回の目安距離を超えた日。バイクと項目の組ごとに 1 行。
///
/// 超えたその日から数えて後日に通知するため、起点の日を残しておく。
/// 通知の予約は記録を保存するたびに作り直すので、日を残しておかないと起点が毎回ずれる
@DataClassName('MileageOverdueRow')
class MileageOverdues extends Table {
  TextColumn get bikeId =>
      text().references(Bikes, #id, onDelete: KeyAction.cascade)();
  TextColumn get categoryId => text()
      .references(MaintenanceCategories, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get since => dateTime()();

  /// 利用者がホームのお知らせで「確認した」を押したか。押すまでお知らせを出し続ける
  BoolColumn get acknowledged => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {bikeId, categoryId};
}

/// 移動ログ 1 回分。バイクを削除すると移動ログも消える
@DataClassName('RideLogRow')
class RideLogs extends Table {
  TextColumn get id => text()();
  TextColumn get bikeId =>
      text().references(Bikes, #id, onDelete: KeyAction.cascade)();
  TextColumn get status => textEnum<RideStatus>()();
  DateTimeColumn get startedAt => dateTime()();

  /// 走り出したと判定した日時。判定するまでは null
  DateTimeColumn get departedAt => dateTime().nullable()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  RealColumn get distanceMeters => real().withDefault(const Constant(0))();

  /// 保存したときにバイクの走行距離へ足した距離（km）。移動ログを消したときに引くために持つ
  RealColumn get addedKm => real().nullable()();

  /// 保存した時点のバイクの走行距離（km）
  RealColumn get mileageAtEnd => real().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 移動ログの位置。移動ログを削除すると消える
@DataClassName('RidePointRow')
@TableIndex(name: 'ride_points_ride_log_id', columns: {#rideLogId})
class RidePoints extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get rideLogId =>
      text().references(RideLogs, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get recordedAt => dateTime()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  RealColumn get accuracy => real()();

  /// 記録が途切れたあとの最初の点か。直前の点からは直線で結んで距離に足す
  BoolColumn get afterGap => boolean().withDefault(const Constant(false))();
}

/// 移動ログの中の停車。移動ログを削除すると消える
@DataClassName('RideStopRow')
class RideStops extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get rideLogId =>
      text().references(RideLogs, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();

  /// 利用者がその停車に付けたメモ（立ち寄った店の名前など）。付けていなければ空文字
  TextColumn get memo => text().withDefault(const Constant(''))();
}

/// 移動ログの区間に付けた感想。
/// 経路と分けているのは、メンテナンス記録の感想と同じく、データを渡すときに感想だけを除けるようにするため
@DataClassName('RideSegmentCommentRow')
class RideSegmentComments extends Table {
  TextColumn get id => text()();
  TextColumn get rideLogId =>
      text().references(RideLogs, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get startAt => dateTime()();
  DateTimeColumn get endAt => dateTime()();
  TextColumn get body => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 端末内に保存するアプリのデータベース
@DriftDatabase(
  tables: [
    Bikes,
    MaintenanceCategories,
    MaintenanceRecords,
    MaintenanceComments,
    FuelRecords,
    MileageOverdues,
    RideLogs,
    RidePoints,
    RideStops,
    RideSegmentComments,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'moto_note'));

  /// 1: バイク / 2: メンテナンス記録を追加 / 3: 給油記録を追加 / 4: 走行距離が次回の目安距離を超えた日を追加 /
  /// 5: 移動ログを追加 / 6: 移動ログに走り出した日時を追加 / 7: 停車にメモを追加 /
  /// 8: 給油記録に満タンからの距離と、走行距離が推定値かどうかを追加 /
  /// 10: 給油記録に時刻を追加
  @override
  int get schemaVersion => 10;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _insertDefaultCategories();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(maintenanceCategories);
            await m.createTable(maintenanceRecords);
            await m.createTable(maintenanceComments);
            await _insertDefaultCategories();
          }
          if (from < 3) {
            await m.createTable(fuelRecords);
          }
          if (from < 4) {
            await m.createTable(mileageOverdues);
          }
          if (from < 5) {
            await m.createTable(rideLogs);
            await m.createTable(ridePoints);
            await m.createIndex(ridePointsRideLogId);
            await m.createTable(rideStops);
            await m.createTable(rideSegmentComments);
          }
          if (from >= 5 && from < 6) {
            await m.addColumn(rideLogs, rideLogs.departedAt);
          }
          // 4 以前から上げるときは、上の createTable が今の定義（メモの列を含む）で表を作る
          if (from >= 5 && from < 7) {
            await m.addColumn(rideStops, rideStops.memo);
          }
          // 2 以前から上げるときは、上の createTable が今の定義（下の 2 列を含む）で表を作る
          if (from >= 3 && from < 8) {
            await m.addColumn(fuelRecords, fuelRecords.tripDistance);
            await m.addColumn(fuelRecords, fuelRecords.isMileageEstimated);
          }
          // 下の alterTable は今の定義の列を古い表から写すので、時刻の列はその前に足しておく。
          // 2 以前から上げるときは、上の createTable が今の定義（時刻の列を含む）で表を作る
          if (from >= 3 && from < 10) {
            await m.addColumn(fuelRecords, fuelRecords.minuteOfDay);
          }
          // スキーマ 3〜8 は mileage を、スキーマ 8 は trip_distance も整数の列で持つ。
          // 100 m の位まで保存できるように、今の定義（小数の列）で表を作り直して行を移す。
          // 2 以前から上げるときは、上の createTable が小数の列で作る
          if (from >= 3 && from < 9) {
            await m.alterTable(TableMigration(fuelRecords));
          }
          // 同じ理由で、スキーマ 8 以前が整数の列で持つ走行距離の列を小数の列にする：
          // bikes.current_mileage、maintenance_records.mileage、
          // ride_logs.added_km と mileage_at_end。
          // 表がまだ無い版から上げるときは、上の createTable が小数の列で作る
          if (from < 9) {
            await m.alterTable(TableMigration(bikes));
          }
          if (from >= 2 && from < 9) {
            await m.alterTable(TableMigration(maintenanceRecords));
          }
          if (from >= 5 && from < 9) {
            await m.alterTable(TableMigration(rideLogs));
          }
        },
        // SQLite は外部キー制約が既定で無効。バイク削除時に記録も消すために有効にする
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// 初期のメンテナンス項目。間隔は一般的な目安として置いた初期値で、
  /// 車種ごとの推奨値ではない。ユーザーが設定画面で変更する前提
  Future<void> _insertDefaultCategories() async {
    final defaults = <MaintenanceCategoriesCompanion>[
      _category('default-oil', 'オイル交換', km: 3000, months: 6),
      _category('default-oil-filter', 'オイルフィルター交換', km: 6000, months: 12),
      _category('default-tire', 'タイヤ交換', km: 15000, months: 36),
      _category('default-chain', 'チェーン清掃・注油', km: 500, months: 1),
      _category('default-brake-pad', 'ブレーキパッド交換', km: 10000),
      _category('default-brake-fluid', 'ブレーキフルード交換', months: 24),
      _category('default-coolant', '冷却水交換', months: 24),
      _category('default-battery', 'バッテリー交換', months: 36),
      _category('default-air-filter', 'エアクリーナー清掃・交換', km: 6000),
      _category('default-spark-plug', 'プラグ交換', km: 10000),
      _category('default-inspection', '車検・点検', months: 24),
      _category('default-custom', 'カスタム', isCustomPart: true),
      _category('default-other', 'その他'),
    ];
    await batch((b) {
      for (var i = 0; i < defaults.length; i++) {
        b.insert(
            maintenanceCategories, defaults[i].copyWith(sortOrder: Value(i)));
      }
    });
  }

  MaintenanceCategoriesCompanion _category(
    String id,
    String name, {
    int? km,
    int? months,
    bool isCustomPart = false,
  }) {
    return MaintenanceCategoriesCompanion.insert(
      id: id,
      name: name,
      intervalKm: Value(km),
      intervalMonths: Value(months),
      isCustomPart: Value(isCustomPart),
    );
  }
}
