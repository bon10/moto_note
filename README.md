# MotoNote

バイクのメンテナンス記録と走った経路を残し、走行距離に応じてメンテナンスをリマインドするモバイルアプリ（iOS / Android）。

データはすべて端末内に保存し、アカウント登録もない。ユーザー個人を特定できる情報を本アプリのサーバーに持たないための方針で、詳細は [doc/07_requirements_revision.md](doc/07_requirements_revision.md) にまとめている。

## 目指す機能

- **メンテナンス**：オイル交換・タイヤ交換などのテンプレートを用意し、走行距離に応じてリマインドする
- **カスタム記録**：日時・パーツ名・感想を記録する
- **燃費**：給油を記録して平均燃費と推移を表示し、燃調やマフラー交換などの記録の前後で燃費を比べる
- **移動ログ**：オフラインでも GPS で経路を記録・集計し、区間ごとに感想を付ける。年間の経路を地図にまとめて表示する
- **自分だけが見られる仕組み**：端末の生体認証（Face ID・指紋）でアプリをロックする

## 現在の実装状況

| 機能 | 状況 |
|---|---|
| バイク管理（登録・編集・削除・画像） | 実装済み。端末内 DB と端末内の画像フォルダに保存する |
| メンテナンス記録（カスタム記録を含む） | 実装済み。日付・項目・走行距離・ショップ / セルフ・費用・感想を記録する。カスタム項目ではパーツ名も入力する |
| 次回メンテナンスの表示と通知 | 実装済み。項目ごとの距離・期間の間隔から次回時期を求め、バイク詳細に表示する。期間は次回の日付に通知を予約し、距離は走行距離が更新されて超えた時点で通知する |
| 給油記録と燃費 | 実装済み。日付・走行距離・給油量・金額・満タンかどうかを記録する。満タンから次の満タンまでを 1 区間として燃費を求め、平均燃費・推移のグラフ・メンテナンス記録の前後の比較を表示する。給油時の走行距離でバイクの走行距離も更新する |
| メンテナンス項目の設定 | 実装済み（設定 → メンテナンス項目）。項目の追加・削除と間隔の変更 |
| 集計 | 画面の枠のみ |
| 移動ログ・アプリロック | 未着手。走行距離は今はバイクと記録に手入力した値を使う |

以前は Supabase をバックエンドにし、メールアドレス・ソーシャルログインでログインする構成だった。2026-11-30 にやめた経緯と当時のファイルは [archive/supabase/](archive/supabase/README.md) に残している。

## 技術スタック

- **アプリ**：Flutter
- **端末内データベース**：SQLite（[drift](https://drift.simonbinder.eu/)）
- **状態管理**：Riverpod
- **ルーティング**：go_router
- **グラフ**：[fl_chart](https://pub.dev/packages/fl_chart)
- **通知**：ローカル通知（flutter_local_notifications。Android は WorkManager を併用）

## はじめかた

前提：Flutter SDK 3.38 以上、Xcode（iOS）

```bash
flutter pub get
```

### iOS シミュレーターで起動する

起動先のシミュレーターを指定して起動する。

```bash
LANG=en_US.UTF-8 flutter run -d "iPhone 17"
```

- `LANG=en_US.UTF-8` は、ターミナルの文字コードが UTF-8 でない場合に必要。CocoaPods が `Unicode Normalization not appropriate for ASCII-8BIT` で止まるため
- シミュレーターの iOS は、Xcode と同じ世代のものを使う。Xcode 27 と iOS 17.4 のシミュレーターの組み合わせでは、タップやホームボタンの操作がシミュレーターに届かなかった。新しい iOS のシミュレーターは `xcodebuild -downloadPlatform iOS` で追加できる
- `flutter build ios --simulator` は、Flutter 3.38.5 と Xcode 27 の組み合わせでは「Flutter.framework に arm64 x86_64 が含まれていない」というエラーで失敗する（原因は未確認）。`flutter run -d` で起動中のシミュレーターに直接入れる場合は起きない

iOS の対象バージョンは 15.0 以上。Xcode 27 が、iOS 15.0 より古い OS を対象にしたビルドを受け付けないため。

### Android

まだ `android/` フォルダがない。動かすときは初回だけ生成する。

```bash
flutter create --platforms=android .
```

### Web

Web（Chrome）では動かない。端末内 DB の Web 用設定をしていないため。

開発時の手順（コード生成・テストなど）は [DEVELOPMENT.md](DEVELOPMENT.md) を参照。

## ドキュメント

- [doc/07_requirements_revision.md](doc/07_requirements_revision.md)：現在の要件と方針
- `doc/00`〜`06`：初期の Phase 1 設計資料。Supabase 前提の部分は現在の方針と異なる（違いは doc/07 の「既存資料との違い」に記載）

## ライセンス

MIT License
