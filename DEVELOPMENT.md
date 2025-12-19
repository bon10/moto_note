# 開発ガイド

## プロジェクト構造

```
motor_mentain/
├── lib/
│   ├── main.dart                    # アプリのエントリーポイント
│   ├── core/                        # コア機能
│   │   ├── config/                  # 設定
│   │   │   └── supabase_config.dart # Supabase設定
│   │   ├── services/                # サービス層
│   │   │   └── notification_service.dart # 通知サービス
│   │   └── utils/                   # ユーティリティ
│   ├── models/                      # データモデル
│   │   ├── bike.dart
│   │   ├── maintenance_category.dart
│   │   ├── maintenance_record.dart
│   │   └── maintenance_image.dart
│   ├── features/                    # 機能別モジュール
│   │   ├── auth/                    # 認証
│   │   │   ├── screens/
│   │   │   │   ├── login_screen.dart
│   │   │   │   └── signup_screen.dart
│   │   │   └── providers/
│   │   ├── bikes/                   # バイク管理
│   │   │   ├── screens/
│   │   │   │   └── bike_list_screen.dart
│   │   │   └── providers/
│   │   ├── maintenance/             # メンテナンス記録
│   │   │   ├── screens/
│   │   │   └── providers/
│   │   ├── statistics/              # 集計
│   │   │   ├── screens/
│   │   │   └── providers/
│   │   └── settings/                # 設定
│   │       ├── screens/
│   │       └── providers/
│   └── shared/                      # 共通ウィジェット
│       ├── widgets/
│       └── themes/
│           └── app_theme.dart       # アプリテーマ
├── supabase/
│   └── setup_database.sql           # データベースセットアップSQL
├── doc/                             # プロジェクトドキュメント
├── pubspec.yaml                     # パッケージ依存関係
├── .env.example                     # 環境変数サンプル
├── .gitignore
├── README.md
├── SUPABASE_SETUP.md
└── DEVELOPMENT.md                   # このファイル
```

## セットアップ手順

### 1. Flutterのインストール

```bash
# macOS
brew install flutter

# または公式サイトからダウンロード
# https://flutter.dev/docs/get-started/install
```

### 2. プロジェクトのクローン

```bash
git clone <repository-url>
cd motor_mentain
```

### 3. 依存関係のインストール

```bash
flutter pub get
```

### 4. Supabaseのセットアップ

[SUPABASE_SETUP.md](./SUPABASE_SETUP.md) を参照してSupabaseプロジェクトを作成し、データベースをセットアップしてください。

### 5. 環境変数の設定

`.env.example`をコピーして`.env`を作成:

```bash
cp .env.example .env
```

`.env`ファイルを編集してSupabaseの認証情報を設定:

```env
SUPABASE_URL=https://xxxxx.supabase.co
SUPABASE_ANON_KEY=eyJhbGc...
```

### 6. アプリの実行

```bash
# デバイス確認
flutter devices

# iOS
flutter run -d ios

# Android
flutter run -d android
```

## 開発フロー

### Phase 1: 基本機能の実装（現在）

- [x] プロジェクトセットアップ
- [x] データベース設計
- [x] 認証機能（ログイン・サインアップ）
- [ ] バイク管理機能
- [ ] メンテナンス記録機能
- [ ] 集計機能
- [ ] 通知システム
- [ ] 設定画面

### Phase 2: 拡張機能（将来）

- [ ] FCM（Firebase Cloud Messaging）
- [ ] ショップ連携
- [ ] ソーシャル機能
- [ ] リコール情報配信
- [ ] 給油・燃費管理

## コーディング規約

### Dartコーディングスタイル

- [Effective Dart](https://dart.dev/guides/language/effective-dart)に従う
- `flutter analyze`でコード品質をチェック
- `dart format`でコードをフォーマット

### ファイル命名規則

- ファイル名: `snake_case.dart`
- クラス名: `PascalCase`
- 変数・関数名: `camelCase`
- 定数: `UPPER_SNAKE_CASE`

### コメント

- パブリックAPIには必ずドキュメントコメントを記述
- 複雑なロジックには説明コメントを追加
- TODOコメントには担当者と期限を明記

```dart
/// ユーザーをログインさせる
///
/// [email] ユーザーのメールアドレス
/// [password] ユーザーのパスワード
///
/// 成功時は[User]オブジェクトを返す
/// 失敗時は[AuthException]をスロー
Future<User> login(String email, String password) async {
  // TODO(username): エラーハンドリングを改善 (2024-12-10)
  ...
}
```

## テスト

### ユニットテスト

```bash
flutter test
```

### ウィジェットテスト

```bash
flutter test test/widgets/
```

### 統合テスト

```bash
flutter test integration_test/
```

## ビルド

### デバッグビルド

```bash
# Android
flutter build apk --debug

# iOS
flutter build ios --debug
```

### リリースビルド

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

## トラブルシューティング

### Flutterのバージョン確認

```bash
flutter --version
flutter doctor
```

### 依存関係の問題

```bash
flutter clean
flutter pub get
```

### iOS Podの問題

```bash
cd ios
pod install
cd ..
```

### Android Gradleの問題

```bash
cd android
./gradlew clean
cd ..
```

## デバッグ

### ログ出力

```dart
import 'dart:developer' as developer;

developer.log('Debug message', name: 'MyApp');
```

### Supabaseのデバッグ

```dart
// Supabaseクライアントのログを有効化
Supabase.initialize(
  url: SupabaseConfig.url,
  anonKey: SupabaseConfig.anonKey,
  debug: true, // デバッグモード
);
```

## パフォーマンス最適化

### 画像の最適化

- 画像は自動的に圧縮・リサイズされます
- サムネイルは300x300pxで生成
- フルサイズは最大1920pxにリサイズ

### データベースクエリの最適化

- 必要なカラムのみ選択
- インデックスを活用
- ページネーションを実装

### 通知の最適化

- iOS: 自動的に最適化済み
- Android: WorkManagerでバックアップ

## セキュリティ

### 環境変数の管理

- `.env`ファイルは絶対にGitにコミットしない
- CI/CDでは環境変数を設定

### APIキーの保護

- Supabase Anon Keyは公開しても安全（RLSで保護）
- Service Role Keyは絶対に公開しない

### Row Level Security (RLS)

- すべてのテーブルでRLSを有効化
- ユーザーは自分のデータのみアクセス可能

## デプロイ

### App Store（iOS）

1. Apple Developer Programに登録
2. App Store Connectでアプリを作成
3. Xcodeでアーカイブ
4. App Store Connectにアップロード

### Google Play Store（Android）

1. Google Play Consoleでアプリを作成
2. リリースビルドを作成
3. Google Play Consoleにアップロード

## 参考リンク

- [Flutter公式ドキュメント](https://flutter.dev/docs)
- [Dart公式ドキュメント](https://dart.dev/guides)
- [Supabase公式ドキュメント](https://supabase.com/docs)
- [Riverpod公式ドキュメント](https://riverpod.dev/)
- [Material Design](https://m3.material.io/)

## サポート

問題が発生した場合は、以下を確認してください:

1. `flutter doctor`でFlutter環境を確認
2. Supabaseのダッシュボードでデータベース・認証を確認
3. ログを確認してエラーメッセージを特定
4. GitHubのIssuesで既知の問題を検索

## ライセンス

MIT License
