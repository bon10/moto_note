import '../../models/fuel_record.dart';
import '../../models/maintenance_record.dart';

/// 「記録」タブで表示する記録の種類
enum RecordFilter {
  all('すべて'),
  maintenance('メンテナンス'),
  fuel('給油');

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
  DateTime get date => record.date;
  @override
  DateTime get createdAt => record.createdAt;
  @override
  String get bikeId => record.bikeId;
}

/// メンテナンス記録と給油記録を、種類とバイクで絞り込んで日付の新しい順に並べる。
///
/// [bikeId] が null なら全バイクの記録を返す。日付が同じ記録は、後から保存した方を上にする。
/// 日付は日単位でしか持たないため、同じ日に給油とメンテナンスをした場合も入力した順の逆に並ぶ
List<RecordEntry> mergeRecords({
  required List<MaintenanceRecord> maintenance,
  required List<FuelRecord> fuel,
  RecordFilter filter = RecordFilter.all,
  String? bikeId,
}) {
  final entries = <RecordEntry>[
    if (filter != RecordFilter.fuel) ...maintenance.map(MaintenanceEntry.new),
    if (filter != RecordFilter.maintenance) ...fuel.map(FuelEntry.new),
  ].where((e) => bikeId == null || e.bikeId == bikeId).toList();

  entries.sort((a, b) {
    final byDate = b.date.compareTo(a.date);
    return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
  });
  return entries;
}
