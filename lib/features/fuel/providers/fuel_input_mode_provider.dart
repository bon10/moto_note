import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../settings/providers/main_bike_provider.dart';

/// 給油記録で、走った距離をどちらのメーターの値で入力するか
enum FuelInputMode {
  /// 走行距離（オドメーターの値）
  mileage,

  /// 満タンからの距離（トリップメーターの値）
  tripDistance,
}

/// 給油を新しく記録するときに最初に選んでおく入力のしかた。前回の保存で使ったほうを覚える。
///
/// 記録の DB ではなく端末の設定に保存する。乗る人の習慣であってバイクの情報ではないため、
/// バイクの履歴を次の持ち主に渡すときに一緒に渡らないようにする
final fuelInputModeProvider =
    AsyncNotifierProvider<FuelInputModeNotifier, FuelInputMode>(
        FuelInputModeNotifier.new);

class FuelInputModeNotifier extends AsyncNotifier<FuelInputMode> {
  static const _key = 'fuelInputMode';

  @override
  Future<FuelInputMode> build() async {
    final prefs = await ref.watch(sharedPreferencesProvider.future);
    final name = prefs.getString(_key);
    return FuelInputMode.values.firstWhere(
      (m) => m.name == name,
      orElse: () => FuelInputMode.mileage,
    );
  }

  Future<void> set(FuelInputMode mode) async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setString(_key, mode.name);
    state = AsyncData(mode);
  }
}
