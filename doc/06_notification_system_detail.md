# 通知システム詳細仕様

## ⚠️ 重要な前提知識

### ローカル通知は完全にバックグラウンド動作します

**よくある誤解:**
> ❌ 「ローカル通知 = アプリを開いている時のみ動作」

**正しい理解:**
> ✅ 「ローカル通知 = アプリが完全終了していても、OSが確実に通知を配信」

### ローカル通知の仕組み（iPhone のアラームと同じ）

```
1. アプリが通知を「予約」する
   例: 「3ヶ月後の2025年3月1日 9:00に通知して」

2. OSが通知を管理
   - アプリが完全終了していても
   - デバイスが再起動しても
   - インターネットなしでも

3. 指定日時に確実に通知が表示される
   → ユーザーがアプリを開いていなくても届く！
```

**具体例:**
```
2025年1月1日: ユーザーがオイル交換を記録
              → アプリが「2025年4月1日 9:00」に通知を予約

【この後、ユーザーは何もしない】
├─ アプリは開かない（3ヶ月間）
├─ スマホは普通に使っている
└─ 3ヶ月経過...

2025年4月1日 9:00: 📱 通知が表示される！
                    「オイル交換の時期です」
```

### iOS vs Android の配信率

| プラットフォーム | 配信率 | 信頼性 | 追加設定 |
|---------------|-------|--------|---------|
| **iOS** | 99-100% | ★★★★★ | 不要 |
| **Android (設定なし)** | 70-85% | ★★☆☆☆ | 推奨 |
| **Android (最適化後)** | 90-95% | ★★★★☆ | 必要 |

**Android での制約:**
- バッテリー最適化（Doze Mode）による遅延
- メーカー独自の省電力機能（Xiaomi, Huawei, OnePlus等）
- Android 12+ で正確なアラーム権限が必要

**対策:**
1. バッテリー最適化の除外を案内
2. WorkManager によるバックアップ
3. ユーザーへの設定ガイド提供

---

## 通知システムアーキテクチャ

### 概要
Phase 1では**ローカル通知のみ**を使用し、確実な通知配信を実現する。

**FCM（Firebase Cloud Messaging）は不要:**
- Phase 1 の通知は全てユーザー自身が予約するもの
- サーバーから送る通知（リコール情報、ショップ通知等）は Phase 2 以降
- ローカル通知で完全に実現可能 → 完全無料 ✅

```
メンテナンス記録
     ↓
通知スケジューリング
     ↓
┌───────────────────────┐
│  ローカル通知システム  │
│  (OS管理)             │
└───────────────────────┘
     ↓
┌───────────────────────┐
│  WorkManager          │
│  (バックアップ)       │
└───────────────────────┘
     ↓
通知配信
```

---

## 1. ローカル通知の実装

### 1.1 パッケージ構成
```yaml
dependencies:
  flutter_local_notifications: ^17.0.0
  timezone: ^0.9.0
  workmanager: ^0.5.0  # Android バックアップ
```

### 1.2 初期化処理
```dart
// main.dart
Future<void> initializeNotifications() async {
  // タイムゾーン初期化
  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Asia/Tokyo'));
  
  // flutter_local_notifications 初期化
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  
  // Android設定
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  
  // iOS設定
  final DarwinInitializationSettings initializationSettingsDarwin =
      DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
    onDidReceiveLocalNotification: onDidReceiveLocalNotification,
  );
  
  final InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsDarwin,
  );
  
  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
  );
}
```

### 1.3 権限リクエスト

#### iOS
```dart
Future<void> requestIOSPermissions() async {
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>()
      ?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
}
```

#### Android 13+ (Tiramisu)
```dart
// AndroidManifest.xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>

// Dart
Future<void> requestAndroidPermissions() async {
  if (Platform.isAndroid) {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    
    await androidImplementation?.requestNotificationsPermission();
  }
}
```

---

## 2. 通知スケジューリング

