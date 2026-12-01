/// ＋ ボタンから作れる記録の種類。
///
/// 並びは、直近の件数が同じときの表示順を兼ねる
enum RecordKind {
  rideLog,
  fuel,
  maintenance;

  String get label => switch (this) {
        RecordKind.rideLog => '移動ログ',
        RecordKind.fuel => '給油',
        RecordKind.maintenance => 'メンテナンス',
      };
}

/// ＋ ボタンのメニューに並べる順を、直近の件数が多い順に決める。
///
/// 季節ごとに手でモードを切り替えなくても、その時期によく付ける記録が
/// ＋ ボタンの近くに来るようにするため。件数が同じ種類は [RecordKind] の並び順にする
List<RecordKind> orderRecordKinds(Map<RecordKind, int> recentCounts) {
  final kinds = [...RecordKind.values];
  kinds.sort((a, b) {
    final byCount = (recentCounts[b] ?? 0).compareTo(recentCounts[a] ?? 0);
    return byCount != 0 ? byCount : a.index.compareTo(b.index);
  });
  return kinds;
}
