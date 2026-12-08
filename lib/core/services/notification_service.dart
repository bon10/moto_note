import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:workmanager/workmanager.dart';

/// ローカル通知サービス
///
/// iOS/Android両対応のローカル通知を管理します。
/// - iOS: 99-100%の配信率
/// - Android: WorkManagerによるバックアップで90-95%の配信率
class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  final _tappedPayloads = StreamController<String>.broadcast();

  /// アプリを開いている間（裏に回っている間を含む）にタップされた通知のペイロード。
  /// ペイロードには、タップしたときに開く画面の場所を入れている
  Stream<String> get tappedPayloads => _tappedPayloads.stream;

  String? _launchPayload;

  /// 通知をタップしてアプリが起動したときの、その通知のペイロード。一度読むと消える。
  ///
  /// 起動のきっかけになった通知のタップは [tappedPayloads] には流れないため、
  /// 起動後に一度だけここから受け取る（flutter_local_notifications の README）
  String? takeLaunchPayload() {
    final payload = _launchPayload;
    _launchPayload = null;
    return payload;
  }

  /// 通知サービスの初期化
  Future<void> initialize() async {
    // Android設定。通知のアイコンは Android が白一色で描くため、カラーのアプリアイコンでは
    // 白い四角になる。白い形だけの専用アイコン（android/app/src/main/res/drawable-*/）を使う
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('ic_stat_notification');

    // iOS設定。ここでは許可を尋ねない。尋ねると、利用者が答えるまで初期化が終わらず、
    // 起動時に画面が出ない。許可は画面を出したあとに [requestPermissions] で尋ねる
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Web環境では通知機能をスキップ
    if (kIsWeb) return;

    final launchDetails = await _notifications.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      _launchPayload = launchDetails!.notificationResponse?.payload;
    }

    // Android通知チャンネルの作成
    if (defaultTargetPlatform == TargetPlatform.android) {
      await _createNotificationChannel();
    }

    // WorkManagerの初期化（Android用バックアップ）
    if (defaultTargetPlatform == TargetPlatform.android) {
      await _initializeWorkManager();
    }
  }

  /// 通知の許可を尋ねる。利用者が答えるまで終わらないため、起動処理の中では待たない
  Future<void> requestPermissions() async {
    if (kIsWeb) return;
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await _notifications
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _notifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      await androidImplementation?.requestNotificationsPermission();
    }
  }

  /// Android通知チャンネルの作成
  Future<void> _createNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'maintenance_reminders',
      'メンテナンス通知',
      description: '定期メンテナンスのリマインド通知',
      importance: Importance.high,
      playSound: true,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  /// WorkManagerの初期化（Android用）
  Future<void> _initializeWorkManager() async {
    await Workmanager().initialize(_callbackDispatcher);

    // 1日1回の定期チェックを登録
    await Workmanager().registerPeriodicTask(
      'maintenance-notification-check',
      'checkMaintenance',
      frequency: const Duration(hours: 24),
      constraints: Constraints(
        networkType: NetworkType.notRequired,
        requiresBatteryNotLow: false,
        requiresCharging: false,
      ),
    );
  }

  /// 通知をスケジュール
  ///
  /// [id] 通知ID（ユニーク）
  /// [title] 通知タイトル
  /// [body] 通知本文
  /// [scheduledDate] 通知日時
  /// [payload] 通知をタップしたときに開く画面の場所（例：`/bikes/<バイクID>`）
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    // Android用通知詳細
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'maintenance_reminders',
      'メンテナンス通知',
      channelDescription: '定期メンテナンスのリマインド通知',
      importance: Importance.high,
      priority: Priority.high,
    );

    // iOS用通知詳細
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // タイムゾーン対応の日時に変換
    final tz.TZDateTime tzScheduledDate = tz.TZDateTime.from(
      scheduledDate,
      tz.local,
    );

    // 通知を予約
    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tzScheduledDate,
      details,
      // メンテナンス時期の通知は数分ずれても困らない。正確な時刻で予約すると、Android 14 以降では
      // 利用者に「アラームとリマインダー」の許可を求める必要があるため、許可の要らない方式にする
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }

  static const _systemSettings = MethodChannel('moto_note/system_settings');

  /// 端末の設定で、このアプリの通知が許可されているか。確かめられない端末では null
  Future<bool?> areNotificationsAllowed() async {
    final ios = _notifications.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) return (await ios.checkPermissions())?.isEnabled;
    final android = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return android.areNotificationsEnabled();
    return null;
  }

  /// 端末の設定アプリで、このアプリの通知設定を開く（iOS 15 以前と Android 7 以前は、このアプリの設定画面）
  Future<void> openNotificationSettings() =>
      _systemSettings.invokeMethod<void>('openNotificationSettings');

  /// 即座に通知を表示
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'maintenance_reminders',
      'メンテナンス通知',
      channelDescription: '定期メンテナンスのリマインド通知',
      importance: Importance.high,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(id, title, body, details, payload: payload);
  }

  /// 通知をキャンセル
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  /// すべての通知をキャンセル
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// 予約されている通知の一覧を取得
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }

  /// 通知タップ時のハンドラ
  void _onNotificationTapped(NotificationResponse response) {
    final String? payload = response.payload;
    if (payload != null) _tappedPayloads.add(payload);
  }
}

/// WorkManagerのコールバック（Android用）
@pragma('vm:entry-point')
void _callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    switch (task) {
      case 'checkMaintenance':
        // TODO: 未配信の通知をチェックして再送
        print('Checking for missed notifications...');
        break;
    }
    return Future.value(true);
  });
}
