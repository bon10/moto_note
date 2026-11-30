import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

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

/// 端末内に保存するアプリのデータベース
@DriftDatabase(tables: [Bikes])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'motor_mentain'));

  @override
  int get schemaVersion => 1;
}
