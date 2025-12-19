# データモデル定義

## ER図（概念図）
```
users (Supabase Auth)
  ↓ 1:N
bikes
  ↓ 1:N
maintenance_records
  ↓ 1:N
maintenance_images

bikes
  ↓ 1:N
maintenance_categories

maintenance_records
  ↓ N:1
maintenance_categories
```

## テーブル定義

### 1. users テーブル
**Supabase Authenticationで自動管理**
```sql
-- Supabase auth.users を利用
-- 以下はauth.usersの主要カラム
id: uuid (PRIMARY KEY)
email: text
created_at: timestamp
```

### 2. bikes テーブル
バイク情報を管理

```sql
CREATE TABLE bikes (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  
  -- 基本情報
  name text NOT NULL,  -- 例: "愛車のNinja"
  manufacturer text,   -- メーカー: "Kawasaki", "Honda", "Yamaha"等
  model text,          -- 車種: "Ninja 400", "CB400SF"等
  year integer,        -- 年式: 2023
  displacement integer, -- 排気量(cc): 400
  
  -- 購入情報
  purchase_date date,
  purchase_price decimal(10, 2),
  
  -- 車両情報
  license_plate text,  -- ナンバープレート
  vin text,            -- 車体番号
  color text,          -- 色
  
  -- 画像
  image_url text,      -- バイクの写真URL
  
  -- メタ情報
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  is_deleted boolean DEFAULT false,
  
  -- インデックス
  CONSTRAINT bikes_user_id_fkey FOREIGN KEY (user_id) 
    REFERENCES auth.users(id) ON DELETE CASCADE
);

-- インデックス
CREATE INDEX idx_bikes_user_id ON bikes(user_id);
CREATE INDEX idx_bikes_is_deleted ON bikes(is_deleted);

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

**サンプルデータ:**
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "user_id": "123e4567-e89b-12d3-a456-426614174000",
  "name": "愛車のNinja",
  "manufacturer": "Kawasaki",
  "model": "Ninja 400",
  "year": 2023,
  "displacement": 400,
  "purchase_date": "2023-04-01",
  "purchase_price": 650000.00,
  "license_plate": "品川 500 あ 12-34",
  "color": "Lime Green",
  "image_url": "https://xxxxx.supabase.co/storage/v1/object/public/bikes/xxx.jpg",
  "created_at": "2024-01-01T00:00:00Z",
  "updated_at": "2024-01-01T00:00:00Z",
  "is_deleted": false
}
```

### 3. maintenance_categories テーブル
メンテナンス項目のカテゴリ（ユーザーがカスタマイズ可能）

```sql
CREATE TABLE maintenance_categories (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  bike_id uuid REFERENCES bikes(id) ON DELETE CASCADE,  -- NULLの場合は全バイク共通
  
  -- カテゴリ情報
  name text NOT NULL,  -- 例: "オイル交換", "タイヤ交換", "チェーン調整"
  icon text,           -- アイコン名（オプション）
  color text,          -- 表示色（オプション）
  
  -- 通知設定
  notification_enabled boolean DEFAULT false,
  notification_interval_days integer,  -- 通知間隔（日数）
  
  -- 並び順
  sort_order integer DEFAULT 0,
  
  -- メタ情報
  is_default boolean DEFAULT false,  -- 初期カテゴリかどうか
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  is_deleted boolean DEFAULT false
);

-- インデックス
CREATE INDEX idx_maintenance_categories_user_id ON maintenance_categories(user_id);
CREATE INDEX idx_maintenance_categories_bike_id ON maintenance_categories(bike_id);

-- RLS
ALTER TABLE maintenance_categories ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own categories"
  ON maintenance_categories FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own categories"
  ON maintenance_categories FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own categories"
  ON maintenance_categories FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own categories"
  ON maintenance_categories FOR DELETE
  USING (auth.uid() = user_id);
```