### 2.1 メンテナンス記録保存時の処理フロー
```dart
Future<void> scheduleMaintenanceNotification({
  required String recordId,
  required String bikeId,
  required String categoryId,
  required DateTime maintenanceDate,
}) async {
  // 1. カテゴリの通知設定を取得
  final category = await getMaintenanceCategory(categoryId);
  
  if (!category.notificationEnabled) {
    return; // 通知が無効なら終了
  }
  
  // 2. 次回メンテナンス日を計算
  final nextMaintenanceDate = maintenanceDate.add(
    Duration(days: category.notificationIntervalDays),
  );
  
  // 3. 通知時刻を設定（デフォルト: 9:00）
  final notificationTime = await getUserNotificationTime(); // 設定から取得
  final scheduledDateTime = DateTime(
    nextMaintenanceDate.year,
    nextMaintenanceDate.month,
    nextMaintenanceDate.day,
    notificationTime.hour,
    notificationTime.minute,
  );
  
  // 4. 通知IDを生成（ユニーク）
  final notificationId = _generateNotificationId(recordId);
  
  // 5. ローカル通知を予約
  await _scheduleNotification(
    id: notificationId,
    title: '${category.name}の時期です',
    body: '前回から${category.notificationIntervalDays}日が経過しました',
    scheduledDateTime: scheduledDateTime,
    payload: jsonEncode({
      'type': 'maintenance_reminder',
      'bikeId': bikeId,
      'categoryId': categoryId,
      'recordId': recordId,
    }),
  );
  
  // 6. scheduled_notificationsテーブルに記録
  await saveScheduledNotification(
    notificationId: notificationId,
    userId: currentUserId,
    bikeId: bikeId,
    categoryId: categoryId,
    recordId: recordId,
    scheduledDate: scheduledDateTime,
    title: '${category.name}の時期です',
    body: '前回から${category.notificationIntervalDays}日が経過しました',
  );
}
```

### 2.2 通知予約の実装
```dart
Future<void> _scheduleNotification({
  required int id,
  required String title,
  required String body,
  required DateTime scheduledDateTime,
  String? payload,
}) async {
  // Android用通知詳細
  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    'maintenance_reminders',
    'メンテナンス通知',
    channelDescription: '定期メンテナンスのリマインド通知',
    importance: Importance.high,
    priority: Priority.high,
    icon: '@mipmap/ic_launcher',
    sound: RawResourceAndroidNotificationSound('notification'),
  );
  
  // iOS用通知詳細
  const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
    sound: 'notification.aiff',
  );
  
  const NotificationDetails details = NotificationDetails(
    android: androidDetails,
    iOS: iosDetails,
  );
  
  // タイムゾーン対応の日時に変換
  final tz.TZDateTime tzScheduledDateTime = tz.TZDateTime.from(
    scheduledDateTime,
    tz.local,
  );
  
  // 通知を予約
  await flutterLocalNotificationsPlugin.zonedSchedule(
    id,
    title,
    body,
    tzScheduledDateTime,
    details,
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
    payload: payload,
  );
}
```

---

## 3. 通知受信時の処理

### 3.1 通知タップ時のハンドリング
```dart
Future<void> onDidReceiveNotificationResponse(
  NotificationResponse notificationResponse,
) async {
  final String? payload = notificationResponse.payload;
  
  if (payload != null) {
    final data = jsonDecode(payload);
    
    switch (data['type']) {
      case 'maintenance_reminder':
        // メンテナンス記録画面へ遷移
        navigateToMaintenanceRecordScreen(
          bikeId: data['bikeId'],
          categoryId: data['categoryId'],
        );
        
        // scheduled_notificationsを更新（配信済み）
        await markNotificationAsDelivered(
          notificationId: notificationResponse.id,
        );
        break;
    }
  }
}
```

---

## 4. Android特有の設定

