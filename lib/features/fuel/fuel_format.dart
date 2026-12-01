import 'package:intl/intl.dart';

/// 燃費の表示（例：「32.5 km/L」）
String formatKmPerLiter(double value) => '${value.toStringAsFixed(1)} km/L';

/// 給油量の表示。整数なら小数点以下を付けない（例：10 → "10"、10.5 → "10.5"）
String formatLiters(double liters) {
  return liters.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
}

/// 金額の表示（例：「¥1,980」）
String formatYen(num value) =>
    '¥${NumberFormat('#,###').format(value.round())}';

/// 3 桁ごとに区切った整数の表示（例：「1,234」）
String formatInt(int value) => NumberFormat('#,###').format(value);
