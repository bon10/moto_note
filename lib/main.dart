import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'core/services/image_store.dart';
import 'core/services/notification_service.dart';
import 'core/router/app_router.dart';
import 'features/app_lock/app_lock_gate.dart';
import 'features/ride_log/ride_recorder.dart';
import 'shared/themes/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // タイムゾーン初期化
  tz.initializeTimeZones();

  // 画像の保存先を確定（画面で画像を同期的に表示するため）
  await ImageStore.instance.initialize();

  // 通知サービス初期化
  await NotificationService.instance.initialize();

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );

  // 通知の許可は画面を出してから尋ねる。答えを待つと、その間アプリの画面が出ない
  unawaited(NotificationService.instance.requestPermissions());
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  StreamSubscription<String>? _notificationTaps;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // 移動ログの記録中なら位置の取得を続け、アプリが閉じている間にたまった位置を DB に移す
    final rideRecorder = ref.read(rideRecorderProvider);
    rideRecorder.restore();
    _lifecycle = AppLifecycleListener(onResume: rideRecorder.sync);

    // 通知をタップしたら、通知に入れておいた画面を今の画面の上に開く。戻るとタップ前の画面に戻れる
    final notifications = NotificationService.instance;
    _notificationTaps = notifications.tappedPayloads.listen(_openFromNotification);
    final launchPayload = notifications.takeLaunchPayload();
    if (launchPayload != null) {
      // ルーターが最初の画面を出し終えてから重ねる
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _openFromNotification(launchPayload));
    }
  }

  @override
  void dispose() {
    _notificationTaps?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _openFromNotification(String location) {
    ref.read(routerProvider).push(location);
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'MotoNote',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      // 画面遷移の外側で隠すことで、どの画面を開いていてもロックでき、解除するとその画面に戻れる
      builder: (context, child) => AppLockGate(child: child!),
    );
  }
}

