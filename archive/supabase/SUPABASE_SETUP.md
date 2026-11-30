# Supabase セットアップガイド

このガイドでは、バイクメンテナンス管理アプリのバックエンドとしてSupabaseを設定する手順を説明します。

## 1. Supabaseプロジェクトの作成

### 1.1 アカウント作成

1. [Supabase](https://supabase.com/)にアクセス
2. 「Start your project」をクリック
3. GitHubアカウントでサインアップ（推奨）

### 1.2 新規プロジェクト作成

1. ダッシュボードで「New Project」をクリック
2. 以下の情報を入力:
   - **Name**: `motor-mentain` (任意)
   - **Database Password**: 強力なパスワードを生成（保存しておく）
   - **Region**: `Northeast Asia (Tokyo)` (日本の場合)
   - **Pricing Plan**: `Free` を選択

3. 「Create new project」をクリック
4. プロジェクトの準備が完了するまで1〜2分待つ

## 2. データベースのセットアップ

### 2.1 SQLエディタでテーブル作成

1. 左サイドバーから「SQL Editor」を選択
2. 「New query」をクリック
3. `supabase/setup_database.sql`の内容をコピー&ペースト
4. 「Run」をクリックしてSQLを実行

### 2.2 テーブルの確認

1. 左サイドバーから「Table Editor」を選択
2. 以下のテーブルが作成されていることを確認:
   - `bikes`
   - `maintenance_categories`
   - `maintenance_records`
   - `maintenance_images`
   - `scheduled_notifications`

### 2.3 初期データの確認

`maintenance_categories`テーブルに初期カテゴリが挿入されていることを確認:
- オイル交換
- オイルフィルター交換
- エアクリーナー交換
- プラグ交換
- チェーン清掃・注油
- タイヤ交換（前/後）
- ブレーキパッド交換（前/後）
- バッテリー交換
- 冷却水交換
- 車検
- 法定点検
- その他

## 3. Storageの設定

### 3.1 バケットの作成

1. 左サイドバーから「Storage」を選択
2. 「Create a new bucket」をクリック

#### bikesバケット
- **Name**: `bikes`
- **Public bucket**: OFF（プライベート）
- 「Create bucket」をクリック

#### maintenanceバケット
- **Name**: `maintenance`
- **Public bucket**: OFF（プライベート）
- 「Create bucket」をクリック

### 3.2 Storageポリシーの設定

1. `bikes`バケットを選択
2. 「Policies」タブを開く
3. 「New Policy」をクリック

#### アップロードポリシー

```sql
CREATE POLICY "Users can upload their bike images"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'bikes' AND
  (storage.foldername(name))[1] = auth.uid()::text
);
```

#### 閲覧ポリシー

```sql
CREATE POLICY "Users can view their bike images"
ON storage.objects FOR SELECT
USING (
  bucket_id = 'bikes' AND
  (storage.foldername(name))[1] = auth.uid()::text
);
```

#### 削除ポリシー

```sql
CREATE POLICY "Users can delete their bike images"
ON storage.objects FOR DELETE
USING (
  bucket_id = 'bikes' AND
  (storage.foldername(name))[1] = auth.uid()::text
);
```

同様に`maintenance`バケットにも同じポリシーを設定（`bucket_id`を`'maintenance'`に変更）。

## 4. Authenticationの設定

### 4.1 Email認証の有効化

1. 左サイドバーから「Authentication」を選択
2. 「Providers」タブを開く
3. 「Email」が有効になっていることを確認（デフォルトで有効）

### 4.2 メール確認の無効化（開発用）

Phase 1では簡素化のため、メール確認を無効化します。

1. 「Settings」タブを開く
2. 「Email Auth」セクションで以下を設定:
   - **Enable email confirmations**: OFF

> ⚠️ **注意**: 本番環境ではメール確認を有効にすることを推奨します。

### 4.3 パスワードポリシー

デフォルトのパスワードポリシー（6文字以上）をそのまま使用します。

## 5. API認証情報の取得

### 5.1 プロジェクトURLとAPIキーの確認

1. 左サイドバーから「Settings」→「API」を選択
2. 以下の情報をコピー:
   - **Project URL**: `https://xxxxx.supabase.co`
   - **anon public**: `eyJhbGc...` (公開用APIキー)

### 5.2 環境変数の設定

プロジェクトルートに`.env`ファイルを作成:

```env
SUPABASE_URL=https://xxxxx.supabase.co
SUPABASE_ANON_KEY=eyJhbGc...
```

> ⚠️ **重要**: `.env`ファイルは`.gitignore`に追加してGitにコミットしないこと！

### 5.3 Flutterアプリでの設定

`lib/core/config/supabase_config.dart`で環境変数を読み込みます:

```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseConfig {
  static String get url => dotenv.env['SUPABASE_URL']!;
  static String get anonKey => dotenv.env['SUPABASE_ANON_KEY']!;
}
```

## 6. Row Level Security (RLS) の確認

すべてのテーブルでRLSが有効になっていることを確認:

1. 「Table Editor」で各テーブルを選択
2. 「RLS enabled」が✅になっていることを確認

### RLSポリシーの動作確認

各テーブルに以下のポリシーが設定されています:

- **SELECT**: ユーザーは自分のデータのみ閲覧可能
- **INSERT**: ユーザーは自分のデータのみ挿入可能
- **UPDATE**: ユーザーは自分のデータのみ更新可能
- **DELETE**: ユーザーは自分のデータのみ削除可能

## 7. データベース接続の確認

### 7.1 テスト用ユーザーの作成

1. 「Authentication」→「Users」を選択
2. 「Add user」→「Create new user」をクリック
3. テスト用のメールアドレスとパスワードを入力
4. 「Create user」をクリック

### 7.2 Flutterアプリでの接続テスト

アプリを起動してログインを試行:

```bash
flutter run
```

ログインが成功すれば、Supabaseの設定は完了です！

## 8. トラブルシューティング

### 接続エラー

**エラー**: `Invalid API key`
- **解決策**: `.env`ファイルのAPIキーが正しいか確認

**エラー**: `Failed to connect to Supabase`
- **解決策**: プロジェクトURLが正しいか確認、ネットワーク接続を確認

### RLSエラー

**エラー**: `new row violates row-level security policy`
- **解決策**: RLSポリシーが正しく設定されているか確認
- `auth.uid()`が正しく取得できているか確認

### Storageエラー

**エラー**: `Storage bucket not found`
- **解決策**: バケット名が正しいか確認（`bikes`, `maintenance`）

**エラー**: `Permission denied`
- **解決策**: Storageポリシーが正しく設定されているか確認

## 9. 無料プランの制限

Supabase無料プランの制限:

- **Database**: 500MB
- **Storage**: 1GB
- **Authentication**: 50,000 MAU
- **API Requests**: 無制限
- **Bandwidth**: 5GB/月

### 制限を超えた場合

- データベース容量を確認: `Settings` → `Database` → `Database size`
- ストレージ容量を確認: `Storage` → 各バケットのサイズ

必要に応じてProプラン($25/月)へのアップグレードを検討してください。

## 10. セキュリティのベストプラクティス

### 本番環境への移行時

1. **メール確認を有効化**
   - `Authentication` → `Settings` → `Enable email confirmations`: ON

2. **パスワードポリシーの強化**
   - 最小8文字以上
   - 英数字+記号を含む

3. **APIキーの管理**
   - `.env`ファイルをGitにコミットしない
   - CI/CDで環境変数を設定

4. **RLSポリシーの監査**
   - すべてのテーブルでRLSが有効
   - ポリシーが適切に設定されている

5. **定期的なバックアップ**
   - Supabaseの自動バックアップを確認
   - 必要に応じて手動バックアップ

## 完了！

これでSupabaseのセットアップは完了です。アプリ開発を開始できます！

問題が発生した場合は、[Supabase公式ドキュメント](https://supabase.com/docs)を参照してください。
