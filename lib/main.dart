import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'core/config/supabase_config.dart';
import 'core/services/notification_service.dart';
import 'core/router/app_router.dart';
import 'shared/themes/app_theme.dart';

/// 環境に応じた.envファイル名を取得
String _getEnvFileName() {
  // --dart-define=ENV=development のように指定可能
  const env = String.fromEnvironment('ENV', defaultValue: 'development');

  switch (env) {
    case 'production':
      return '.env.production';
    case 'development':
    default:
      return '.env.development';
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 環境変数を読み込み
  // デフォルトは.env、開発時は.env.development、本番は.env.production
  await dotenv.load(fileName: _getEnvFileName());

  // タイムゾーン初期化
  tz.initializeTimeZones();

  // Supabase初期化
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );

  // 通知サービス初期化
  await NotificationService.instance.initialize();

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'バイクメンテナンス管理',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}

