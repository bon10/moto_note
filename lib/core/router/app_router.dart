import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/bikes/providers/bike_provider.dart';
import '../../features/bikes/screens/bike_list_screen.dart';
import '../../features/bikes/screens/bike_detail_screen.dart';
import '../../features/bikes/screens/bike_form_screen.dart';
import '../../features/fuel/screens/fuel_economy_screen.dart';
import '../../features/fuel/screens/fuel_form_screen.dart';
import '../../features/maintenance/screens/maintenance_list_screen.dart';
import '../../features/maintenance/screens/maintenance_detail_screen.dart';
import '../../features/maintenance/screens/maintenance_form_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/records/screens/record_list_screen.dart';
import '../../features/ride_log/screens/ride_comment_screen.dart';
import '../../features/ride_log/screens/ride_detail_screen.dart';
import '../../features/ride_log/screens/ride_start_screen.dart';
import '../../features/shell/app_shell.dart';
import '../../features/statistics/screens/statistics_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/settings/screens/notification_settings_screen.dart';
import '../../features/settings/screens/category_management_screen.dart';
import '../../features/settings/screens/account_settings_screen.dart';

/// バイクが 0 件でも開ける画面。バイクの登録の入口と登録フォーム
const _onboardingLocations = {'/welcome', '/bikes/new'};

/// アプリ全体のルーティング設定を提供するプロバイダー
final routerProvider = Provider<GoRouter>((ref) {
  // 下部メニューの外側の Navigator。タブから開く画面をここに積み、
  // 下部メニューと ＋ ボタンの上に重ねて表示する
  final rootNavigatorKey = GlobalKey<NavigatorState>();

  // バイクの件数。読み込み中は null
  final bikeCount = ValueNotifier<int?>(null);
  ref.listen(
    bikeListProvider,
    (_, next) => bikeCount.value = next.valueOrNull?.length,
    fireImmediately: true,
  );
  ref.onDispose(bikeCount.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    refreshListenable: bikeCount,
    // バイクが 0 件なら、ほかの画面より先にバイクの登録の入口を出す。
    // 使っている途中で最後の 1 台を削除したときも、件数の変化でここが呼ばれて移る
    redirect: (context, state) {
      final count = bikeCount.value;
      if (count == null) return null;
      final location = state.matchedLocation;
      if (count == 0 && !_onboardingLocations.contains(location)) {
        return '/welcome';
      }
      if (count > 0 && location == '/welcome') return '/';
      return null;
    },
    routes: [
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/welcome',
        builder: (context, state) => const OnboardingScreen(),
      ),

      // 下部メニューのタブ。並びは AppTab と同じ
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const BikeListScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/records',
              builder: (context, state) => const RecordListScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/statistics',
              builder: (context, state) => const StatisticsScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsScreen(),
            ),
          ]),
        ],
      ),

      // 以下はタブから開く画面。下部メニューは表示しない

      // バイク関連（go_router は上から順に照合するため、/bikes/new を
      // /bikes/:bikeId より先に置く。逆だと "new" がバイク ID として扱われる）
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/bikes/new',
        builder: (context, state) => const BikeFormScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/bikes/:bikeId',
        builder: (context, state) {
          final bikeId = state.pathParameters['bikeId']!;
          return BikeDetailScreen(bikeId: bikeId);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/bikes/:bikeId/edit',
        builder: (context, state) {
          final bikeId = state.pathParameters['bikeId']!;
          return BikeFormScreen(bikeId: bikeId);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/bikes/:bikeId/maintenance',
        builder: (context, state) => MaintenanceListScreen(
          bikeId: state.pathParameters['bikeId'],
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/bikes/:bikeId/fuel',
        builder: (context, state) =>
            FuelEconomyScreen(bikeId: state.pathParameters['bikeId']!),
      ),

      // メンテナンス記録関連（/maintenance/new を先に置く理由はバイク関連と同じ）
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/maintenance/new',
        builder: (context, state) {
          final bikeId = state.uri.queryParameters['bikeId'];
          return MaintenanceFormScreen(bikeId: bikeId);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/maintenance/:recordId',
        builder: (context, state) {
          final recordId = state.pathParameters['recordId']!;
          return MaintenanceDetailScreen(recordId: recordId);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/maintenance/:recordId/edit',
        builder: (context, state) {
          final recordId = state.pathParameters['recordId']!;
          return MaintenanceFormScreen(recordId: recordId);
        },
      ),

      // 給油記録（/fuel/new を先に置く理由はバイク関連と同じ）
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/fuel/new',
        builder: (context, state) =>
            FuelFormScreen(bikeId: state.uri.queryParameters['bikeId']),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/fuel/:recordId/edit',
        builder: (context, state) =>
            FuelFormScreen(recordId: state.pathParameters['recordId']!),
      ),

      // 移動ログ（/rides/new と /rides/:rideId/comments/new を先に置く理由はバイク関連と同じ）
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/rides/new',
        builder: (context, state) =>
            RideStartScreen(bikeId: state.uri.queryParameters['bikeId']),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/rides/:rideId',
        builder: (context, state) =>
            RideDetailScreen(rideId: state.pathParameters['rideId']!),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/rides/:rideId/comments/new',
        builder: (context, state) =>
            RideCommentScreen(rideId: state.pathParameters['rideId']!),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/rides/:rideId/comments/:commentId',
        builder: (context, state) => RideCommentScreen(
          rideId: state.pathParameters['rideId']!,
          commentId: state.pathParameters['commentId'],
        ),
      ),

      // 設定
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/settings/notifications',
        builder: (context, state) => const NotificationSettingsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/settings/categories',
        builder: (context, state) => const CategoryManagementScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/settings/account',
        builder: (context, state) => const AccountSettingsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('エラー')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('ページが見つかりません: ${state.matchedLocation}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('ホームに戻る'),
            ),
          ],
        ),
      ),
    ),
  );
});
