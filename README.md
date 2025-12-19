# バイクメンテナンス管理アプリ

バイクのメンテナンス記録を管理し、定期的なメンテナンスを忘れないようにローカル通知でリマインドするモバイルアプリケーション。

## 特徴

- 📱 **クロスプラットフォーム**: iOS/Android両対応
- 🏍️ **複数バイク管理**: 何台でもバイクを登録可能
- 📝 **メンテナンス記録**: 日付、金額、メモ、画像を記録
- 📊 **費用集計**: 日/月/年別の集計とグラフ表示
- 🔔 **ローカル通知**: 定期メンテナンスのリマインダー
- 💰 **完全無料**: Supabase無料プランで運用可能

## 技術スタック

- **フロントエンド**: Flutter
- **バックエンド**: Supabase
  - PostgreSQL Database
  - Authentication
  - Storage
- **通知**: ローカル通知 (FCM不要)
- **状態管理**: Riverpod
- **ルーティング**: go_router

## セットアップ

### 前提条件

- Flutter SDK (最新安定版)
- Dart
- Android Studio または Xcode (各プラットフォーム用)

### Flutterのインストール

```bash
# macOS
brew install flutter

# または公式サイトからダウンロード
# https://flutter.dev/docs/get-started/install
```

### プロジェクトのセットアップ

1. **リポジトリのクローン**

```bash
git clone <repository-url>
cd motor_mentain
```

2. **依存関係のインストール**

```bash
flutter pub get
```

3. **Supabaseのセットアップ**

詳細は [SUPABASE_SETUP.md](./SUPABASE_SETUP.md) を参照してください。

4. **環境変数の設定**

`.env`ファイルを作成し、Supabaseの認証情報を設定:

```env
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_supabase_anon_key
```

5. **アプリの実行**

```bash
# デバイス確認
flutter devices

# iOS
flutter run -d ios

# Android
flutter run -d android
```

## プロジェクト構造

```
lib/
├── main.dart                 # エントリーポイント
├── core/                     # コア機能
│   ├── config/              # 設定
│   ├── services/            # サービス層
│   └── utils/               # ユーティリティ
├── models/                   # データモデル
│   ├── bike.dart
│   ├── maintenance_category.dart
│   ├── maintenance_record.dart
│   └── maintenance_image.dart
├── features/                 # 機能別モジュール
│   ├── auth/                # 認証
│   ├── bikes/               # バイク管理
│   ├── maintenance/         # メンテナンス記録
│   ├── statistics/          # 集計
│   └── settings/            # 設定
└── shared/                   # 共通ウィジェット
    ├── widgets/
    └── themes/
```

## 主要機能

### 1. ユーザー認証
- メール/パスワードでサインアップ・ログイン
- パスワードリセット
- セッション管理

### 2. バイク管理
- バイクの登録・編集・削除
- バイク画像のアップロード
- 複数台のバイク管理

### 3. メンテナンス記録
- メンテナンス実施記録の作成・編集・削除
- 複数画像の添付
- カテゴリ別の管理
- フィルタリング・ソート機能

### 4. 費用集計
- 日別・月別・年別の集計
- カテゴリ別の内訳
- グラフ表示（円グラフ・棒グラフ）

### 5. 通知システム
- ローカル通知による定期メンテナンスリマインダー
- カテゴリごとの通知間隔設定
- iOS: 99-100%の配信率
- Android: WorkManagerによるバックアップ

## データベース

Supabaseで以下のテーブルを使用:

- `bikes`: バイク情報
- `maintenance_categories`: メンテナンスカテゴリ
- `maintenance_records`: メンテナンス記録
- `maintenance_images`: メンテナンス画像
- `scheduled_notifications`: 予約通知

詳細なスキーマは [supabase/setup_database.sql](./supabase/setup_database.sql) を参照。

## 開発

### コード生成

```bash
# モデルクラスの生成（必要に応じて）
flutter pub run build_runner build
```

### テスト

```bash
# すべてのテスト実行
flutter test

# カバレッジ付き
flutter test --coverage
```

### ビルド

```bash
# Android APK
flutter build apk --release

# iOS IPA
flutter build ios --release
```

## 運用コスト

- **Supabase**: ¥0/月 (無料プラン)
  - Database: 500MB
  - Storage: 1GB
  - Authentication: 50,000 MAU
- **アプリストア登録費**:
  - iOS: $99/年
  - Android: $25 (初回のみ)

**合計**: 約¥15,000〜¥20,000/年

## Phase 1 スコープ

✅ **含まれる機能**
- 基本的なメンテナンス記録
- 複数バイクの管理
- 日/月/年単位での金額集計
- ローカル通知によるメンテナンスリマインダー
- ユーザー認証とデータ同期

❌ **Phase 1 には含まれない機能**
- プッシュ通知（FCM）
- ショップとの連携
- ソーシャル機能
- リコール情報配信
- 給油・燃費管理

## ライセンス

MIT License

## 参考

- [Flutter公式ドキュメント](https://flutter.dev/docs)
- [Supabase公式ドキュメント](https://supabase.com/docs)
- [プロジェクト仕様書](./doc/)
