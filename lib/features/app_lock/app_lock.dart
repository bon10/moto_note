import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';

import '../settings/providers/main_bike_provider.dart';

/// アプリのロックを使うかどうか。
///
/// 記録の DB ではなく端末の設定に保存する。使う端末と人の好みであって、
/// バイクの履歴を次の持ち主に渡すときに一緒に渡すものではないため
final appLockEnabledProvider =
    AsyncNotifierProvider<AppLockEnabledNotifier, bool>(
        AppLockEnabledNotifier.new);

class AppLockEnabledNotifier extends AsyncNotifier<bool> {
  static const _key = 'appLockEnabled';

  @override
  Future<bool> build() async {
    final prefs = await ref.watch(sharedPreferencesProvider.future);
    return prefs.getBool(_key) ?? false;
  }

  Future<void> set(bool enabled) async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setBool(_key, enabled);
    state = AsyncData(enabled);
  }
}

/// 本人確認の結果
enum UnlockResult {
  success,

  /// 利用者が取り消した、または失敗した。もう一度試せる
  failed,

  /// 端末に Face ID・指紋・パスコードのどれも設定されていない
  notAvailable,
}

/// 端末の本人確認（Face ID・指紋・パスコード）を呼ぶ。テストで差し替えるために分けている
abstract class DeviceAuthenticator {
  Future<UnlockResult> authenticate();
}

final deviceAuthenticatorProvider = Provider<DeviceAuthenticator>(
  (ref) => LocalDeviceAuthenticator(),
);

class LocalDeviceAuthenticator implements DeviceAuthenticator {
  final _auth = LocalAuthentication();

  @override
  Future<UnlockResult> authenticate() async {
    if (!await _auth.isDeviceSupported()) return UnlockResult.notAvailable;
    try {
      final ok = await _auth.authenticate(
        localizedReason: 'MotoNote のロックを解除します',
        // 生体認証が通らないときに締め出されないよう、端末のパスコードでも解除できるようにする
        biometricOnly: false,
        // 電話の着信などでアプリが裏に回っても、戻ったときに本人確認をやり直す
        persistAcrossBackgrounding: true,
        authMessages: const [
          AndroidAuthMessages(
            signInTitle: 'MotoNote のロックを解除',
            cancelButton: 'キャンセル',
          ),
          IOSAuthMessages(cancelButton: 'キャンセル'),
        ],
      );
      return ok ? UnlockResult.success : UnlockResult.failed;
    } on LocalAuthException catch (e) {
      if (e.code == LocalAuthExceptionCode.noCredentialsSet) {
        return UnlockResult.notAvailable;
      }
      return UnlockResult.failed;
    }
  }
}
