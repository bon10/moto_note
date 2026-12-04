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
│   │   ├── app_lock/                 # アプリのロック（Face ID・指紋・パスコードでの本人確認）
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
- **アプリの設定**：`shared_preferences`。今はメインのバイクの ID（キー `mainBikeId`）と、アプリのロックを使うかどうか（キー `appLockEnabled`）、走行距離が次回の目安距離を超えたときに端末へ通知するか（キー `mileageNotifyEnabled`）と何日後に通知するか（キー `mileageFollowUpDays`）、即時か日時指定か（キー `mileageNotifyTiming`）、日時指定のとき何時に通知するか（キー `mileageNotifyMinutes`、0 時からの分数）を保存する。バイクの履歴を渡すときに含めない値は、記録データではなくこちらに置く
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
| `reminder_scheduler_test.dart` | 通知の予約・取り消し、走行距離が次回の目安距離を超えた日と後日の 1 回だけの通知、タップしたときに開く画面（通知の送り先は偽物に差し替え） |
| `bike_list_test.dart` | バイク一覧のカードに出す最後の記録日と次のメンテナンス、走行距離が次回の目安距離を超えた項目のお知らせと「確認した」 |
| `maintenance_screens_test.dart` | バイク詳細 → 記録の作成 → 詳細表示までの画面操作 |
| `record_menu_test.dart` | ＋ ボタンのメニューの並び順、直近の件数と最初に選ぶバイク（メインのバイクを含む）、バイクが 0 件のときの登録の入口 |
| `app_lock_test.dart` | アプリのロック：開いたときの本人確認、失敗時のやり直し、裏から戻ったときにロックし直す条件（本人確認は偽物に差し替え） |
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

## アプリアイコンを変えたとき

元絵は `assets/icon/` の SVG です。

| 元絵 | 使う場所 |
|---|---|
| `app_icon.svg` | iOS・Web・Android 7 以前のアイコン |
| `app_icon_foreground.svg` | Android 8 以降のアイコンの前景。背景は `pubspec.yaml` の `adaptive_icon_background` の色 |
| `app_icon_monochrome.svg` | Android 13 以降のテーマアイコン（単色） |
| `notification_icon.svg` | Android の通知に出す白いアイコン |

直したら PNG に書き出してから、アイコンを作り直します。iOS は App Store 用の 1024px のアイコンに透過があると受け付けないので、`app_icon.png` だけは背景色で塗りつぶしておきます。

```bash
cd assets/icon
rsvg-convert -w 1024 -h 1024 app_icon.svg -o /tmp/app_icon.png
magick /tmp/app_icon.png -background "#2196F3" -alpha remove -alpha off app_icon.png
rsvg-convert -w 1024 -h 1024 app_icon_foreground.svg -o app_icon_foreground.png
rsvg-convert -w 1024 -h 1024 app_icon_monochrome.svg -o app_icon_monochrome.png
cd ../..
dart run flutter_launcher_icons
```

通知のアイコンは flutter_launcher_icons では作れないので、解像度ごとに書き出します。

```bash
for d in mdpi:24 hdpi:36 xhdpi:48 xxhdpi:72 xxxhdpi:96; do
  rsvg-convert -w ${d##*:} -h ${d##*:} assets/icon/notification_icon.svg \
    -o android/app/src/main/res/drawable-${d%%:*}/ic_stat_notification.png
done
```

flutter_launcher_icons（v0.14.4）は、画像のほかに次の 3 つも書き換えます。どれも元に戻してください。

- `ios/Runner.xcodeproj/project.pbxproj`：本来 YES / NO を入れる `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS` に `AppIcon` が入ります
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json`：iOS 6 以前向けのサイズ（50・57・72）が足されます。足された `Icon-App-50x50@*.png` などの画像も消します
- `web/manifest.json`：ファイル末尾の改行が消えます

```bash
git checkout ios/Runner.xcodeproj/project.pbxproj ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json web/manifest.json
rm ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-{50x50,57x57,72x72}@{1,2}x.png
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
