-- ============================================
-- バイクメンテナンス管理アプリ データベースセットアップ
-- ============================================

-- UUID拡張を有効化
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- 1. bikes テーブル
-- ============================================
CREATE TABLE IF NOT EXISTS bikes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,

  -- 基本情報
  name VARCHAR(100) NOT NULL,
  manufacturer VARCHAR(100),
  model VARCHAR(100) NOT NULL,
  year INTEGER,
  displacement INTEGER,

  -- 購入情報
  purchase_date DATE,
  purchase_price INTEGER,

  -- 車両情報
  license_plate VARCHAR(50),
  vin VARCHAR(50),
  color VARCHAR(50),

  -- 走行距離
  current_mileage INTEGER DEFAULT 0,

  -- 画像
  image_url TEXT,

  -- メタ情報
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  is_deleted BOOLEAN DEFAULT false
);

-- インデックス
CREATE INDEX IF NOT EXISTS idx_bikes_user_id ON bikes(user_id);
CREATE INDEX IF NOT EXISTS idx_bikes_is_deleted ON bikes(is_deleted);

-- RLS (Row Level Security)
ALTER TABLE bikes ENABLE ROW LEVEL SECURITY;

-- RLSポリシー
DROP POLICY IF EXISTS "Users can view their own bikes" ON bikes;
CREATE POLICY "Users can view their own bikes"
  ON bikes FOR SELECT
  USING (auth.uid() = user_id AND is_deleted = false);

DROP POLICY IF EXISTS "Users can insert their own bikes" ON bikes;
CREATE POLICY "Users can insert their own bikes"
  ON bikes FOR INSERT
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own bikes" ON bikes;
CREATE POLICY "Users can update their own bikes"
  ON bikes FOR UPDATE
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete their own bikes" ON bikes;
CREATE POLICY "Users can delete their own bikes"
  ON bikes FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- 2. maintenance_categories テーブル
-- ============================================
CREATE TABLE IF NOT EXISTS maintenance_categories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,

  -- カテゴリ情報
  name VARCHAR(100) NOT NULL,
  icon VARCHAR(50) DEFAULT 'wrench',
  color VARCHAR(20) DEFAULT '#666666',

  -- 通知設定
  notification_enabled BOOLEAN DEFAULT true,
  notification_interval_days INTEGER DEFAULT 90,

  -- 並び順
  sort_order INTEGER DEFAULT 0,

  -- メタ情報
  is_default BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  is_deleted BOOLEAN DEFAULT false
);

-- インデックス
CREATE INDEX IF NOT EXISTS idx_categories_user_id ON maintenance_categories(user_id);
CREATE INDEX IF NOT EXISTS idx_categories_is_default ON maintenance_categories(is_default);

-- RLS
ALTER TABLE maintenance_categories ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view their own and default categories" ON maintenance_categories;
CREATE POLICY "Users can view their own and default categories"
  ON maintenance_categories FOR SELECT
  USING (
    (auth.uid() = user_id OR is_default = true OR user_id IS NULL)
    AND is_deleted = false
  );

DROP POLICY IF EXISTS "Users can insert their own categories" ON maintenance_categories;
CREATE POLICY "Users can insert their own categories"
  ON maintenance_categories FOR INSERT
  WITH CHECK (auth.uid() = user_id AND is_default = false);

DROP POLICY IF EXISTS "Users can update their own categories" ON maintenance_categories;
CREATE POLICY "Users can update their own categories"
  ON maintenance_categories FOR UPDATE
  USING (auth.uid() = user_id AND is_default = false);

DROP POLICY IF EXISTS "Users can delete their own categories" ON maintenance_categories;
CREATE POLICY "Users can delete their own categories"
  ON maintenance_categories FOR DELETE
  USING (auth.uid() = user_id AND is_default = false);

