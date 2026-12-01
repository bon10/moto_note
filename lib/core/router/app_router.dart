import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/bikes/screens/bike_list_screen.dart';
import '../../features/bikes/screens/bike_detail_screen.dart';
import '../../features/bikes/screens/bike_form_screen.dart';
import '../../features/fuel/screens/fuel_economy_screen.dart';
import '../../features/fuel/screens/fuel_form_screen.dart';
import '../../features/maintenance/screens/maintenance_list_screen.dart';
import '../../features/maintenance/screens/maintenance_detail_screen.dart';
import '../../features/maintenance/screens/maintenance_form_screen.dart';
import '../../features/statistics/screens/statistics_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/settings/screens/notification_settings_screen.dart';
import '../../features/settings/screens/category_management_screen.dart';
import '../../features/settings/screens/account_settings_screen.dart';

/// アプリ全体のルーティング設定を提供するプロバイダー
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      // メインナビゲーション（BottomNavigationBar）
      GoRoute(
        path: '/',
        builder: (context, state) => const BikeListScreen(),
      ),

      // バイク関連（go_router は上から順に照合するため、/bikes/new を
      // /bikes/:bikeId より先に置く。逆だと "new" がバイク ID として扱われる）
      GoRoute(
        path: '/bikes/new',
        builder: (context, state) => const BikeFormScreen(),
      ),
      GoRoute(
        path: '/bikes/:bikeId',
        builder: (context, state) {
          final bikeId = state.pathParameters['bikeId']!;
          return BikeDetailScreen(bikeId: bikeId);
        },
      ),
      GoRoute(
        path: '/bikes/:bikeId/edit',
        builder: (context, state) {
          final bikeId = state.pathParameters['bikeId']!;
          return BikeFormScreen(bikeId: bikeId);
        },
      ),

      // メンテナンス記録関連（/maintenance/new を先に置く理由はバイク関連と同じ）
      GoRoute(
        path: '/maintenance',
        builder: (context, state) => MaintenanceListScreen(
          bikeId: state.uri.queryParameters['bikeId'],
        ),
      ),
      GoRoute(
        path: '/maintenance/new',
        builder: (context, state) {
          final bikeId = state.uri.queryParameters['bikeId'];
          return MaintenanceFormScreen(bikeId: bikeId);
        },
      ),
      GoRoute(
        path: '/maintenance/:recordId',
        builder: (context, state) {
          final recordId = state.pathParameters['recordId']!;
          return MaintenanceDetailScreen(recordId: recordId);
        },
      ),
      GoRoute(
        path: '/maintenance/:recordId/edit',
        builder: (context, state) {
          final recordId = state.pathParameters['recordId']!;
          return MaintenanceFormScreen(recordId: recordId);
        },
      ),

      GoRoute(
        path: '/bikes/:bikeId/fuel',
        builder: (context, state) =>
            FuelEconomyScreen(bikeId: state.pathParameters['bikeId']!),
      ),

      // 給油記録（/fuel/new を先に置く理由はバイク関連と同じ）
      GoRoute(
        path: '/fuel/new',
        builder: (context, state) =>
            FuelFormScreen(bikeId: state.uri.queryParameters['bikeId']),
      ),
      GoRoute(
        path: '/fuel/:recordId/edit',
        builder: (context, state) =>
            FuelFormScreen(recordId: state.pathParameters['recordId']!),
      ),

      // 集計
      GoRoute(
        path: '/statistics',
        builder: (context, state) => const StatisticsScreen(),
      ),

      // 設定
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/settings/notifications',
        builder: (context, state) => const NotificationSettingsScreen(),
      ),
      GoRoute(
        path: '/settings/categories',
        builder: (context, state) => const CategoryManagementScreen(),
      ),
      GoRoute(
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
