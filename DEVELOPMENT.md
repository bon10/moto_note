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
│   │   ├── records/                  # 「記録」タブ（メンテナンス・給油の記録と移動ログの一覧）
│   │   ├── ride_log/                 # 移動ログ
│   │   │   ├── ride_tracker.dart     # 位置を取る iOS のネイティブコードとのやりとり
│   │   │   ├── ride_recorder.dart    # 記録の開始・保存と、ネイティブ側にたまった位置の DB への移し替え
│   │   │   ├── ride_math.dart        # 距離と、合計・走行・停車の時間の計算、通った道が分からない区間（地図で点線にする区間）の判定
│   │   │   └── map_style.dart        # 地図（OpenFreeMap）の描き方の読み込みと、移動ログ向けの書き換え（地名・河川名・道路の番号・色）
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
- **アプリの設定**：`shared_preferences`。今はメインのバイクの ID（キー `mainBikeId`）と、アプリのロックを使うかどうか（キー `appLockEnabled`）、走行距離が次回の目安距離を超えたときに端末へ通知するか（キー `mileageNotifyEnabled`）と何日後に通知するか（キー `mileageFollowUpDays`）、即時か日時指定か（キー `mileageNotifyTiming`）、日時指定のとき何時に通知するか（キー `mileageNotifyMinutes`、0 時からの分数）、給油記録を走行距離と満タンからの距離のどちらで入力するか（キー `fuelInputMode`、前回の保存で使ったほう）を保存する。バイクの履歴を渡すときに含めない値は、記録データではなくこちらに置く
  - メンテナンス記録の感想は、記録本体（`maintenance_records`）とは別のテーブル（`maintenance_comments`）に保存する。バイクを譲渡するときに感想だけを除いて渡すため
  - 給油記録は、給油した日（`date`、その日の 0 時）と時刻（`minute_of_day`、その日の 0 時からの分）を別の列に持つ。時刻を入力できるようになる前（スキーマ 9 以前）の記録は `minute_of_day` が空で、並べるときはその日の 0 時として扱う
  - 給油記録（`fuel_records`）は満タンかどうかを持つ。燃費は満タンから次の満タンまでを 1 区間として求め、満タンでない給油はその区間の給油量に足す
  - 給油記録は、走行距離（オドメーターの値。小数第 1 位まで `mileage` に持つ）で入力する方法と、満タンからの距離（トリップメーターの値）で入力する方法がある。満タンからの距離で入力した満タンの記録は、その距離を `trip_distance` に小数第 1 位まで（トリップメーターが 100 m の位まで表示するため）持ち、区間の距離にはこの値を使う（前の満タンの記録が無くても燃費が出る）。走行距離で入力した記録は、前の満タンの記録との走行距離の差を使う
  - 満タンからの距離で入力した記録の走行距離（`mileage`）は、本アプリが入れた推定値で、`is_mileage_estimated` が真になる。推定のしかたは `estimateFuelMileage`（`lib/features/fuel/fuel_economy.dart`）にある。推定値は記録を走った順に並べることと、バイクの走行距離を引き上げることに使い、燃費の計算で走行距離の差としては使わない。仕様の全体は [doc/11_fuel_records.md](doc/11_fuel_records.md)
  - メンテナンス項目の初期値（間隔は一般的な目安）は、DB を作成したときに `AppDatabase._insertDefaultCategories` で入れる
- **移動ログ**：記録データと同じ SQLite に保存する。移動ログ本体（`ride_logs`）・位置（`ride_points`）・停車（`ride_stops`）・区間の感想（`ride_segment_comments`）の 4 つのテーブルに分ける。区間の感想を分けているのは、メンテナンス記録の感想と同じく、データを渡すときに感想だけを除けるようにするため
  - 停車（`ride_stops`）は、始まりと終わりの日時・位置のほかに、利用者が付けたメモ（`memo`。立ち寄った店の名前など）を持つ。付けていない停車は空文字。メモを別のテーブルに分けていないのは、停車そのものが位置を含み、バイクを譲渡するときは移動ログごと渡さないため。画面と操作の流れは [doc/09_ride_stop_memo.md](doc/09_ride_stop_memo.md) にある
  - 記録中の位置は、まず iOS のネイティブコード（`ios/Runner/RideTracker.swift`）がアプリ専用フォルダの `Library/Application Support/ride_events.jsonl` にためる。アプリはこれを取り出して DB に移し、取り出した分はファイルから消す。iOS が位置の変化でアプリを起動し直したとき、画面（Flutter）が立ち上がらないまま動くことがあるため、ネイティブだけで記録を続けられるようにしている
  - 記録中かどうか・停車中かどうかなどのネイティブ側の状態は、アプリが終了されても残るよう `UserDefaults`（キーは `rideTracker.` で始まる）に置く
  - 位置情報の「常に許可」を一度尋ねたかを `shared_preferences` のキー `rideAlwaysAsked` に保存する。iOS では「常に許可」を 1 回しか尋ねられないため、説明の画面も 1 回だけ出す
