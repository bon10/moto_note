# バイクメンテナンスアプリ Phase 1 要件定義書

**最終更新:** 2024年12月3日  
**対象フェーズ:** MVP (Phase 1)  
**目的:** AIがこのドキュメントを読んでアプリのモックを作成できるレベルの詳細仕様

---

## 📋 目次

1. [プロジェクト概要](#1-プロジェクト概要)
2. [技術スタック](#2-技術スタック)
3. [機能要件](#3-機能要件)
4. [データモデル](#4-データモデル)
5. [画面設計](#5-画面設計)
6. [通知システム](#6-通知システム)
7. [非機能要件](#7-非機能要件)
8. [Phase 2 以降の機能](#8-phase-2-以降の機能)

---

## 1. プロジェクト概要

### 1.1 アプリの目的
バイクのメンテナンス記録を管理し、定期的なメンテナンスを忘れないようにリマインド通知を送るモバイルアプリ。

### 1.2 ターゲットユーザー
- バイクオーナー（個人利用）
- 複数台のバイクを所有するユーザー
- メンテナンス記録を継続的に管理したいユーザー

### 1.3 成功指標
- ユーザーが継続的にメンテナンスを記録している
- 通知によってメンテナンス忘れを防げている
- 運用コストが完全無料で維持できている

### 1.4 Phase 1 のスコープ
✅ **含まれる機能**
- 基本的なメンテナンス記録（日付、項目、金額、メモ、画像）
- 複数バイクの管理
- 日/月/年単位での金額集計
- ローカル通知によるメンテナンスリマインダー
- ユーザー認証とデータ同期

❌ **Phase 1 には含まれない機能**
- プッシュ通知（FCM）
- ショップとの連携
- ソーシャル機能
- リコール情報配信
- 給油・燃費管理（Phase 2で検討）

---

## 2. 技術スタック

### 2.1 フレームワーク
- **Flutter** (最新安定版)
  - クロスプラットフォーム対応（iOS & Android）
  - 理由: 開発効率が高く、UIの一貫性を保てる

### 2.2 バックエンド
- **Supabase** (無料枠で運用)
  - PostgreSQL データベース
  - 認証機能（Supabase Auth）
  - ストレージ（画像保存）
  - Row Level Security（RLS）による自動的なデータ分離

**無料枠の制限**
- データベース: 500MB
- ストレージ: 1GB
- 認証: 50,000 MAU（月間アクティブユーザー）
- API リクエスト: 無制限
- プロジェクト数: 2つまで

### 2.3 ローカルストレージ
- **SharedPreferences** - ユーザー設定の保存
- **flutter_local_notifications** - 通知管理

### 2.4 主要パッケージ
```yaml
dependencies:
  # バックエンド
  supabase_flutter: ^2.0.0
  
  # 通知（ローカル通知のみ、FCMは不要）
  flutter_local_notifications: ^17.0.0
  timezone: ^0.9.0
  workmanager: ^0.5.0  # Android バックアップ
  
  # UI
  flutter_riverpod: ^2.4.0  # 状態管理
  go_router: ^12.0.0  # ルーティング
  
  # 画像
  image_picker: ^1.0.4
  flutter_image_compress: ^2.1.0
  cached_network_image: ^3.3.0
  
  # ユーティリティ
  intl: ^0.18.1  # 日付フォーマット
  uuid: ^4.0.0  # UUID生成
  shared_preferences: ^2.2.2
```

---

## 3. 機能要件

### 3.1 ユーザー認証

#### 3.1.1 サインアップ
- メールアドレス + パスワード
- パスワード要件:
  - 8文字以上
  - 英数字を含む
- メール確認は不要（簡素化のため）

#### 3.1.2 ログイン
- メールアドレス + パスワード
- 「ログイン状態を保持」オプション（デフォルト: ON）

#### 3.1.3 パスワードリセット
- メールでリセットリンクを送信
- Supabase Auth の標準機能を使用

#### 3.1.4 ログアウト
- ログアウト後はローカルデータも削除

---

### 3.2 バイク管理

#### 3.2.1 バイク登録
**必須項目:**
- バイク名（ニックネーム）
- メーカー（テキスト入力）
- 車種名

**任意項目:**
- 年式
- 排気量
- 購入日
- 購入価格
- 現在の走行距離
- バイクの写真（1枚）

#### 3.2.2 バイク編集
- すべての項目を編集可能
- 写真の変更・削除

#### 3.2.3 バイク削除
- 確認ダイアログを表示
- 関連するメンテナンス記録もすべて削除される旨を警告

#### 3.2.4 バイク一覧
- 登録したすべてのバイクをカード形式で表示
- 各カードには以下を表示:
  - バイク写真（サムネイル）
  - バイク名
  - 最終メンテナンス日
  - 次回メンテナンス予定（ある場合）

---

### 3.3 メンテナンス記録

#### 3.3.1 メンテナンスカテゴリ

**初期状態で用意されているカテゴリ:**
```
オイル交換
オイルフィルター交換
エアクリーナー交換
プラグ交換
チェーン清掃・注油
タイヤ交換（前）
タイヤ交換（後）
ブレーキパッド交換（前）
ブレーキパッド交換（後）
バッテリー交換
冷却水交換
車検
法定点検
その他
```

**カテゴリの管理:**
- ユーザーが新しいカテゴリを追加可能
- ユーザーが追加したカテゴリは編集・削除可能
- 初期カテゴリは削除不可（非表示化は可能）

**カテゴリの設定項目:**
- カテゴリ名
- アイコン（プリセットから選択 or デフォルトアイコン）
- 通知有効/無効
- 通知間隔（日数）
  - 例: オイル交換 = 90日、車検 = 730日

#### 3.3.2 メンテナンス記録の作成

**必須項目:**
- 実施日
- カテゴリ（ドロップダウンで選択）

**任意項目:**
- 金額（円）
- 実施場所（例: 自宅、○○モータース）
- メモ（複数行テキスト）
- 写真（複数枚、最大5枚）
- 走行距離（記録時点のオドメーター値）

**動作:**
1. メンテナンス記録を保存
2. カテゴリに通知設定がある場合、自動的に次回メンテナンスの通知を予約
3. 保存完了メッセージを表示
4. メンテナンス記録一覧へ遷移

#### 3.3.3 メンテナンス記録の編集
- すべての項目を編集可能
- 写真の追加・削除
- カテゴリ変更時は通知も再スケジュール

#### 3.3.4 メンテナンス記録の削除
- 確認ダイアログを表示
- 削除時は関連する通知もキャンセル

#### 3.3.5 メンテナンス記録一覧

**表示内容:**
- タイムライン形式で表示（新しい順）
- 各記録カードに表示:
  - 日付
  - カテゴリ名 + アイコン
  - 金額（ある場合）
  - サムネイル写真（ある場合）
  - 実施場所（ある場合）

**フィルタリング:**
- バイク別
- カテゴリ別
- 期間指定（開始日〜終了日）

**ソート:**
- 日付（新しい順 / 古い順）
- 金額（高い順 / 低い順）

---

### 3.4 金額集計

#### 3.4.1 集計画面

**集計期間の選択:**
- 日別
- 月別
- 年別

**表示内容:**
- 選択期間の合計金額
- カテゴリ別の内訳（円グラフ）
- カテゴリ別の金額一覧（リスト）
- 過去との比較（前月比、前年比）

**フィルタリング:**
- バイク別
- カテゴリ別

**グラフ:**
- 円グラフ: カテゴリ別の金額比率
- 棒グラフ: 月別の推移（年別表示時）

#### 3.4.2 集計ロジック
```dart
// 例: 2024年1月の集計
final startDate = DateTime(2024, 1, 1);
final endDate = DateTime(2024, 1, 31, 23, 59, 59);

final records = await supabase
  .from('maintenance_records')
  .select('*, maintenance_categories(*)')
  .eq('bike_id', selectedBikeId)
  .gte('date', startDate.toIso8601String())
  .lte('date', endDate.toIso8601String());

final totalCost = records
  .map((r) => r['cost'] as int)
  .fold(0, (sum, cost) => sum + cost);
```

---

### 3.5 通知システム

**重要な設計原則:**
- **ローカル通知のみ使用（FCMは不要）**
- ローカル通知はアプリ終了中でも確実にバックグラウンドで動作する
- サーバー不要、完全無料、100%確実（iOSの場合）

#### 3.5.1 通知の仕組み

**ローカル通知とは:**
```
メンテナンス記録時に通知を「予約」
     ↓
OSが通知を管理（アプリ終了中でも）
     ↓
指定日時に通知が配信される
     ↓
ユーザーがタップ → アプリが起動
```

**例: オイル交換の通知**
```
2024年1月1日: ユーザーがオイル交換を記録
              → アプリが「2024年4月1日 9:00」に通知を予約

【この後、ユーザーはアプリを開かない】

2024年4月1日 9:00: 通知が配信される✅
                    「オイル交換の時期です」
```

#### 3.5.2 通知の種類

**日付ベースの通知（メイン）**
- カテゴリごとに設定された間隔で通知
- 例:
  - オイル交換: 90日後
  - タイヤ交換: 365日後
  - 車検: 730日後

**通知内容:**
```
タイトル: 「オイル交換の時期です」
本文: 「前回から90日が経過しました」
時刻: ユーザー設定（デフォルト: 9:00）
```

#### 3.5.3 iOS vs Android の違い

**iOS:**
- ✅ 配信率: 99-100%
- ✅ 遅延: ほぼなし
- ✅ バックグラウンド動作: 完璧
- ✅ 追加設定: 不要

**Android:**
- ⚠️ 配信率: 70-85%（設定なし） → 90-95%（最適化後）
- ⚠️ 遅延: 数分〜数時間（Doze Mode の影響）
- ⚠️ メーカー独自の省電力機能で制限される可能性
- ✅ 対策: バッテリー最適化の除外 + WorkManager

#### 3.5.4 Android 向けの対策

**1. バッテリー最適化の除外案内**
- 初回起動時にダイアログ表示
- 「通知を確実に受け取るために設定をおすすめします」
- 設定画面へ誘導

**2. WorkManager によるバックアップ**
- 1日1回、バックグラウンドで通知漏れをチェック
- 配信されなかった通知を再送

**3. 正確なアラーム権限**
- Android 12+ で必要
- `SCHEDULE_EXACT_ALARM` 権限を取得

#### 3.5.5 通知の管理

**グローバル設定:**
- 通知の有効/無効
- 通知時刻（デフォルト: 9:00）
- 音の有効/無効
- バイブレーションの有効/無効

**カテゴリ別設定:**
- カテゴリごとに通知の有効/無効
- カテゴリごとに通知間隔を設定

**通知一覧:**
- 予約されている通知の一覧を表示
- 各通知をキャンセル可能
- 通知のテスト送信機能（デバッグ用）

#### 3.5.6 FCM が不要な理由

**Phase 1 では完全にローカル通知で実現可能:**
- ✅ ユーザー自身がメンテナンス記録
- ✅ アプリが通知を予約
- ✅ 期限が来たら通知
- ✅ すべてデバイス内で完結

**FCM が必要になるのは:**
- リコール情報の配信（運営 → ユーザー）
- ショップからの通知（ショップ → ユーザー）
- ソーシャル機能（ユーザー → ユーザー）
→ すべて Phase 2 以降の機能

---

### 3.6 画像管理

#### 3.6.1 画像の取得
- カメラで撮影
- ギャラリーから選択

#### 3.6.2 画像の処理
- 自動リサイズ: 最大幅 1920px
- 圧縮: JPEG 品質 85%
- サムネイル生成: 300x300px

#### 3.6.3 画像の保存
- Supabase Storage に保存
- パス構造: `{user_id}/bikes/{bike_id}/maintenance/{record_id}/{image_id}.jpg`
- 公開設定: プライベート（認証済みユーザーのみアクセス可）

#### 3.6.4 画像の表示
- サムネイルをキャッシュ
- タップでフルサイズ表示
- ピンチズーム対応

---

## 4. データモデル

### 4.1 ER図
```
users (Supabase Auth)
  ↓ 1:N
bikes
  ↓ 1:N
maintenance_records
  ↓ 1:N
maintenance_images

users
  ↓ 1:N
maintenance_categories (ユーザー独自カテゴリ)

bikes
  ← N:1
maintenance_categories (標準カテゴリ)
```

### 4.2 テーブル定義

#### 4.2.1 bikes テーブル
```sql
CREATE TABLE bikes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  name VARCHAR(100) NOT NULL,
  manufacturer VARCHAR(100),
  model VARCHAR(100) NOT NULL,
  year INTEGER,
  displacement INTEGER,
  purchase_date DATE,
  purchase_price INTEGER,
  current_mileage INTEGER,
  image_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE INDEX idx_bikes_user_id ON bikes(user_id);

-- RLS (Row Level Security)
ALTER TABLE bikes ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own bikes"
  ON bikes FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own bikes"
  ON bikes FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own bikes"
  ON bikes FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own bikes"
  ON bikes FOR DELETE
  USING (auth.uid() = user_id);
```

#### 4.2.2 maintenance_categories テーブル
```sql
CREATE TABLE maintenance_categories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  name VARCHAR(100) NOT NULL,
  icon VARCHAR(50) DEFAULT 'wrench',
  is_default BOOLEAN DEFAULT false,
  notification_enabled BOOLEAN DEFAULT true,
  notification_interval_days INTEGER DEFAULT 90,
  sort_order INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE INDEX idx_categories_user_id ON maintenance_categories(user_id);

-- RLS
ALTER TABLE maintenance_categories ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own and default categories"
  ON maintenance_categories FOR SELECT
  USING (auth.uid() = user_id OR is_default = true);

CREATE POLICY "Users can insert their own categories"
  ON maintenance_categories FOR INSERT
  WITH CHECK (auth.uid() = user_id AND is_default = false);

CREATE POLICY "Users can update their own categories"
  ON maintenance_categories FOR UPDATE
  USING (auth.uid() = user_id AND is_default = false);

CREATE POLICY "Users can delete their own categories"
  ON maintenance_categories FOR DELETE
  USING (auth.uid() = user_id AND is_default = false);

-- 初期データ挿入
INSERT INTO maintenance_categories (name, icon, is_default, notification_interval_days, sort_order)
VALUES
  ('オイル交換', 'oil-can', true, 90, 1),
  ('オイルフィルター交換', 'filter', true, 180, 2),
  ('エアクリーナー交換', 'air-filter', true, 365, 3),
  ('プラグ交換', 'spark-plug', true, 365, 4),
  ('チェーン清掃・注油', 'chain', true, 30, 5),
  ('タイヤ交換（前）', 'tire', true, 730, 6),
  ('タイヤ交換（後）', 'tire', true, 730, 7),
  ('ブレーキパッド交換（前）', 'brake', true, 730, 8),
  ('ブレーキパッド交換（後）', 'brake', true, 730, 9),
  ('バッテリー交換', 'battery', true, 1095, 10),
  ('冷却水交換', 'coolant', true, 730, 11),
  ('車検', 'inspection', true, 730, 12),
  ('法定点検', 'check', true, 365, 13),
  ('その他', 'wrench', true, 0, 99);
```

#### 4.2.3 maintenance_records テーブル
```sql
CREATE TABLE maintenance_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  bike_id UUID NOT NULL REFERENCES bikes(id) ON DELETE CASCADE,
  category_id UUID NOT NULL REFERENCES maintenance_categories(id),
  date DATE NOT NULL,
  cost INTEGER DEFAULT 0,
  location VARCHAR(200),
  mileage INTEGER,
  memo TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE INDEX idx_records_user_id ON maintenance_records(user_id);
CREATE INDEX idx_records_bike_id ON maintenance_records(bike_id);
CREATE INDEX idx_records_category_id ON maintenance_records(category_id);
CREATE INDEX idx_records_date ON maintenance_records(date DESC);

-- RLS
ALTER TABLE maintenance_records ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own records"
  ON maintenance_records FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own records"
  ON maintenance_records FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own records"
  ON maintenance_records FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own records"
  ON maintenance_records FOR DELETE
  USING (auth.uid() = user_id);
```

#### 4.2.4 maintenance_images テーブル
```sql
CREATE TABLE maintenance_images (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  record_id UUID NOT NULL REFERENCES maintenance_records(id) ON DELETE CASCADE,
  image_url TEXT NOT NULL,
  thumbnail_url TEXT,
  sort_order INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE INDEX idx_images_record_id ON maintenance_images(record_id);

-- RLS
ALTER TABLE maintenance_images ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own images"
  ON maintenance_images FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own images"
  ON maintenance_images FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own images"
  ON maintenance_images FOR DELETE
  USING (auth.uid() = user_id);
```

#### 4.2.5 scheduled_notifications テーブル
```sql
CREATE TABLE scheduled_notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  bike_id UUID NOT NULL REFERENCES bikes(id) ON DELETE CASCADE,
  category_id UUID NOT NULL REFERENCES maintenance_categories(id),
  record_id UUID REFERENCES maintenance_records(id) ON DELETE CASCADE,
  notification_id INTEGER NOT NULL,
  scheduled_date TIMESTAMP WITH TIME ZONE NOT NULL,
  title VARCHAR(200) NOT NULL,
  body TEXT NOT NULL,
  is_delivered BOOLEAN DEFAULT false,
  delivered_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE INDEX idx_scheduled_notifications_user_id ON scheduled_notifications(user_id);
CREATE INDEX idx_scheduled_notifications_scheduled_date ON scheduled_notifications(scheduled_date);
CREATE INDEX idx_scheduled_notifications_is_delivered ON scheduled_notifications(is_delivered);

-- RLS
ALTER TABLE scheduled_notifications ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own scheduled notifications"
  ON scheduled_notifications FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own scheduled notifications"
  ON scheduled_notifications FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own scheduled notifications"
  ON scheduled_notifications FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own scheduled notifications"
  ON scheduled_notifications FOR DELETE
  USING (auth.uid() = user_id);
```

---

## 5. 画面設計

### 5.1 画面一覧

```
認証フロー:
- ログイン画面
- サインアップ画面
- パスワードリセット画面

メインフロー:
- バイク一覧画面（ホーム）
- バイク詳細画面
- バイク登録/編集画面
- メンテナンス記録一覧画面
- メンテナンス記録詳細画面
- メンテナンス記録作成/編集画面
- 集計画面
- 設定画面
  - 通知設定画面
  - カテゴリ管理画面
  - アカウント設定画面
```

### 5.2 ナビゲーション構造

**ボトムナビゲーションバー（4タブ）:**
1. ホーム（バイク一覧）
2. 記録（メンテナンス記録一覧）
3. 集計
4. 設定

### 5.3 画面詳細

#### 5.3.1 ログイン画面
```
[アプリロゴ]

メールアドレス: [___________]
パスワード: [___________] 👁️

[ログインボタン]

まだアカウントをお持ちでない方
→ 新規登録

パスワードを忘れた方
→ パスワードリセット
```

#### 5.3.2 バイク一覧画面（ホーム）
```
AppBar: バイクメンテナンス管理
        [通知アイコン] [+追加]

[バイクカード1]
┌─────────────────────┐
│ [写真]  バイク名     │
│         車種         │
│         最終: 1/15   │
│         次回: オイル │
└─────────────────────┘

[バイクカード2]
...

メンテナンス予定:
- オイル交換（あと7日）
- チェーン清掃（あと2日）
```

#### 5.3.3 バイク詳細画面
```
AppBar: [バイク名]
        [編集] [削除]

[バイク写真（大）]

基本情報:
- メーカー: Honda
- 車種: CB400SF
- 年式: 2023
- 排気量: 400cc
- 走行距離: 5,234km

メンテナンス履歴（最新5件）
┌──────────────────┐
│ 1/15 オイル交換   │
│ 12/20 チェーン清掃│
└──────────────────┘

[すべての履歴を見る]
[メンテナンスを記録する]
```

#### 5.3.4 メンテナンス記録作成画面
```
AppBar: メンテナンス記録
        [キャンセル] [保存]

実施日: [2024/01/15] 📅

カテゴリ: [オイル交換 ▼]

金額: [¥5,000]

実施場所: [自宅]

走行距離: [5,234] km

メモ:
┌────────────────────┐
│                    │
│                    │
└────────────────────┘

写真:
[📷 写真を追加] [写真1] [写真2]
```

#### 5.3.5 集計画面
```
AppBar: 集計
        [期間選択]

期間: [2024年1月 ▼]

合計金額: ¥35,420

カテゴリ別内訳:
[円グラフ]

┌──────────────────┐
│ オイル交換    ¥15,000 │
│ タイヤ交換    ¥12,000 │
│ チェーン清掃   ¥5,000 │
│ その他        ¥3,420 │
└──────────────────┘

前月比: +¥5,000 (↑16%)

[月別推移グラフ]
```

#### 5.3.6 設定画面
```
AppBar: 設定

通知設定
> 通知の有効/無効
> 通知時刻の設定
> カテゴリ別通知設定

メンテナンスカテゴリ
> カテゴリの追加・編集

アカウント
> プロフィール編集
> パスワード変更
> ログアウト

アプリについて
> バージョン情報
> 利用規約
> プライバシーポリシー
```

---

## 6. 通知システム

### 6.1 通知フロー全体像

```
1. メンテナンス記録作成
   ↓
2. カテゴリの通知設定を確認
   ↓
3. 次回メンテナンス日を計算
   ↓
4. ローカル通知を予約（OS管理）
   ↓
5. DBに予定を保存（scheduled_notifications）
   ↓
6. 【アプリを開かない期間】
   ↓
7. 指定日時に通知が配信 ✅
   ↓
8. ユーザーがタップ → アプリ起動
   ↓
9. メンテナンス記録画面へ遷移
```

### 6.2 実装の詳細

詳細な実装方法については、`06_notification_system_detail.md` を参照してください。

**主なポイント:**
- ローカル通知 = iPhone のアラームと同じ仕組み
- アプリが完全終了していても通知は確実に配信される
- iOS: 99-100% の配信率
- Android: バッテリー最適化除外で 90-95% の配信率

---

## 7. 非機能要件

### 7.1 パフォーマンス
- アプリ起動時間: 3秒以内
- 画面遷移: 300ms以内
- 画像読み込み: プログレッシブ表示
- オフライン対応: 基本的な閲覧は可能（新規作成・編集は要オンライン）

### 7.2 セキュリティ
- すべての通信は HTTPS
- パスワードはハッシュ化（Supabase Auth）
- RLS によるデータ分離
- 画像はプライベート設定

### 7.3 ユーザビリティ
- Material Design / Cupertino に準拠
- ダークモード対応
- アクセシビリティ対応（スクリーンリーダー）
- 日本語のみ対応（Phase 1）

### 7.4 運用コスト
- **完全無料で運用可能**
- Supabase 無料枠内で動作
- サーバー不要（ローカル通知のみ）
- FCM 不要

---

## 8. Phase 2 以降の機能

以下の機能は Phase 1 には含まれず、ユーザーフィードバックを得てから実装を検討:

### 8.1 プッシュ通知（FCM）
**必要になるケース:**
- リコール情報の配信
- ショップとの連携
- ソーシャル機能

### 8.2 給油・燃費管理
- 給油記録
- 燃費計算
- ガソリン代の集計

### 8.3 走行距離ベースの通知
- 「3000km走行したら通知」
- 実装方法:
  - アプリ起動時にチェック
  - ウィジェットで表示
  - WorkManager で定期チェック

### 8.4 ショップ連携
- お気に入りショップ登録
- 整備予約
- ショップからの通知

### 8.5 ソーシャル機能
- ツーリング記録の共有
- いいね・コメント
- ユーザーフォロー

### 8.6 データエクスポート
- CSV エクスポート
- PDF レポート生成

---

## 9. 開発の進め方

### 9.1 優先順位

**Week 1-2: 基盤構築**
1. プロジェクトセットアップ
2. Supabase セットアップ
3. 認証機能実装
4. データモデル構築

**Week 3-4: コア機能**
1. バイク管理機能
2. メンテナンス記録機能
3. 画像アップロード

**Week 5-6: 通知・集計**
1. ローカル通知実装
2. Android 対策実装
3. 集計機能実装

**Week 7-8: 仕上げ**
1. UI/UX 改善
2. バグ修正
3. テスト

### 9.2 デバッグ・テスト
- 通知のテスト機能を実装
- 各プラットフォームで実機テスト必須
- Android は複数メーカーでテスト推奨

---

## 10. 成功基準

Phase 1 が成功したと言える基準:

✅ **機能面**
- すべてのコア機能が動作している
- 通知が確実に届く（iOS: 95%以上、Android: 80%以上）
- データ同期が正常に動作

✅ **運用面**
- 無料枠内で運用できている
- サーバー管理不要
- 大きなバグがない

✅ **ユーザー面**
- 継続的に使用されている
- メンテナンス忘れが減っている
- ユーザーからのフィードバックが得られている

---

## 付録

### A. 参考アプリ
- 元となったアプリ: [バイク メンテナンス 日記](https://apps.apple.com/jp/app/%E3%83%90%E3%82%A4%E3%82%AF-%E3%83%A1%E3%83%B3%E3%83%86%E3%83%8A%E3%83%B3%E3%82%B9-%E6%97%A5%E8%A8%98/id1405913144)

### B. 用語集
- **ローカル通知**: デバイス内で予約され、OSが管理する通知。アプリ終了中でも確実に配信される。iPhone のアラームと同じ仕組み。
- **FCM**: Firebase Cloud Messaging。サーバーから送信されるプッシュ通知。Phase 1 では不要。
- **RLS**: Row Level Security。PostgreSQL の機能で、ユーザーごとにデータアクセスを制限。
- **Supabase**: PostgreSQL ベースのバックエンドサービス。認証、DB、ストレージを提供。
- **WorkManager**: Android のバックグラウンドタスク管理ライブラリ。

---

**このドキュメントで Phase 1 の開発を開始できます！** 🚀
