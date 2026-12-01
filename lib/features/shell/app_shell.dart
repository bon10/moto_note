import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'record_menu_button.dart';

/// 下部メニューのタブ。並びは [StatefulShellRoute] の branches と同じ順
enum AppTab { home, records, review, settings }

/// 下部メニューを常に表示する外枠。
///
/// ＋ ボタンはホームと「記録」タブにだけ置く。ふりかえりと設定では、
/// 数字や項目の上に重なって邪魔になるため
class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    final tab = AppTab.values[navigationShell.currentIndex];
    final showRecordButton = tab == AppTab.home || tab == AppTab.records;

    return Scaffold(
      body: navigationShell,
      floatingActionButton: showRecordButton ? const RecordMenuButton() : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          // 開いているタブをもう一度押したら、そのタブの最初の画面に戻す
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.motorcycle_outlined),
            selectedIcon: Icon(Icons.motorcycle),
            label: 'ホーム',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: '記録',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'ふりかえり',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: '設定',
          ),
        ],
      ),
    );
  }
}
