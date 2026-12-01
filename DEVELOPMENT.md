# 開発ガイド

## プロジェクト構造

```
moto_note/
├── lib/
│   ├── main.dart                     # エントリーポイント（画像保存先・通知の初期化）
│   ├── core/
│   │   ├── database/
│   │   │   ├── app_database.dart     # 端末内 DB のテーブル定義（drift）
│   │   │   └── app_database.g.dart   # 上記から生成されるコード（手で編集しない）
│   │   ├── providers/
│   │   │   └── database_provider.dart
│   │   ├── router/
│   │   │   └── app_router.dart       # 画面遷移の定義
│   │   ├── services/
│   │   │   ├── image_store.dart      # 画像の端末内保存
│   │   │   └── notification_service.dart
│   │   └── utils/
│   │       └── image_helper.dart     # 画像の圧縮
│   ├── models/                       # データモデル
│   ├── features/                     # 機能ごとの画面とプロバイダー
│   │   ├── bikes/
│   │   ├── fuel/
│   │   │   └── fuel_economy.dart     # 燃費の区間・平均・記録の前後比較の計算
│   │   ├── maintenance/
│   │   │   ├── reminder.dart         # 次回メンテナンス時期の計算
│   │   │   └── reminder_scheduler.dart # 通知の予約・表示
│   │   ├── onboarding/               # バイクが 0 件のときのバイク登録の入口
│   │   ├── records/                  # 「記録」タブ（メンテナンスと給油の記録の一覧）
│   │   ├── shell/                    # 下部メニューと ＋ ボタン（記録の種類の並び順を含む）
│   │   ├── statistics/               # ふりかえり（旧称：集計）。期間ごとの金額・距離・燃費の計算を含む
│   │   └── settings/
│   └── shared/
│       └── themes/
├── test/                             # テスト
├── doc/                              # 要件・設計資料
└── archive/supabase/                 # 廃止した Supabase 構成の記録
```

## データの保存先

- **記録データ**：端末内の SQLite。DB ファイル名は `moto_note`（`AppDatabase` で指定）
- **アプリの設定**：`shared_preferences`。今はメインのバイクの ID（キー `mainBikeId`）だけを保存する。バイクの履歴を渡すときに含めない値は、記録データではなくこちらに置く
  - メンテナンス記録の感想は、記録本体（`maintenance_records`）とは別のテーブル（`maintenance_comments`）に保存する。バイクを譲渡するときに感想だけを除いて渡すため
  - 給油記録（`fuel_records`）は満タンかどうかを持つ。燃費は満タンから次の満タンまでを 1 区間として求め、満タンでない給油はその区間の給油量に足す
  - メンテナンス項目の初期値（間隔は一般的な目安）は、DB を作成したときに `AppDatabase._insertDefaultCategories` で入れる
- **画像**：アプリのドキュメントフォルダ内の `bike_images/`。DB にはファイル名だけを保存し、パスは `ImageStore` が組み立てる。iOS ではアプリ更新時にアプリのデータ領域のパスが変わるため、フルパスを DB に保存しない

## テーブルを変更したとき

`lib/core/database/app_database.dart` を変更したら、生成コードを作り直す。

```bash
dart run build_runner build --delete-conflicting-outputs --force-jit
```

`--force-jit` を付けないと「Failed to compile build script」で失敗する。drift が使う sqlite3 パッケージがビルドフックを持っており、build_runner の既定のネイティブコンパイル（AOT）がビルドフックに対応していないため。

リリース後にテーブルを変更する場合は、`schemaVersion` を上げてマイグレーションを書く（既存ユーザーの端末に残っているデータを壊さないため）。

## テスト

```bash
flutter test
```

テストはメモリ上の SQLite を使うため、端末やシミュレーターは不要。

| ファイル | 確認していること |
|---|---|
| `bike_repository_test.dart` | バイクの登録・更新・削除 |
| `maintenance_repository_test.dart` | 記録の保存、感想の別テーブル保存、バイク削除時の連動削除、項目の削除制限 |
| `fuel_repository_test.dart` | 給油記録の保存・編集、バイクの走行距離の更新、バイク削除時の連動削除 |
| `fuel_economy_test.dart` | 燃費の区間・平均燃費・平均単価・記録の前後比較の計算 |
| `reminder_test.dart` | 次回メンテナンス時期の計算 |
| `reminder_scheduler_test.dart` | 通知の予約・取り消し・走行距離超過時の通知（通知の送り先は偽物に差し替え） |
| `maintenance_screens_test.dart` | バイク詳細 → 記録の作成 → 詳細表示までの画面操作 |
| `record_menu_test.dart` | ＋ ボタンのメニューの並び順、直近の件数と最初に選ぶバイク（メインのバイクを含む）、バイクが 0 件のときの登録の入口 |
| `records_review_test.dart` | 「記録」タブの並び順と絞り込み、ふりかえりの期間・金額・走った距離・燃費の計算 |

ウィジェットテストで drift の監視クエリを使う画面を扱うときは、`pumpAndSettle` を使わない。読み込み中の表示が残るとアニメーションが終わらず、テストがタイムアウトまで止まるため（`maintenance_screens_test.dart` の `_settle` を参照）。

## コード品質

```bash
flutter analyze
dart format lib test
```

## コーディング規約

- [Effective Dart](https://dart.dev/effective-dart) に従う
- ファイル名は `snake_case.dart`、クラス名は `PascalCase`、変数・関数名は `camelCase`
- コメントには「何をするか」ではなく「なぜそうするか」を書く

## ビルド

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

## トラブルシューティング

### 依存関係の問題

```bash
flutter clean
flutter pub get
```

### iOS の CocoaPods の問題

```bash
cd ios
pod install
cd ..
```

### Android の Gradle の問題

```bash
cd android
./gradlew clean
cd ..
```

## 参考リンク

- [Flutter](https://docs.flutter.dev/)
- [drift](https://drift.simonbinder.eu/)
- [Riverpod](https://riverpod.dev/)
- [go_router](https://pub.dev/packages/go_router)