**初期カテゴリ（アプリインストール時に自動作成）:**
```json
[
  {
    "name": "オイル交換",
    "icon": "oil_barrel",
    "color": "#FFA726",
    "notification_enabled": true,
    "notification_interval_days": 90,
    "is_default": true
  },
  {
    "name": "タイヤ交換",
    "icon": "tire",
    "color": "#66BB6A",
    "notification_enabled": true,
    "notification_interval_days": 730,
    "is_default": true
  },
  {
    "name": "チェーン清掃・注油",
    "icon": "chain",
    "color": "#42A5F5",
    "notification_enabled": true,
    "notification_interval_days": 30,
    "is_default": true
  },
  {
    "name": "ブレーキパッド交換",
    "icon": "brake",
    "color": "#EF5350",
    "notification_enabled": true,
    "notification_interval_days": 365,
    "is_default": true
  },
  {
    "name": "バッテリー交換",
    "icon": "battery",
    "color": "#FDD835",
    "notification_enabled": true,
    "notification_interval_days": 730,
    "is_default": true
  },
  {
    "name": "エアクリーナー清掃",
    "icon": "air_filter",
    "color": "#26C6DA",
    "notification_enabled": false,
    "is_default": true
  },
  {
    "name": "プラグ交換",
    "icon": "spark_plug",
    "color": "#AB47BC",
    "notification_enabled": false,
    "is_default": true
  },
  {
    "name": "車検",
    "icon": "inspection",
    "color": "#FF7043",
    "notification_enabled": true,
    "notification_interval_days": 730,
    "is_default": true
  },
  {
    "name": "洗車",
    "icon": "wash",
    "color": "#29B6F6",
    "notification_enabled": false,
    "is_default": true
  },
  {
    "name": "その他",
    "icon": "more",
    "color": "#78909C",
    "notification_enabled": false,
    "is_default": true
  }
]
```

### 4. maintenance_records テーブル
メンテナンス実施記録

```sql
CREATE TABLE maintenance_records (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  bike_id uuid NOT NULL REFERENCES bikes(id) ON DELETE CASCADE,
  category_id uuid REFERENCES maintenance_categories(id) ON DELETE SET NULL,
  
  -- 記録情報
  date date NOT NULL,
  title text,          -- タイトル（オプション）
  description text,    -- 詳細メモ
  cost decimal(10, 2), -- 費用
  
  -- メンテナンス場所
  shop_name text,      -- ショップ名（オプション）
  
  -- 走行距離（将来の拡張用）
  mileage integer,     -- 実施時の走行距離
  
  -- メタ情報
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  is_deleted boolean DEFAULT false
);

-- インデックス
CREATE INDEX idx_maintenance_records_user_id ON maintenance_records(user_id);
CREATE INDEX idx_maintenance_records_bike_id ON maintenance_records(bike_id);
CREATE INDEX idx_maintenance_records_category_id ON maintenance_records(category_id);
CREATE INDEX idx_maintenance_records_date ON maintenance_records(date);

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

**サンプルデータ:**
```json
{
  "id": "660e8400-e29b-41d4-a716-446655440000",
  "user_id": "123e4567-e89b-12d3-a456-426614174000",
  "bike_id": "550e8400-e29b-41d4-a716-446655440000",
  "category_id": "770e8400-e29b-41d4-a716-446655440000",
  "date": "2024-11-20",
  "title": "定期オイル交換",
  "description": "10W-40のエンジンオイルに交換。フィルターも新品に。",
  "cost": 5500.00,
  "shop_name": "バイクショップ太郎",
  "mileage": 8500,
  "created_at": "2024-11-20T10:30:00Z",
  "updated_at": "2024-11-20T10:30:00Z",
  "is_deleted": false
}
```

### 5. maintenance_images テーブル
メンテナンス記録に添付された画像

```sql
CREATE TABLE maintenance_images (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  maintenance_record_id uuid NOT NULL REFERENCES maintenance_records(id) ON DELETE CASCADE,
  
  -- 画像情報
  image_url text NOT NULL,      -- Supabase Storageのフルパス
  thumbnail_url text,           -- サムネイルURL（オプション）
  caption text,                 -- 画像の説明（オプション）
  
  -- 並び順
  sort_order integer DEFAULT 0,
  
  -- メタ情報
  created_at timestamp with time zone DEFAULT now(),
  is_deleted boolean DEFAULT false
);

