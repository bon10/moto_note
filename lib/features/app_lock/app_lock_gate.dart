import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_lock.dart';

/// アプリのロックが有効なとき、本人確認が済むまで画面を隠す。
///
/// アプリを開いたときと、裏に回ってから [relockAfter] 以上たって戻ったときにロックする。
/// 隠している間も下の画面は破棄しないので、解除すると開いていた画面に戻る
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({
    super.key,
    required this.child,
    this.relockAfter = const Duration(minutes: 1),
    this.now = DateTime.now,
  });

  final Widget child;

  /// 写真を撮るためにカメラを開いただけでもアプリは裏に回る。
  /// そのたびにロックすると記録の途中で本人確認を求めることになるため、短い間はロックしない
  final Duration relockAfter;

  /// テストで時刻を進めるために差し替える
  final DateTime Function() now;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate>
    with WidgetsBindingObserver {
  /// 起動直後は設定を読み終えるまで画面を出さないよう、ロックした状態から始める
  bool _locked = true;
  bool _authenticating = false;
  bool _notAvailable = false;
  DateTime? _backgroundedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // 設定を読み終えたとき（最初の 1 回だけ）、ロックを使わないならすぐ開け、使うなら本人確認を始める。
    // 読み終えたあとの切り替えは設定画面での操作なので、ここではロックし直さない
    ref.listenManual<AsyncValue<bool>>(
      appLockEnabledProvider,
      (previous, next) {
        if (previous?.hasValue ?? false) return;
        final enabled = next.value;
        if (enabled == null) return;
        // initState の中では setState できないため、次の処理に回す
        Future.microtask(() {
          if (!mounted) return;
          if (enabled) {
            _unlock();
          } else {
            setState(() => _locked = false);
          }
        });
      },
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _backgroundedAt ??= widget.now();
      case AppLifecycleState.resumed:
        final since = _backgroundedAt;
        _backgroundedAt = null;
        final enabled = ref.read(appLockEnabledProvider).value ?? false;
        if (enabled &&
            !_locked &&
            !_authenticating &&
            since != null &&
            widget.now().difference(since) >= widget.relockAfter) {
          setState(() => _locked = true);
          _unlock();
        }
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _unlock() async {
    if (_authenticating) return;
    setState(() {
      _authenticating = true;
      _notAvailable = false;
    });
    final result = await ref.read(deviceAuthenticatorProvider).authenticate();
    if (!mounted) return;
    // 本人確認の最中にアプリが裏に回った記録が残っていても、解除した直後にロックし直さないよう消す
    _backgroundedAt = null;
    setState(() {
      _authenticating = false;
      _locked = result != UnlockResult.success;
      _notAvailable = result == UnlockResult.notAvailable;
    });
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(appLockEnabledProvider);

    // 設定画面でロックを切ったときに、ロック画面が残らないようにする
    final showLock = _locked && (enabled.value ?? true);

    return Stack(
      children: [
        TickerMode(
          enabled: !showLock,
          child: ExcludeSemantics(excluding: showLock, child: widget.child),
        ),
        if (showLock)
          Positioned.fill(
            child: _LockScreen(
              loading: !enabled.hasValue || _authenticating,
              notAvailable: _notAvailable,
              onUnlock: _unlock,
            ),
          ),
      ],
    );
  }
}

class _LockScreen extends StatelessWidget {
  const _LockScreen({
    required this.loading,
    required this.notAvailable,
    required this.onUnlock,
  });

  final bool loading;
  final bool notAvailable;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline,
                    size: 64, color: theme.colorScheme.primary),
                const SizedBox(height: 16),
                Text('MotoNote はロックされています', style: theme.textTheme.titleMedium),
                if (notAvailable) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'この端末に Face ID・指紋・パスコードが設定されていないため、ロックを解除できません。'
                    '端末の設定で画面ロックを設定してください。',
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: loading ? null : onUnlock,
                  icon: const Icon(Icons.lock_open),
                  label: const Text('ロックを解除'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
