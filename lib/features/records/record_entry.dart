import '../../models/fuel_record.dart';
import '../../models/maintenance_record.dart';
import '../../models/ride_log.dart';

/// 「記録」タブで表示する記録の種類
enum RecordFilter {
  all('すべて'),
  maintenance('メンテナンス'),
  fuel('給油'),
  rideLog('移動ログ');

  final String label;
  const RecordFilter(this.label);
}

/// 「記録」タブの一覧の 1 行。種類の違う記録を 1 つの一覧に並べるためにまとめる
sealed class RecordEntry {
  DateTime get date;
  DateTime get createdAt;
  String get bikeId;
}

class MaintenanceEntry extends RecordEntry {
  final MaintenanceRecord record;
  MaintenanceEntry(this.record);

  @override
  DateTime get date => record.date;
  @override
  DateTime get createdAt => record.createdAt;
  @override
  String get bikeId => record.bikeId;
}

class FuelEntry extends RecordEntry {
  final FuelRecord record;
  FuelEntry(this.record);

  @override
  DateTime get date => record.dateTime;
  @override
  DateTime get createdAt => record.createdAt;
  @override
  String get bikeId => record.bikeId;
}

class RideLogEntry extends RecordEntry {
  final RideLog ride;
  RideLogEntry(this.ride);

  @override
  DateTime get date => ride.startedAt;
  @override
  DateTime get createdAt => ride.createdAt;
  @override
  String get bikeId => ride.bikeId;
}

/// メンテナンス記録・給油記録・移動ログを、種類とバイクで絞り込んで日付の新しい順に並べる。
///
/// [bikeId] が null なら全バイクの記録を返す。日付が同じ記録は、後から保存した方を上にする。
/// 給油の記録は給油した日時で、移動ログは始めた日時で並べる。
/// メンテナンスの記録と、時刻が無い給油の記録は、日付を日単位でしか持たずその日の 0 時として並べるため、
/// 同じ日の時刻がある給油の記録と移動ログより下に来る
List<RecordEntry> mergeRecords({
  required List<MaintenanceRecord> maintenance,
  required List<FuelRecord> fuel,
  List<RideLog> rides = const [],
  RecordFilter filter = RecordFilter.all,
  String? bikeId,
}) {
  final entries = <RecordEntry>[
    if (filter == RecordFilter.all || filter == RecordFilter.maintenance)
      ...maintenance.map(MaintenanceEntry.new),
    if (filter == RecordFilter.all || filter == RecordFilter.fuel)
      ...fuel.map(FuelEntry.new),
    if (filter == RecordFilter.all || filter == RecordFilter.rideLog)
      ...rides.map(RideLogEntry.new),
  ].where((e) => bikeId == null || e.bikeId == bikeId).toList();

  entries.sort((a, b) {
    final byDate = b.date.compareTo(a.date);
    return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
  });
  return entries;
}

/// 移動ログを走った日に、同じバイクで付けたメンテナンス記録と給油記録を、日付の古い順に返す。
///
/// メンテナンスの記録と、時刻を入力できるようになる前に保存した給油の記録は、日付しか持たず
/// 時刻が無いため、走っていた時間の中で付けたかは見分けられない。
/// そのため走った日（日をまたいだときはその間の全部の日）で見分ける。
/// 家に帰ってから入力しても、日付を走った日にしていれば出る。
/// 同じ日に移動ログが何本もあると、どの移動ログにも同じ記録が出る
List<RecordEntry> recordsOnRideDays({
  required RideLog ride,
  required List<MaintenanceRecord> maintenance,
  required List<FuelRecord> fuel,
}) {
  DateTime day(DateTime t) => DateTime(t.year, t.month, t.day);
  final first = day(ride.startedAt);
  final last = day(ride.endedAt ?? ride.startedAt);
  bool onRideDays(DateTime date) {
    final d = day(date);
    return !d.isBefore(first) && !d.isAfter(last);
  }

  return mergeRecords(maintenance: maintenance, fuel: fuel, bikeId: ride.bikeId)
      .where((e) => onRideDays(e.date))
      .toList()
      .reversed
      .toList();
}