-- 初期データ挿入（デフォルトカテゴリ）
INSERT INTO maintenance_categories (name, icon, color, is_default, notification_enabled, notification_interval_days, sort_order)
VALUES
  ('オイル交換', 'oil_barrel', '#FFA726', true, true, 90, 1),
  ('オイルフィルター交換', 'filter', '#FF7043', true, true, 180, 2),
  ('エアクリーナー交換', 'air_filter', '#26C6DA', true, false, 365, 3),
  ('プラグ交換', 'spark_plug', '#AB47BC', true, false, 365, 4),
  ('チェーン清掃・注油', 'chain', '#42A5F5', true, true, 30, 5),
  ('タイヤ交換（前）', 'tire', '#66BB6A', true, true, 730, 6),
  ('タイヤ交換（後）', 'tire', '#66BB6A', true, true, 730, 7),
  ('ブレーキパッド交換（前）', 'brake', '#EF5350', true, true, 365, 8),
  ('ブレーキパッド交換（後）', 'brake', '#EF5350', true, true, 365, 9),
  ('バッテリー交換', 'battery', '#FDD835', true, true, 1095, 10),
  ('冷却水交換', 'coolant', '#29B6F6', true, false, 730, 11),
  ('車検', 'inspection', '#FF7043', true, true, 730, 12),
  ('法定点検', 'check', '#FFA726', true, true, 365, 13),
  ('洗車', 'wash', '#29B6F6', true, false, 0, 14),
  ('その他', 'more', '#78909C', true, false, 0, 99)
ON CONFLICT DO NOTHING;

-- ============================================
-- 3. maintenance_records テーブル
-- ============================================
CREATE TABLE IF NOT EXISTS maintenance_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  bike_id UUID NOT NULL REFERENCES bikes(id) ON DELETE CASCADE,
  category_id UUID NOT NULL REFERENCES maintenance_categories(id) ON DELETE RESTRICT,

  -- 記録情報
  date DATE NOT NULL,
  title VARCHAR(200),
  description TEXT,
  cost INTEGER DEFAULT 0,

  -- メンテナンス場所
  location VARCHAR(200),

  -- 走行距離
  mileage INTEGER,

  -- メタ情報
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  is_deleted BOOLEAN DEFAULT false
);

-- インデックス
CREATE INDEX IF NOT EXISTS idx_records_user_id ON maintenance_records(user_id);
CREATE INDEX IF NOT EXISTS idx_records_bike_id ON maintenance_records(bike_id);
CREATE INDEX IF NOT EXISTS idx_records_category_id ON maintenance_records(category_id);
CREATE INDEX IF NOT EXISTS idx_records_date ON maintenance_records(date DESC);
CREATE INDEX IF NOT EXISTS idx_records_is_deleted ON maintenance_records(is_deleted);

-- RLS
ALTER TABLE maintenance_records ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view their own records" ON maintenance_records;
CREATE POLICY "Users can view their own records"
  ON maintenance_records FOR SELECT
  USING (auth.uid() = user_id AND is_deleted = false);

DROP POLICY IF EXISTS "Users can insert their own records" ON maintenance_records;
CREATE POLICY "Users can insert their own records"
  ON maintenance_records FOR INSERT
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own records" ON maintenance_records;
CREATE POLICY "Users can update their own records"
  ON maintenance_records FOR UPDATE
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete their own records" ON maintenance_records;
CREATE POLICY "Users can delete their own records"
  ON maintenance_records FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- 4. maintenance_images テーブル
-- ============================================
CREATE TABLE IF NOT EXISTS maintenance_images (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  record_id UUID NOT NULL REFERENCES maintenance_records(id) ON DELETE CASCADE,

  -- 画像情報
  image_url TEXT NOT NULL,
  thumbnail_url TEXT,
  caption TEXT,

  -- 並び順
  sort_order INTEGER DEFAULT 0,

  -- メタ情報
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  is_deleted BOOLEAN DEFAULT false
);

-- インデックス
CREATE INDEX IF NOT EXISTS idx_images_record_id ON maintenance_images(record_id);
CREATE INDEX IF NOT EXISTS idx_images_user_id ON maintenance_images(user_id);

