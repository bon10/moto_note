import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';

/// アプリ全体で 1 つだけ開く端末内 DB
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
