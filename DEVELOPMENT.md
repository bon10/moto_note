# 開発ガイド

## プロジェクト構造

```
motor_mentain/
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
│   │   ├── maintenance/
│   │   ├── statistics/
│   │   └── settings/
│   └── shared/
│       └── themes/
├── test/                             # テスト
├── doc/                              # 要件・設計資料
└── archive/supabase/                 # 廃止した Supabase 構成の記録
```

`lib/models/maintenance_*.dart` は Supabase 構成のときのモデルのまま残っている。メンテナンス記録を実装するときに、端末内 DB に合わせて作り直す。

## データの保存先

- **記録データ**：端末内の SQLite。DB ファイル名は `motor_mentain`（`AppDatabase` で指定）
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

`test/bike_repository_test.dart` は、メモリ上の SQLite を使ってバイクの登録・更新・削除を確認する。端末やシミュレーターは不要。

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
