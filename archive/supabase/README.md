# Supabase 構成（廃止済み）

本アプリは当初、Supabase をバックエンドにしていた。2026-11-30 に Supabase の利用をやめ、データを端末内だけに保存する構成へ切り替えた。
このディレクトリには、Supabase 構成で使っていた設定ファイルと手順書を、経緯の記録として残している。**現在のアプリからは参照していない。**

## 経緯

| 時期 | 出来事 |
|---|---|
| 2025-12-19 | 初期実装をコミット（`ffa168e`）。Supabase の Database・Auth・Storage を使い、ローカル開発は Supabase CLI と Docker で行う構成 |
| 2025-12〜2026-01 | Web（Chrome）での動作確認中に、サインアップで `PKCE flow is not supported on signups with autoconfirm enabled` が出た（[pkce_signup_error.png](pkce_signup_error.png)、2026-01-30）。対策として `supabase/config.toml` の `[auth.email] enable_confirmations` を `false` から `true` に変え、`project_id` を追加した。この変更はコミットされないまま作業が止まり、エラーが解消したかは確認されていない |
| 2026-11-30 | 要件を見直し、Supabase をやめると決めた |

### やめた理由
- 移動ログ（GPS）を記録する要件が加わり、ユーザー個人を特定できる情報（位置情報・メールアドレス等）を本アプリのサーバーに持たない方針にしたため
- 移動ログはオフラインでも記録できる必要があり、端末内に保存する構成のほうが素直なため

詳細は [doc/07_requirements_revision.md](../../doc/07_requirements_revision.md) を参照。

## このディレクトリの中身

| パス | 内容 |
|---|---|
| `supabase/` | Supabase CLI のローカル開発設定（`config.toml`）とテーブル定義（`setup_database.sql`） |
| `infra/README.md` | ローカル Supabase（Docker）での検証手順 |
| `SUPABASE_SETUP.md` | Supabase Cloud のプロジェクト作成手順 |
| `OAUTH_SETUP.md` | Google・Apple 等のソーシャルログインの設定手順 |
| `android_manifest_deeplink.xml` / `ios_info_plist_deeplink.xml` | OAuth ログイン後にアプリへ戻るためのディープリンク設定の断片 |
| `.env.example`、`.env.production.example` | Supabase の接続先 URL と anon key のひな形。値の入った `.env.development` も以前はコミットされていたが、秘密情報を入れるファイルのため 2026-11-30 に履歴から削除した |
| `pkce_signup_error.png` | 上記のサインアップエラーのスクリーンショット |

## 削除したアプリのコード

Supabase に依存していた次の Dart コードは、このディレクトリには置かずに削除した。中身はコミット `ffa168e` から参照できる。

- `lib/features/auth/screens/login_screen.dart`、`signup_screen.dart`（ログイン・サインアップ画面）
- `lib/core/providers/auth_provider.dart`（ログイン状態の管理）
- `lib/core/config/supabase_config.dart`（接続設定の読み込み）
- `lib/core/services/storage_service.dart`（Supabase Storage への画像アップロード）

```bash
git show ffa168e:lib/features/auth/screens/login_screen.dart
```

## 再び使う可能性
[doc/07_requirements_revision.md](../../doc/07_requirements_revision.md) の「データの受け渡し」（後回しにした機能）では、暗号化したデータの一時置き場として Supabase Storage を候補に挙げている。その場合も、アカウント・ログインは作らない前提である。
