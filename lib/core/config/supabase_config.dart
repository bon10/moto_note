import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Supabase設定クラス
///
/// .envファイルからSupabaseのURL/APIキーを読み込みます。
/// - 開発環境: .env.development（ローカルSupabase）
/// - 本番環境: .env.production（Supabase Cloud）
class SupabaseConfig {
  /// Supabase API URL
  static String get url => dotenv.env['SUPABASE_URL'] ?? '';

  /// Supabase Anon Key（公開用APIキー）
  static String get anonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  /// ローカル開発環境かどうかを判定
  static bool get isLocal =>
      url.contains('127.0.0.1') || url.contains('localhost');
}
