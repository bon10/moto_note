import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = FutureProvider<SharedPreferences>(
  (ref) => SharedPreferences.getInstance(),
);

/// メインのバイクの ID。設定していなければ null。
///
/// 記録の DB ではなく端末の設定に保存する。乗る人の好みであってバイクの情報ではないため、
/// バイクの履歴を次の持ち主に渡すときに一緒に渡らないようにする。
/// 設定したバイクを削除した場合は ID が残るが、使う側でバイクが無いものとして扱う
final mainBikeProvider =
    AsyncNotifierProvider<MainBikeNotifier, String?>(MainBikeNotifier.new);

class MainBikeNotifier extends AsyncNotifier<String?> {
  static const _key = 'mainBikeId';

  @override
  Future<String?> build() async {
    final prefs = await ref.watch(sharedPreferencesProvider.future);
    return prefs.getString(_key);
  }

  /// [bikeId] が null なら、メインのバイクを設定していない状態に戻す
  Future<void> set(String? bikeId) async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    if (bikeId == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, bikeId);
    }
    state = AsyncData(bikeId);
  }
}
