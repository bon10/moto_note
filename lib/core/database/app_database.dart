import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import '../../models/maintenance_record.dart';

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
  IntColumn get currentMileage => integer().withDefault(const Constant(0))();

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
  IntColumn get mileage => integer().nullable()();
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
  TextColumn get recordId => text()
      .references(MaintenanceRecords, #id, onDelete: KeyAction.cascade)();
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
  IntColumn get mileage => integer()();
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

/// 端末内に保存するアプリのデータベース
@DriftDatabase(
  tables: [
    Bikes,
    MaintenanceCategories,
    MaintenanceRecords,
    MaintenanceComments,
    FuelRecords,
    MileageOverdues,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'moto_note'));

  /// 1: バイク / 2: メンテナンス記録を追加 / 3: 給油記録を追加 / 4: 走行距離が次回の目安距離を超えた日を追加
  @override
  int get schemaVersion => 4;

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
        b.insert(maintenanceCategories, defaults[i].copyWith(sortOrder: Value(i)));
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