- **地図**：地図の描き方（OpenFreeMap のスタイル・タイルの案内・記号の画像）を、アプリ専用フォルダの `Library/Application Support/map_style/` に保存する。電波が無いときに使うため。地図のタイルは vector_map_tiles が一時フォルダ（iOS では `Library/Caches`）に保存する。どちらも消えても次に電波があるときに読み込み直すだけで、データの受け渡しやバックアップの対象ではない。vector_map_tiles は保存した地図の絵をスタイルの `id` で区別するため、`map_style.dart` の書き換えの内容を変えたら `rideMapStyleId` の番号を上げる。上げないと、変える前に保存された絵が出続ける。読み込みから描くまでの流れは [doc/10_ride_map.md](doc/10_ride_map.md) の図にある
- **画像**：アプリのドキュメントフォルダ内の `bike_images/`。DB にはファイル名だけを保存し、パスは `ImageStore` が組み立てる。iOS ではアプリ更新時にアプリのデータ領域のパスが変わるため、フルパスを DB に保存しない

## テーブルを変更したとき

`lib/core/database/app_database.dart` を変更したら、生成コードを作り直す。

```bash
dart run build_runner build --delete-conflicting-outputs --force-jit
```

`--force-jit` を付けないと「Failed to compile build script」で失敗する。drift が使う sqlite3 パッケージがビルドフックを持っており、build_runner の既定のネイティブコンパイル（AOT）がビルドフックに対応していないため。

リリース後にテーブルを変更する場合は、`schemaVersion` を上げてマイグレーションを書く（既存ユーザーの端末に残っているデータを壊さないため）。

マイグレーションを書いたら、`test/app_database_migration_test.dart` に、上げる前のスキーマの DB を開いてデータが残ることを確かめるテストを足す。

## テスト

```bash
flutter test
```

テストはメモリ上の SQLite を使うため、端末やシミュレーターは不要。

| ファイル | 確認していること |
|---|---|
| `bike_repository_test.dart` | バイクの登録・更新・削除 |
| `maintenance_repository_test.dart` | 記録の保存、感想の別テーブル保存、バイク削除時の連動削除、項目の削除制限 |
| `fuel_repository_test.dart` | 給油記録の保存・編集、時刻の保存と時刻の順での読み出し、満タンからの距離と推定値の印の保存、バイクの走行距離の更新、バイク削除時の連動削除 |
| `fuel_economy_test.dart` | 燃費の区間（走行距離の差で求める区間、満タンからの距離で求める区間、両方が混ざったとき）・走行距離の推定・平均燃費・平均単価・記録の前後比較の計算 |
| `fuel_form_test.dart` | 給油の入力画面：満タンからの距離だけでの記録、入力のしかたを覚えること、満タンでない給油、編集で距離を直したときの走行距離、時刻の入力と時刻が無い記録の編集 |
| `reminder_test.dart` | 次回メンテナンス時期の計算 |
| `reminder_scheduler_test.dart` | 通知の予約・取り消し、走行距離が次回の目安距離を超えた日と後日の 1 回だけの通知、タップしたときに開く画面（通知の送り先は偽物に差し替え） |
| `bike_list_test.dart` | バイク一覧のカードに出す最後の記録日と次のメンテナンス、走行距離が次回の目安距離を超えた項目のお知らせと「確認した」 |
| `maintenance_screens_test.dart` | バイク詳細 → 記録の作成 → 詳細表示までの画面操作 |
| `record_menu_test.dart` | ＋ ボタンのメニューの並び順、直近の件数と最初に選ぶバイク（メインのバイクを含む）、バイクが 0 件のときの登録の入口 |
| `app_lock_test.dart` | アプリのロック：開いたときの本人確認、失敗時のやり直し、裏から戻ったときにロックし直す条件（本人確認は偽物に差し替え） |
| `records_review_test.dart` | 「記録」タブの並び順と絞り込み、ふりかえりの期間・金額・走った距離・燃費の計算 |
| `app_database_migration_test.dart` | スキーマ 6 の DB を開いたとき、停車にメモの列と給油記録の 2 つの列が足され、すでにある停車と給油記録が残ること。スキーマ 7 の DB を開いたとき、給油記録の列だけが足されること。スキーマ 6 の DB を開いたとき、バイク・メンテナンス記録・移動ログ・給油記録の走行距離の列が小数の列になり、すでにある値と行が残ること。スキーマ 8 の DB を開いたとき、`trip_distance` も小数の列になり、すでにある値が残ること。スキーマ 6 の DB と、給油記録の表がスキーマ 9 の定義の DB を開いたとき、給油記録に時刻の列が足され、すでにある給油記録が時刻が無いまま残ること |
| `ride_log_test.dart` | 移動ログ：距離の合算、停車と走り出し、記録を始めたあとの走り出しの判定、走り出さないまま終えたときに残さないことと、時間がたっても自動では消さないこと、途切れた区間、保存時に走行距離へ足す・削除時に引く、区間の感想、起動時の再開（位置の取得側は偽物に差し替え）、「記録」タブ・ふりかえり・＋ ボタンへの反映、記録中に ＋ から始めたときの確認、停車のメモ（保存と消去、保存した移動ログの画面の停車の一覧と 5 回より多いときの折りたたみ、地図の P の印と一覧の行からの入力、記録中の画面での入力） |
| `ride_route_map_test.dart` | 移動ログの地図：経路全体が収まる範囲に合わせること、出典の位置、停車の印をタップしたときに渡す停車（重なって見える印はまとめて渡す）、通った道が分からない区間（位置が長く届かなかった区間・記録が途切れた区間）の判定と点線での描き分け |
| `map_style_test.dart` | 移動ログの地図のスタイルの書き換え：スタイルの `id`、地形の陰影を外すこと、河川名を出すズームと日本語の優先、道路の番号を文字で出すこと、道路の色 |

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

