# 技術スタック

## アーキテクチャ概要
```
[Flutter App (iOS/Android)]
        ↓
[Supabase Backend]
├─ Authentication (ユーザー認証)
├─ PostgreSQL Database (データ永続化)
└─ Storage (画像保存)
```

## フロントエンド

### フレームワーク
- **Flutter** (最新安定版)
  - 理由: iOS/Android両対応、開発効率が高い、UIの一貫性

### 主要パッケージ
```yaml
dependencies:
  # Supabase
  supabase_flutter: ^2.0.0
  
  # ローカル通知
  flutter_local_notifications: ^17.0.0
  timezone: ^0.9.0
  
  # バッテリー最適化設定（Android用）
  disable_battery_optimization: ^1.1.1
  
  # WorkManager（通知バックアップ用）
  workmanager: ^0.5.2
  
  # 状態管理
  riverpod: ^2.4.0  # または provider, bloc など
  
  # ローカルストレージ
  shared_preferences: ^2.2.0
  hive: ^2.2.3  # オフライン対応用
  
  # UI/UX
  intl: ^0.18.0  # 日付フォーマット
  image_picker: ^1.0.0  # 画像選択
  flutter_image_compress: ^2.1.0  # 画像圧縮
  cached_network_image: ^3.3.0  # 画像キャッシュ
  
  # ユーティリティ
  uuid: ^4.0.0
  path_provider: ^2.1.0
```

## バックエンド

### BaaS (Backend as a Service)
- **Supabase** (無料プラン)

### 無料枠の詳細
```yaml
Database:
  容量: 500MB
  十分な理由: メンテナンス記録は主にテキスト、画像は圧縮

Authentication:
  ユーザー数: 50,000 MAU (月間アクティブユーザー)
  十分な理由: 個人開発の範囲内

Storage:
  容量: 1GB
  十分な理由: 画像圧縮により数百〜数千枚保存可能

API Requests:
  制限: 無制限
  
プロジェクト数:
  制限: 2つまで無料
```

### データベース: PostgreSQL
- Row Level Security (RLS) によるデータ分離
- リアルタイム同期対応
- トランザクション対応

## インフラ・ホスティング

### アプリ配信
- **iOS**: App Store
- **Android**: Google Play Store

### バックエンド
- Supabase (フルマネージド)
  - サーバー管理不要
  - 自動バックアップ
  - SSL/TLS対応

## 通知システム

### ローカル通知
```yaml
iOS:
  実装: flutter_local_notifications
  配信率: 99-100%
  確実性: 非常に高い

Android:
  実装: flutter_local_notifications + WorkManager
  配信率: 90-95% (最適化設定後)
  確実性: 高い
  
バックアップ:
  WorkManager による定期チェック
  1日1回の自動チェック
```

## 開発環境

### 必須ツール
- Flutter SDK (最新安定版)
- Dart (Flutter付属)
- Android Studio または VS Code
- Xcode (iOS開発の場合)

### 推奨設定
```bash
# Flutter設定
flutter channel stable
flutter upgrade

# デバイス設定
flutter devices
```

## セキュリティ

### 認証
- Supabase Authentication
  - Email/Password認証
  - セッション管理
  - 自動トークンリフレッシュ

### データ保護
- Row Level Security (RLS)
  - ユーザーは自分のデータのみアクセス可能
- SSL/TLS通信
- 画像アップロード時のバリデーション

## 開発コスト

### 初期費用
- ¥0 (完全無料)

### 運用コスト（Phase 1）
- Supabase: ¥0/月 (無料プラン)
- アプリストア登録費:
  - iOS: $99/年
  - Android: $25 (初回のみ)

### 総計（1年目）
- 約 ¥15,000〜¥20,000 (アプリストア登録費のみ)
- サーバー費用: ¥0

## スケーラビリティ（将来の拡張性）

### 無料枠を超えた場合
```yaml
Supabase Pro プラン: $25/月
  Database: 8GB
  Storage: 100GB
  十分なユーザー数に対応可能
```

### Phase 2以降の拡張
- FCM追加: 無料
- 機能追加: 開発工数のみ
- サーバーレスなので急激なトラフィック増にも対応
