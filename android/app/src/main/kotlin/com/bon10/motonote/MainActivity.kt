package com.bon10.motonote

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// local_auth（アプリのロック）が FragmentActivity を前提にしているため（local_auth_android の README）
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // 端末の通知がオフのときに、アプリの通知設定画面から「設定を開く」で端末の設定へ移れるようにする
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "moto_note/system_settings")
            .setMethodCallHandler { call, result ->
                if (call.method != "openNotificationSettings") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                // Android 8.0（API 26）から、このアプリの通知設定を直接開ける。それより前はアプリ情報の画面までになる
                val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                        .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                } else {
                    Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                        .setData(Uri.fromParts("package", packageName, null))
                }
                startActivity(intent)
                result.success(null)
            }
    }
}