## iPhone 実機に入れるとき

**`flutter install` は使わない。** 端末に古い版が入っていると、`flutter install` は新しい版を入れる前に古い版をアンインストールする（Flutter の `flutter_tools/lib/src/commands/install.dart` の `installApp`。止めるオプションは無い）。本アプリはバイク・記録・写真を端末の中にしか保存しないため、アンインストールすると利用者のデータがすべて消え、取り戻せない。2026-12-08 に、実際にこれで実機のデータを消した。

実機に入れるときは、毎回次の 4 つを順に行う。

1. 端末の ID を調べる

   ```bash
   flutter devices
   ```

2. 入れる前に、端末のデータを Mac に取り出しておく。`<端末ID>` は 1 で調べた ID

   ```bash
   DEST=~/motonote-backup/$(date +%Y%m%d-%H%M%S)
   mkdir -p "$DEST"
   xcrun devicectl device copy from --device <端末ID> --domain-type appDataContainer --domain-identifier com.bon10.motonote --source Documents --destination "$DEST"
   ```

   `$DEST` に `moto_note.sqlite` と `bike_images` が入ったことを `ls -R "$DEST"` で確かめてから次へ進む。入っていなければ、入れるのをやめる。

3. ビルドして、上書きで入れる

   ```bash
   LANG=en_US.UTF-8 flutter build ios --release
   xcrun devicectl device install app --device <端末ID> build/ios/iphoneos/Runner.app
   ```

4. データが残っていることを確かめる。`moto_note.sqlite` の大きさが、2 で取り出したものと同じであればよい

   ```bash
   xcrun devicectl device info files --device <端末ID> --domain-type appDataContainer --domain-identifier com.bon10.motonote | grep moto_note.sqlite
   ```

`xcrun devicectl device install app` がアプリのデータを残すことは、Apple の文書では確かめられていない。2026-12-08 に実機（iOS 27.2.1）で上書きして入れ、入れる前と後で `moto_note.sqlite` と `bike_images` の写真が完全に同じであることは確かめた。それでも Xcode や iOS が変わると動きが変わるかもしれないので、2 は毎回行う。

データが消えたときは、2 で取り出したファイルを端末に戻す。2 のコマンドは、`Documents` の中身を `$DEST` の直下に置く。次のコマンドは `$DEST` の中身を `Documents` の直下に置く。2026-12-12 に、アプリを入れたばかりでまだ開いていない別の端末へ、このコマンドで別の端末のデータを写し、取り出し直したファイルが写したものと完全に同じであることを確かめた。アプリを一度でも開いたあとに戻すことは確かめていないため、戻したあとはアプリを開き、バイクと記録が出ることを確かめる