### 4.1 バッテリー最適化の除外
```dart
import 'package:disable_battery_optimization/disable_battery_optimization.dart';

Future<void> requestBatteryOptimizationExemption() async {
  // バッテリー最適化の状態確認
  bool? isIgnoring = await DisableBatteryOptimization
      .isBatteryOptimizationDisabled;
  
  if (isIgnoring == false) {
    // ユーザーに案内ダイアログ表示
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('通知を確実に受け取るために'),
        content: const Text(
          'メンテナンス通知を確実に受け取るため、'
          'バッテリー最適化の除外設定をおすすめします。\n\n'
          '設定画面に移動しますか？'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('後で'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('設定する'),
          ),
        ],
      ),
    );
    
    if (result == true) {
      // バッテリー最適化設定画面へ
      await DisableBatteryOptimization
          .showDisableBatteryOptimizationSettings();
    }
  }
}
```

### 4.2 通知チャンネル設定
```dart
Future<void> createNotificationChannel() async {
  const AndroidNotificationChannel maintenanceChannel =
      AndroidNotificationChannel(
    'maintenance_reminders',
    'メンテナンス通知',
    description: '定期メンテナンスのリマインド通知',
    importance: Importance.high,
  );

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(maintenanceChannel);
}
```

---

## 5. WorkManager バックアップシステム

### 5.1 定期チェック設定
```dart
import 'package:workmanager/workmanager.dart';

// 初期化
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    switch (task) {
      case 'maintenance-notification-check':
        await checkMissedNotifications();
        break;
    }
    return Future.value(true);
  });
}

// 登録
Future<void> registerPeriodicCheck() async {
  await Workmanager().initialize(
    callbackDispatcher,
    isInDebugMode: false,
  );
  
  await Workmanager().registerPeriodicTask(
    'maintenance-notification-check',
    'checkMaintenance',
    frequency: const Duration(hours: 24),
    constraints: Constraints(
      networkType: NetworkType.not_required,
      requiresBatteryNotLow: false,
      requiresCharging: false,
    ),
  );
}
```

### 5.2 通知チェック処理
```dart
Future<void> checkMissedNotifications() async {
  final now = DateTime.now();
  
  // DBから未配信の通知を取得
  final missedNotifications = await supabase
      .from('scheduled_notifications')
      .select()
      .eq('user_id', currentUserId)
      .eq('is_delivered', false)
      .lt('scheduled_date', now.toIso8601String());
  
  for (final notification in missedNotifications) {
    // 即座に通知を表示
    await flutterLocalNotificationsPlugin.show(
      notification['notification_id'],
      notification['title'],
      notification['body'],
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'maintenance_reminders',
          'メンテナンス通知',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: jsonEncode({
        'type': 'maintenance_reminder',
        'bikeId': notification['bike_id'],
        'categoryId': notification['category_id'],
      }),
    );
    
    // 配信済みにマーク
    await supabase
        .from('scheduled_notifications')
        .update({'is_delivered': true, 'delivered_at': now.toIso8601String()})
        .eq('id', notification['id']);
  }
}
```

---

## 6. FCM が将来的に必要になるケース（Phase 2 以降）

### Phase 1 でローカル通知のみで十分な理由

```yaml
現在の通知フロー:
  ユーザー → メンテナンス記録 → アプリが通知を予約 → 期限で通知
  
特徴:
  ✅ すべてデバイス内で完結
  ✅ サーバー不要
  ✅ 完全無料
  ✅ 確実に配信（iOS: 100%, Android: 90-95%）
```

### FCM（リモート通知）が必要になる機能

#### 1. リコール・安全情報の配信 ⭐⭐⭐
```yaml
ユースケース:
  - 国土交通省がリコール情報を発表
  - 運営側がDBに登録
  - 該当車種のユーザー全員に通知

例:
  「⚠️ あなたのバイク（Ninja 400 2023年式）が
   リコール対象となりました。詳細を確認してください」

なぜローカル通知では不可能か:
  - ユーザーが知らない情報
  - サーバーから送信する必要がある
  
実装タイミング: Phase 2
```

#### 2. メンテナンスショップとの連携 ⭐⭐⭐
```yaml
ユースケース:
  - ショップに整備を予約
  - ショップから「作業完了」通知
  - 見積もりが届いた

例:
  「🔧 オイル交換が完了しました。
   お引き取りをお待ちしております」

なぜローカル通知では不可能か:
  - ショップ側のアクションで通知
  - サーバー経由で送信が必要

実装タイミング: Phase 2-3
```

