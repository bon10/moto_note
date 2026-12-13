import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// 走行距離（オドメーターの値）と満タンからの距離（トリップメーターの値）を扱う補助。
/// どちらも km で、メーターが 100 m の位まで表示するため小数第 1 位まで持つ

/// 距離（km）の表示。3 桁ごとに区切り、整数なら小数点以下を付けない
/// （例：1210 → "1,210"、210.5 → "210.5"）
String formatDistanceKm(double km) => NumberFormat('#,##0.#').format(km);

/// 距離（km）を入力欄に入れるときの文字列。入力欄は数字と小数点だけを
/// 受け付けるため、桁区切りを付けない（例：1210 → "1210"、210.5 → "210.5"）
String formatDistanceKmInput(double km) => NumberFormat('0.#').format(km);

/// 距離（km）を小数第 1 位に丸める。小数どうしの足し引きで出る誤差
/// （例：1300.5 - 1000.2 = 300.29999999999995）を、入力した 100 m の位に戻すため
double roundToTenthKm(double km) => (km * 10).round() / 10;

/// 距離（km）の入力欄のキーボード。小数点を打てるようにする
const distanceKmKeyboardType = TextInputType.numberWithOptions(decimal: true);

/// 距離（km）の入力欄が受け付ける文字。数字と、小数第 1 位まで
final distanceKmInputFormatter =
    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,1}'));