```bash
xcrun devicectl device copy to --device <端末ID> --domain-type appDataContainer --domain-identifier com.bon10.motonote --source "$DEST" --destination Documents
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

## iOS シミュレーターで移動ログを確かめる

シミュレーターは実際には動かないので、位置を模擬する。

```bash
# 1 か所に置く（停車の確認）
xcrun simctl location booted set 35.6812,139.7671
# 2 点以上を結んだ道を、指定した速さ（m/秒）で動かす（走行の確認）
xcrun simctl location booted start --speed=15 35.6812,139.7671 35.6900,139.7000 35.7000,139.6500
```

次の値は、確かめるときだけ変えられる。

| 値 | 意味 | 本来の値 |
|---|---|---|
| `RIDE_STOP_SECONDS` | 停車と判定するまでの秒数 | 300 |
| `RIDE_DEPART_METERS` | 走り出しと判定する距離（m）。記録を始めたあとと停車のあと、`RIDE_DEPART_SECONDS` 秒以内にこの距離を進んだら走り出しとする | 200 |
| `RIDE_DEPART_SECONDS` | 同上の秒数 | 60 |

xcodebuild でビルドするときは、`DART_DEFINES` に、値ごとに base64 にしたものをカンマでつないで渡す。

```bash
flutter run --dart-define=RIDE_STOP_SECONDS=30
LANG=en_US.UTF-8 xcodebuild -workspace ios/Runner.xcworkspace -scheme Runner -configuration Debug -sdk iphonesimulator -derivedDataPath build/sim_dd ARCHS=arm64 ONLY_ACTIVE_ARCH=YES DART_DEFINES=$(printf 'RIDE_STOP_SECONDS=30' | base64),$(printf 'RIDE_DEPART_METERS=100' | base64) build
```

実機に入れるときも、`flutter build ios --release --dart-define=RIDE_DEPART_METERS=100` のように変えられる。

アプリが終了されたあとの再開（「常に許可」のとき iOS がアプリを起動し直す）と、端末の再起動のあとの再開は、シミュレーターでは確かめられない。実機で確かめる。

## トラブルシューティング

### iOS シミュレーターでのビルド

`flutter run` や `flutter build ios --simulator` が「does not contain architectures」で失敗するときは、xcodebuild でビルドする。`pod install` は `LANG` を UTF-8 にしないと失敗することがある。

```bash
(cd ios && LANG=en_US.UTF-8 pod install)
LANG=en_US.UTF-8 xcodebuild -workspace ios/Runner.xcworkspace -scheme Runner -configuration Debug -sdk iphonesimulator -derivedDataPath build/sim_dd ARCHS=arm64 ONLY_ACTIVE_ARCH=YES build
```

### iOS 17.4 のシミュレーターで画面を操作できない

Xcode 27.0 で iOS 17.4 のシミュレーター（iPhone SE 第 3 世代）を起動すると、画面は出るが、タップもホームボタンも届かなかった（2026-12-13）。シミュレーターの再起動（`xcrun simctl shutdown` と `boot`）でも直らなかった。通知の許可を尋ねるダイアログも押せないため、アプリを操作できない。原因は調べきれていない。

画面を操作して確かめるときは、iOS 27.0 のシミュレーター（iPhone 17e など）を使う。

### シミュレーターで保存の画面が閉じない

アプリを入れ直した直後のシミュレーターでは、通知の許可を尋ねるダイアログが、起動から 1〜3 分遅れて出ることがあった（2026-12-13、iOS 27.0 の iPhone 17e を起動した直後）。ダイアログに答えるまで、本アプリが通知の予約を取り消す処理が終わらないため、給油やメンテナンス記録の保存の画面が、右上が読み込み中の表示のまま閉じない。記録そのものは保存されている。ダイアログが出たら答えると、保存の画面が閉じる。

### シミュレーター向けにビルドしたあと、実機に入れられない

シミュレーター向けにビルドしたあとに実機向けにビルドすると、シミュレーター用の `sqlite3.framework` がアプリに入ったままになることがある。この場合、`xcrun devicectl device install app` が「Failed to verify code signature of …/sqlite3.framework」で失敗する。Flutter がビルドの記録（`.dart_tool/flutter_build`）を見て、sqlite3 を置き直さないため。2026-12-08 に起きた。

ビルドの途中結果を消してから、ビルドし直す。

```bash
rm -rf .dart_tool/flutter_build build/ios build/native_assets/ios
LANG=en_US.UTF-8 flutter build ios --release
```

入れる前に、sqlite3 が実機用（`platform 2`）であることを確かめる。シミュレーター用は `platform 7`。

```bash
otool -l build/ios/iphoneos/Runner.app/Frameworks/sqlite3.framework/sqlite3 | grep -A4 LC_BUILD_VERSION | grep platform
```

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
