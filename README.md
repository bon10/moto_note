# バイクメンテナンス管理アプリ

バイクのメンテナンス記録と走った経路を残し、走行距離に応じてメンテナンスをリマインドするモバイルアプリ（iOS / Android）。

データはすべて端末内に保存し、アカウント登録もない。ユーザー個人を特定できる情報を本アプリのサーバーに持たないための方針で、詳細は [doc/07_requirements_revision.md](doc/07_requirements_revision.md) にまとめている。

## 目指す機能

- **メンテナンス**：オイル交換・タイヤ交換などのテンプレートを用意し、走行距離に応じてリマインドする
- **カスタム記録**：日時・パーツ名・感想を記録する
- **移動ログ**：オフラインでも GPS で経路を記録・集計し、区間ごとに感想を付ける。年間の経路を地図にまとめて表示する
- **自分だけが見られる仕組み**：端末の生体認証（Face ID・指紋）でアプリをロックする

## 現在の実装状況

| 機能 | 状況 |
|---|---|
| バイク管理（登録・編集・削除・画像） | 実装済み。端末内 DB と端末内の画像フォルダに保存する |
| メンテナンス記録 | 画面の枠のみ（「実装予定」と表示） |
| 集計 | 画面の枠のみ |
| 設定（通知・カテゴリ管理・アカウント） | 画面の枠のみ |
| 通知 | 起動時の初期化（権限リクエスト等）のみ。通知を予約する画面はまだない |
| カスタム記録・移動ログ・アプリロック | 未着手 |

以前は Supabase をバックエンドにし、メールアドレス・ソーシャルログインでログインする構成だった。2026-11-30 にやめた経緯と当時のファイルは [archive/supabase/](archive/supabase/README.md) に残している。

## 技術スタック

- **アプリ**：Flutter
- **端末内データベース**：SQLite（[drift](https://drift.simonbinder.eu/)）
- **状態管理**：Riverpod
- **ルーティング**：go_router
- **通知**：ローカル通知（flutter_local_notifications。Android は WorkManager を併用）

## はじめかた

前提：Flutter SDK、Xcode（iOS）または Android Studio（Android）

```bash
flutter pub get
```

このリポジトリには、まだ `ios/` と `android/` のプラットフォーム用フォルダがない。初回だけ生成する。

```bash
flutter create --platforms=ios,android .
```

起動する。

```bash
flutter run
```

Web（Chrome）では動かない。端末内 DB の Web 用設定をしていないため。

開発時の手順（コード生成・テストなど）は [DEVELOPMENT.md](DEVELOPMENT.md) を参照。

## ドキュメント

- [doc/07_requirements_revision.md](doc/07_requirements_revision.md)：現在の要件と方針
- `doc/00`〜`06`：初期の Phase 1 設計資料。Supabase 前提の部分は現在の方針と異なる（違いは doc/07 の「既存資料との違い」に記載）

## ライセンス

MIT License