#### 3. ソーシャル機能 ⭐⭐
```yaml
ユースケース:
  - 他のユーザーから「いいね」
  - ツーリング記録にコメント
  - フォローされた

例:
  「👍 YamahaRider99さんがあなたの
   ツーリング記録にいいねしました」

実装タイミング: Phase 3
```

---

## 7. 走行距離ベースの通知の制約と対策

### 制約: ローカル通知では走行距離ベースの通知は不可能

```yaml
❌ 実現できない機能:
  「走行距離が3000kmになったら通知」
  「前回から500km走ったら通知」

理由:
  - デバイスは走行距離を知らない
  - GPSで自動追跡すると:
    - バッテリー消費が激しい
    - プライバシーの問題
    - 位置情報権限が必要
  
→ ユーザーが手動で走行距離を入力する必要がある
```

### 対策1: 日付ベースの通知に変換（推奨）

**考え方:**
```
「3000km走ったらオイル交換」
↓ 変換
「3ヶ月ごとにオイル交換」

理由:
- 一般的なバイクは月1000km程度走行
- 3ヶ月 ≒ 3000km
- ローカル通知で完璧に実現可能 ✅
```

### 対策2: アプリ起動時のチェック

```dart
// アプリ起動時 or フォアグラウンド復帰時
void checkMaintenanceAlerts() async {
  final bikes = await getAllBikes();
  
  for (var bike in bikes) {
    final records = await getMaintenanceRecords(bike.id);
    
    // オイル交換チェック
    final lastOilChange = records
        .where((r) => r.categoryId == 'oil-change')
        .firstOrNull;
    
    if (lastOilChange != null) {
      final mileageDiff = bike.currentMileage - lastOilChange.mileage;
      
      if (mileageDiff >= 3000) {
        // 即座に通知を表示
        await showImmediateNotification(
          title: 'オイル交換が必要です',
          body: '前回から${mileageDiff}km走行しました',
        );
      }
    }
  }
}
```

### 対策3: ホーム画面でのリマインダー表示

```dart
// ホーム画面のウィジェット
Widget build(BuildContext context) {
  return Column(
    children: [
      // メンテナンス予定カード
      if (needsOilChange)
        MaintenanceAlertCard(
          icon: Icons.warning,
          title: 'オイル交換が必要です',
          description: '前回から3,200km走行',
          onTap: () => navigateToMaintenanceRecord(),
        ),
      
      // 次回メンテナンスまでの距離
      NextMaintenanceCard(
        category: 'タイヤ交換',
        remainingMileage: 2500, // あと2500km
        progress: 0.75, // 75%完了
      ),
    ],
  );
}
```

---

## 8. まとめ

### Phase 1 の通知システム

**採用する方式:**
```yaml
ローカル通知（日付ベース）:
  ✅ 確実に届く
  ✅ 完全無料
  ✅ バッテリー消費なし
  ✅ 追加権限不要
  
走行距離の扱い:
  ✅ 日付ベースに変換（3ヶ月 = 約3000km）
  ✅ ホーム画面でリマインダー表示
  ✅ アプリ起動時に自動チェック
```

**採用しない方式:**
```yaml
FCM（リモート通知）:
  ❌ Phase 1 では不要
  → Phase 2 以降で検討

GPS自動追跡:
  ❌ バッテリー消費が激しい
  ❌ プライバシーの問題
  ❌ 位置情報権限が必要
```

### 開発の優先順位

1. **必須（Week 5）:**
   - ローカル通知の基本実装
   - 日付ベースの通知予約
   - iOS での動作確認

2. **必須（Week 6）:**
   - Android 対策実装
   - WorkManager バックアップ
   - バッテリー最適化除外の案内

3. **推奨（Week 6）:**
   - ホーム画面リマインダー
   - アプリ起動時チェック
   - 通知設定画面

4. **オプション（Phase 2）:**
   - ウィジェット実装
   - FCM 統合
   - 高度な通知機能

**このアプローチで、シンプルかつ確実な通知システムが完成します！** 🎯