-- インデックス
CREATE INDEX idx_maintenance_images_record_id ON maintenance_images(maintenance_record_id);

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

### 6. scheduled_notifications テーブル
予約済み通知の管理（ローカル通知のバックアップ用）

```sql
CREATE TABLE scheduled_notifications (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  bike_id uuid NOT NULL REFERENCES bikes(id) ON DELETE CASCADE,
  maintenance_record_id uuid REFERENCES maintenance_records(id) ON DELETE CASCADE,
  category_id uuid REFERENCES maintenance_categories(id) ON DELETE SET NULL,
  
  -- 通知情報
  notification_id integer NOT NULL,  -- ローカル通知のID
  title text NOT NULL,
  body text NOT NULL,
  scheduled_date timestamp with time zone NOT NULL,
  
  -- ステータス
  is_delivered boolean DEFAULT false,
  delivered_at timestamp with time zone,
  
  -- メタ情報
  created_at timestamp with time zone DEFAULT now()
);

-- インデックス
CREATE INDEX idx_scheduled_notifications_user_id ON scheduled_notifications(user_id);
CREATE INDEX idx_scheduled_notifications_scheduled_date ON scheduled_notifications(scheduled_date);
CREATE INDEX idx_scheduled_notifications_is_delivered ON scheduled_notifications(is_delivered);

-- RLS
ALTER TABLE scheduled_notifications ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own notifications"
  ON scheduled_notifications FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own notifications"
  ON scheduled_notifications FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own notifications"
  ON scheduled_notifications FOR UPDATE
  USING (auth.uid() = user_id);
```

## Supabase Storage構造

```
bikes/
  {user_id}/
    {bike_id}/
      bike_image.jpg

maintenance/
  {user_id}/
    {maintenance_record_id}/
      image_1.jpg
      image_2.jpg
      image_3.jpg
      ...
```

### Storage Policy
```sql
-- bikes バケット
CREATE POLICY "Users can upload their bike images"
  ON storage.objects FOR INSERT
  WITH CHECK (
    bucket_id = 'bikes' AND
    (storage.foldername(name))[1] = auth.uid()::text
  );

CREATE POLICY "Users can view their bike images"
  ON storage.objects FOR SELECT
  USING (
    bucket_id = 'bikes' AND
    (storage.foldername(name))[1] = auth.uid()::text
  );

-- maintenance バケット
CREATE POLICY "Users can upload their maintenance images"
  ON storage.objects FOR INSERT
  WITH CHECK (
    bucket_id = 'maintenance' AND
    (storage.foldername(name))[1] = auth.uid()::text
  );

CREATE POLICY "Users can view their maintenance images"
  ON storage.objects FOR SELECT
  USING (
    bucket_id = 'maintenance' AND
    (storage.foldername(name))[1] = auth.uid()::text
  );
```

## データフロー例

### 1. メンテナンス記録作成フロー
```
1. ユーザーがメンテナンス実施を記録
   ↓
2. maintenance_records に INSERT
   - date, category_id, cost, description 等
   ↓
3. 画像がある場合
   - 画像を圧縮
   - Supabase Storage にアップロード
   - maintenance_images に INSERT
   ↓
4. 通知が有効な場合
   - 次回メンテナンス日を計算
   - ローカル通知を予約
   - scheduled_notifications に INSERT
```

### 2. 集計クエリ例
```sql
-- 月次費用集計
SELECT
  date_trunc('month', date) as month,
  SUM(cost) as total_cost
FROM maintenance_records
WHERE
  user_id = 'xxx'
  AND bike_id = 'yyy'
  AND is_deleted = false
GROUP BY date_trunc('month', date)
ORDER BY month DESC;

-- カテゴリ別集計
SELECT
  mc.name as category_name,
  COUNT(mr.id) as record_count,
  SUM(mr.cost) as total_cost
FROM maintenance_records mr
JOIN maintenance_categories mc ON mr.category_id = mc.id
WHERE
  mr.user_id = 'xxx'
  AND mr.bike_id = 'yyy'
  AND mr.is_deleted = false
GROUP BY mc.id, mc.name
ORDER BY total_cost DESC;
```
