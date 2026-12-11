import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'ride_tracker.dart';

/// 「常に許可」を一度尋ねたか。iOS では 1 回しか尋ねられないため、説明の画面も 1 回だけ出す
const _alwaysAskedKey = 'rideAlwaysAsked';

/// 移動ログを始める前に、位置情報の許可を求める。記録できる許可が得られなければ null を返す。
///
/// 本アプリは「常に許可」を前提にする。アプリが終了されても、iOS がアプリを起動し直して記録を続けられるため。
/// ただし「使用中のみ許可」でも、アプリが裏に回っている間は記録を続けられるので、断られても記録は始める
Future<LocationAuthorization?> ensureRideLocationPermission(
  BuildContext context,
  RideTracker tracker,
) async {
  var auth = await tracker.authorization();
  if (auth == LocationAuthorization.notDetermined) {
    auth = await tracker.requestWhenInUse();
  }
  if (!context.mounted) return null;

  if (!auth.canRecord) {
    // 端末全体の位置情報サービスがオフのときは、このアプリの許可を変えても記録できないため、オンにする場所を案内する。
    // 位置情報サービスの画面を直接開く URL は Apple の資料に見当たらない（無いとは確かめていない）ため、
    // 「設定を開く」はこのアプリの設定画面を開く
    final servicesOff = auth == LocationAuthorization.servicesOff;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(servicesOff ? '位置情報サービスがオフになっています' : '位置情報が許可されていません'),
        content: Text(servicesOff
            ? '移動ログは位置情報で経路と距離を記録します。設定アプリの「プライバシーとセキュリティ」→「位置情報サービス」をオンにしてください'
            : '移動ログは位置情報で経路と距離を記録します。設定アプリで、このアプリの位置情報を「常に」または「このAppの使用中のみ許可」にしてください'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('閉じる'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              openAppSettings();
            },
            child: const Text('設定を開く'),
          ),
        ],
      ),
    );
    return null;
  }

  if (auth == LocationAuthorization.whenInUse) {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(_alwaysAskedKey) ?? false) && context.mounted) {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('位置情報を「常に許可」にしてください'),
          content: const Text('「常に許可」にすると、記録中にアプリが終了されても、記録を続けます。\n'
              '「使用中のみ許可」のままでも、アプリを開いたまま画面を消したり、ほかのアプリに切り替えたりしている間は記録できます。\n'
              '位置情報は端末の外に送りません'),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('次へ'),
            ),
          ],
        ),
      );
      await prefs.setBool(_alwaysAskedKey, true);
      auth = await tracker.requestAlways();
    }
  }
  return auth;
}

/// 設定アプリの、このアプリの設定画面を開く
Future<void> openAppSettings() => launchUrl(Uri.parse('app-settings:'));
