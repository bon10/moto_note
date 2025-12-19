# ローカル開発環境セットアップガイド

このガイドでは、Supabaseをローカル環境で動かしてFlutterアプリを検証する方法を説明します。

## 前提条件

### 必須ソフトウェア

1. **Docker Desktop** (または互換性のあるコンテナランタイム)
   - [Docker Desktop](https://www.docker.com/products/docker-desktop/) - macOS/Windows推奨
   - [OrbStack](https://orbstack.dev/) - macOS代替（軽量）
   - [Rancher Desktop](https://rancherdesktop.io/) - 代替オプション

2. **Supabase CLI**
   - Homebrewでインストール（macOS推奨）:
     ```bash
     brew install supabase/tap/supabase
     ```
   - npmでインストール:
     ```bash
     npm install supabase --save-dev
     ```

3. **Flutter SDK**
   - [Flutter公式サイト](https://flutter.dev/docs/get-started/install)からインストール

### Dockerの確認

```bash
docker --version
docker compose version
```

Dockerが動作していることを確認してください。

## クイックスタート

### 1. Supabaseローカルサービスの起動

プロジェクトルートで以下を実行:

```bash
# ローカルSupabaseを起動（初回は数分かかります）
supabase start
```

初回起動時、以下のDockerイメージがダウンロードされます:
- PostgreSQL (データベース)
- GoTrue (認証)
- PostgREST (REST API)
- Realtime (WebSocket)
- Storage (ファイルストレージ)
- Studio (管理UI)
- Inbucket (メールテスト用)

### 2. ローカル接続情報の確認

起動完了後、以下のコマンドで接続情報を確認:

```bash
supabase status
```

出力例:
```
         API URL: http://127.0.0.1:54321
     GraphQL URL: http://127.0.0.1:54321/graphql/v1
  S3 Storage URL: http://127.0.0.1:54321/storage/v1/s3
          DB URL: postgresql://postgres:postgres@127.0.0.1:54322/postgres
      Studio URL: http://127.0.0.1:54323
    Inbucket URL: http://127.0.0.1:54324
      JWT secret: super-secret-jwt-token-with-at-least-32-characters-long
        anon key: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
service_role key: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
   S3 Access Key: 625729a08b95bf1b7ff351a663f3a23c
   S3 Secret Key: 850181e4652dd023b7a98c58ae0d2d34bd487ee0cc3254aed6eda37307425907
       S3 Region: local
```

### 3. 環境変数の設定

プロジェクトでは`flutter_dotenv`を使用して環境変数を管理しています。

**環境別ファイル:**
- `.env.development` - ローカル開発用（Gitにコミット可）
- `.env.production` - 本番用（Gitにコミット不可）

ローカル開発の場合、`.env.development`はデフォルト値が設定済みです:

```env
# 開発環境用（ローカルSupabase）
SUPABASE_URL=http://127.0.0.1:54321
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

`supabase status`の出力でanon keyが異なる場合は更新してください。

**本番環境の設定:**
```bash
cp .env.production.example .env.production
# .env.productionを編集してSupabase Cloudの認証情報を設定
```

### 4. データベースのセットアップ

SQLファイルを使ってテーブルを作成:

```bash
# Supabase Studio (http://127.0.0.1:54323) のSQL Editorを使用
# または、psqlコマンドで直接実行:
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres -f supabase/setup_database.sql
```

### 5. Flutterアプリの起動

```bash
# 依存関係のインストール
flutter pub get

# アプリの起動（ローカル環境変数を使用）
flutter run
```

## サービス一覧

| サービス | URL | 説明 |
|---------|-----|------|
| API | http://127.0.0.1:54321 | REST/GraphQL API |
| Studio | http://127.0.0.1:54323 | 管理UI（ブラウザ） |
| Inbucket | http://127.0.0.1:54324 | メールテスト（認証メール確認） |
| PostgreSQL | 127.0.0.1:54322 | データベース直接接続 |

## よく使うコマンド

```bash
# Supabaseの起動
supabase start

# Supabaseの停止
supabase stop

# Supabaseの状態確認
supabase status

# データベースをリセット（全データ削除）
supabase db reset

# マイグレーションの作成
supabase migration new <migration_name>

# マイグレーションの適用
supabase db push

# ログの確認
supabase logs
```

## Flutterアプリでの環境切り替え

### 開発環境（デフォルト）

```bash
flutter run
```

自動的に`.env.development`が読み込まれ、ローカルSupabaseに接続します。

### 本番環境

```bash
flutter run --dart-define=ENV=production
```

`.env.production`が読み込まれ、Supabase Cloudに接続します。

### 仕組み

`lib/main.dart`で環境変数ファイルを切り替えています:

```dart
// --dart-define=ENV=production で本番用に切り替え可能
await dotenv.load(fileName: _getEnvFileName());
```

`lib/core/config/supabase_config.dart`で値を取得:

```dart
static String get url => dotenv.env['SUPABASE_URL'] ?? '';
static String get anonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';
```

## トラブルシューティング

### Dockerが起動していない

```
Error: Cannot connect to Docker daemon
```

**解決策**: Docker Desktopを起動してください。

### ポートが使用中

```
Error: port 54321 is already in use
```

**解決策**:
```bash
# 使用中のプロセスを確認
lsof -i :54321

# または別のポートを使用（config.tomlで変更）
```

### データベース接続エラー

```
Error: connection refused
```

**解決策**:
```bash
# Supabaseが正常に起動しているか確認
supabase status

# 再起動
supabase stop && supabase start
```

### マイグレーションエラー

```bash
# データベースをリセット
supabase db reset

# または手動でSQLを実行
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres
```

### コンテナのログ確認

```bash
# 全サービスのログ
docker logs supabase_db_motor_mentain

# または
supabase logs --follow
```

## 本番環境との違い

| 項目 | ローカル | 本番（Supabase Cloud） |
|------|---------|----------------------|
| URL | http://127.0.0.1:54321 | https://xxxxx.supabase.co |
| メール | Inbucket（テスト用） | 実際に送信される |
| SSL | なし | あり |
| パフォーマンス | 開発機依存 | スケーラブル |

## ローカル開発のメリット

1. **オフライン開発**: インターネット接続不要
2. **高速**: ネットワーク遅延なし
3. **無制限**: APIコール制限なし
4. **安全**: 本番データに影響なし
5. **デバッグ**: 詳細なログアクセス

## 参考リンク

- [Supabase CLI公式ドキュメント](https://supabase.com/docs/guides/local-development)
- [Supabase Self-Hosting with Docker](https://supabase.com/docs/guides/self-hosting/docker)
- [Flutter × Supabase公式ガイド](https://supabase.com/docs/guides/getting-started/quickstarts/flutter)