-- RLS
ALTER TABLE maintenance_images ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view their own images" ON maintenance_images;
CREATE POLICY "Users can view their own images"
  ON maintenance_images FOR SELECT
  USING (auth.uid() = user_id AND is_deleted = false);

DROP POLICY IF EXISTS "Users can insert their own images" ON maintenance_images;
CREATE POLICY "Users can insert their own images"
  ON maintenance_images FOR INSERT
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own images" ON maintenance_images;
CREATE POLICY "Users can update their own images"
  ON maintenance_images FOR UPDATE
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete their own images" ON maintenance_images;
CREATE POLICY "Users can delete their own images"
  ON maintenance_images FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- 5. scheduled_notifications テーブル
-- ============================================
CREATE TABLE IF NOT EXISTS scheduled_notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  bike_id UUID NOT NULL REFERENCES bikes(id) ON DELETE CASCADE,
  category_id UUID NOT NULL REFERENCES maintenance_categories(id) ON DELETE CASCADE,
  record_id UUID REFERENCES maintenance_records(id) ON DELETE CASCADE,

  -- 通知情報
  notification_id INTEGER NOT NULL,
  scheduled_date TIMESTAMP WITH TIME ZONE NOT NULL,
  title VARCHAR(200) NOT NULL,
  body TEXT NOT NULL,

  -- ステータス
  is_delivered BOOLEAN DEFAULT false,
  delivered_at TIMESTAMP WITH TIME ZONE,

  -- メタ情報
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE INDEX IF NOT EXISTS idx_scheduled_notifications_user_id ON scheduled_notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_scheduled_notifications_scheduled_date ON scheduled_notifications(scheduled_date);
CREATE INDEX IF NOT EXISTS idx_scheduled_notifications_is_delivered ON scheduled_notifications(is_delivered);

-- RLS
ALTER TABLE scheduled_notifications ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view their own notifications" ON scheduled_notifications;
CREATE POLICY "Users can view their own notifications"
  ON scheduled_notifications FOR SELECT
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert their own notifications" ON scheduled_notifications;
CREATE POLICY "Users can insert their own notifications"
  ON scheduled_notifications FOR INSERT
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own notifications" ON scheduled_notifications;
CREATE POLICY "Users can update their own notifications"
  ON scheduled_notifications FOR UPDATE
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete their own notifications" ON scheduled_notifications;
CREATE POLICY "Users can delete their own notifications"
  ON scheduled_notifications FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- 6. トリガー関数（updated_atの自動更新）
-- ============================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- bikesテーブルのトリガー
DROP TRIGGER IF EXISTS update_bikes_updated_at ON bikes;
CREATE TRIGGER update_bikes_updated_at
  BEFORE UPDATE ON bikes
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- maintenance_categoriesテーブルのトリガー
DROP TRIGGER IF EXISTS update_categories_updated_at ON maintenance_categories;
CREATE TRIGGER update_categories_updated_at
  BEFORE UPDATE ON maintenance_categories
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- maintenance_recordsテーブルのトリガー
DROP TRIGGER IF EXISTS update_records_updated_at ON maintenance_records;
CREATE TRIGGER update_records_updated_at
  BEFORE UPDATE ON maintenance_records
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- 完了メッセージ
-- ============================================
DO $$
BEGIN
  RAISE NOTICE 'データベースセットアップが完了しました！';
  RAISE NOTICE '作成されたテーブル:';
  RAISE NOTICE '  - bikes';
  RAISE NOTICE '  - maintenance_categories (初期データ含む)';
  RAISE NOTICE '  - maintenance_records';
  RAISE NOTICE '  - maintenance_images';
  RAISE NOTICE '  - scheduled_notifications';
  RAISE NOTICE '';
  RAISE NOTICE '次のステップ:';
  RAISE NOTICE '  1. Storageバケットの作成 (bikes, maintenance)';
  RAISE NOTICE '  2. Storageポリシーの設定';
  RAISE NOTICE '  3. Flutterアプリの設定';
END $$;
