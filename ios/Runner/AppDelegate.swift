import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // 通知をタップしたことをアプリ（flutter_local_notifications）が受け取れるようにする。
    // これが無いとタップしてもアプリが開くだけで、通知に入れておいた画面へ移れない（flutter_local_notifications の README「iOS setup」）
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    // 移動ログの記録中なら位置の取得を再開する。iOS が位置の変化でアプリを起動し直したときは
    // 画面（Flutter）が立ち上がらないことがあるため、画面を待たずにここで再開する
    RideTracker.shared.restoreOnLaunch()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // With the UIScene lifecycle, the Flutter engine is created after launch, so plugins are registered here.
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    RideTracker.shared.register(messenger: engineBridge.applicationRegistrar.messenger())

    // 端末の通知がオフのときに、アプリの通知設定画面から「設定を開く」で設定アプリへ移れるようにする
    let channel = FlutterMethodChannel(
      name: "moto_note/system_settings",
      binaryMessenger: engineBridge.applicationRegistrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "openNotificationSettings" else {
        result(FlutterMethodNotImplemented)
        return
      }
      // iOS 16 から、設定アプリのこのアプリの通知設定を直接開ける。それより前はこのアプリの設定画面までになる
      let urlString: String
      if #available(iOS 16.0, *) {
        urlString = UIApplication.openNotificationSettingsURLString
      } else {
        urlString = UIApplication.openSettingsURLString
      }
      if let url = URL(string: urlString) {
        UIApplication.shared.open(url)
      }
      result(nil)
    }
  }
}
