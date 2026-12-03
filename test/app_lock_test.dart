import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moto_note/features/app_lock/app_lock.dart';
import 'package:moto_note/features/app_lock/app_lock_gate.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 決めた順に本人確認の結果を返す。呼ばれた回数も数える
class _FakeAuthenticator implements DeviceAuthenticator {
  _FakeAuthenticator(this.results);

  final List<UnlockResult> results;
  int calls = 0;

  @override
  Future<UnlockResult> authenticate() async {
    calls++;
    return results.isEmpty ? UnlockResult.success : results.removeAt(0);
  }
}

const _lockedText = 'MotoNote はロックされています';
const _content = '記録の画面';

void main() {
  late _FakeAuthenticator auth;
  late DateTime now;

  Future<void> pumpGate(
    WidgetTester tester, {
    required bool enabled,
    List<UnlockResult> results = const [],
  }) async {
    SharedPreferences.setMockInitialValues({'appLockEnabled': enabled});
    auth = _FakeAuthenticator([...results]);
    now = DateTime(2026, 12, 3, 9);
    await tester.pumpWidget(ProviderScope(
      overrides: [deviceAuthenticatorProvider.overrideWithValue(auth)],
      child: MaterialApp(
        builder: (context, child) => AppLockGate(now: () => now, child: child!),
        home: const Scaffold(body: Text(_content)),
      ),
    ));
    await tester.pump();
    await tester.pump();
  }

  Future<void> goBackground(WidgetTester tester) async {
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
  }

  Future<void> comeBack(WidgetTester tester) async {
    for (final s in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
    await tester.pump();
  }

  testWidgets('ロックを使わないなら、本人確認せずに画面を出す', (tester) async {
    await pumpGate(tester, enabled: false);

    expect(find.text(_lockedText), findsNothing);
    expect(find.text(_content), findsOneWidget);
    expect(auth.calls, 0);
  });

  testWidgets('ロックを使うなら、開いたときに本人確認し、通れば画面を出す', (tester) async {
    await pumpGate(tester, enabled: true);

    expect(auth.calls, 1);
    expect(find.text(_lockedText), findsNothing);
  });

  testWidgets('本人確認が通らなければロックのままで、ボタンからやり直せる', (tester) async {
    await pumpGate(tester, enabled: true, results: [UnlockResult.failed]);

    expect(find.text(_lockedText), findsOneWidget);

    await tester.tap(find.text('ロックを解除'));
    await tester.pump();
    await tester.pump();

    expect(auth.calls, 2);
    expect(find.text(_lockedText), findsNothing);
  });

  testWidgets('端末に画面ロックが無いときは、その旨を出す', (tester) async {
    await pumpGate(tester, enabled: true, results: [UnlockResult.notAvailable]);

    expect(find.text(_lockedText), findsOneWidget);
    expect(find.textContaining('パスコードが設定されていない'), findsOneWidget);
  });

  testWidgets('裏に回って 1 分以上たってから戻るとロックする', (tester) async {
    await pumpGate(tester, enabled: true, results: [
      UnlockResult.success,
      UnlockResult.failed,
    ]);

    await goBackground(tester);
    now = now.add(const Duration(minutes: 1));
    await comeBack(tester);

    expect(auth.calls, 2);
    expect(find.text(_lockedText), findsOneWidget);
  });

  testWidgets('裏に回っても 1 分たたずに戻ればロックしない（カメラで写真を撮ったときなど）', (tester) async {
    await pumpGate(tester, enabled: true);

    await goBackground(tester);
    now = now.add(const Duration(seconds: 59));
    await comeBack(tester);

    expect(auth.calls, 1);
    expect(find.text(_lockedText), findsNothing);
  });

  testWidgets('ロックを使わないなら、裏から戻ってもロックしない', (tester) async {
    await pumpGate(tester, enabled: false);

    await goBackground(tester);
    now = now.add(const Duration(hours: 1));
    await comeBack(tester);

    expect(auth.calls, 0);
    expect(find.text(_lockedText), findsNothing);
  });
}
