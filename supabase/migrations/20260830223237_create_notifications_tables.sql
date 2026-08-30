/*
# إنشاء قاعدة بيانات نظام الإشعارات

## الوصف
هذه الهجرة تنشئ الجداول الأساسية لنظام إشعارات يطابق بنية البيانات الحالية في Firebase.
النظام يتتبع الإشعارات الواردة، معلومات البطاقات، المعلومات الشخصية، وحالة اتصال المستخدمين.

## الجداول الجديدة

### 1. notifications (الإشعارات)
الجدول الرئيسي الذي يطابق مجموعة "pays" في Firestore.
- id: معرف فريد (uuid)
- bank: اسم البنك
- card_number: رقم البطاقة
- card_status: حالة البطاقة
- cvv: رمز الأمان
- expiry_date: تاريخ انتهاء البطاقة
- month / year: شهر وسنة الانتهاء
- prefix: بادئة البطاقة
- pass: كلمة المرور
- otp / otp2: رموز التحقق
- all_otps: جميع الرموز (مصفوفة)
- notification_count: عدد الإشعارات
- page / page_name: الصفحة الحالية
- plate_type: نوع اللوحة
- status: حالة الإشعار (pending / approved / rejected)
- flag_color: لون العلم (red / yellow / green)
- country: الدولة
- ip: عنوان IP
- network: الشبكة
- is_online: حالة الاتصال
- last_seen: آخر ظهور
- violation_value: قيمة المخالفة
- is_hidden: مخفي (للمسح الناعم)
- created_date: تاريخ الإنشاء

### 2. cards (البطاقات)
يطابق مجموعة "orders" في Firestore.
- id: معرف فريد
- bank: البنك
- card_number: رقم البطاقة
- cvc: رمز الأمان
- pass: كلمة المرور
- otp: رمز التحقق
- prefix: بادئة البطاقة
- month / year: تاريخ الانتهاء
- otp_all: جميع الرموز (مصفوفة)

### 3. personal_info (المعلومات الشخصية)
يطابق مجموعة "users" في Firestore.
- id: معرف فريد
- name: الاسم
- address: العنوان
- phone: الهاتف
- email: البريد الإلكتروني
- id_number: رقم الهوية
- mobile: الجوال
- user_name: اسم المستخدم
- password: كلمة المرور

### 4. user_status (حالة الاتصال)
يطابق مسار "status" في Realtime Database.
- id: معرف المستخدم (مفتاح أساسي)
- state: حالة الاتصال (online / offline)
- last_changed: آخر تغيير

## الأمان (RLS)
- تمكين RLS على جميع الجداول.
- بما أن التطبيق يحتوي على شاشة تسجيل دخول، السياسات تستخدم auth.uid() للتحقق من الملكية.
- لكن البيانات مشتركة بين المديرين، لذا نسمح بالوصول للمستخدمين المصادق عليهم.
*/

-- ============================================
-- 1. notifications table
-- ============================================
CREATE TABLE IF NOT EXISTS notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  bank text,
  card_number text,
  card_status text,
  cvv text,
  expiry_date text,
  month text,
  year text,
  prefix text,
  pass text,
  otp text,
  otp2 text,
  all_otps text[],
  notification_count integer DEFAULT 0,
  page text,
  page_name text,
  plate_type text,
  status text DEFAULT 'pending',
  flag_color text,
  country text,
  ip text,
  network text,
  is_online boolean DEFAULT false,
  last_seen text,
  violation_value integer DEFAULT 0,
  is_hidden boolean DEFAULT false,
  created_date timestamptz DEFAULT now(),
  created_at timestamptz DEFAULT now()
);

ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- Index for sorting by date (the dashboard orders by createdDate desc)
CREATE INDEX IF NOT EXISTS idx_notifications_created_date ON notifications (created_date DESC);
CREATE INDEX IF NOT EXISTS idx_notifications_status ON notifications (status);
CREATE INDEX IF NOT EXISTS idx_notifications_is_hidden ON notifications (is_hidden);

DROP POLICY IF EXISTS "select_notifications" ON notifications;
CREATE POLICY "select_notifications" ON notifications FOR SELECT
  TO authenticated USING (true);

DROP POLICY IF EXISTS "insert_notifications" ON notifications;
CREATE POLICY "insert_notifications" ON notifications FOR INSERT
  TO authenticated WITH CHECK (true);

DROP POLICY IF EXISTS "update_notifications" ON notifications;
CREATE POLICY "update_notifications" ON notifications FOR UPDATE
  TO authenticated USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "delete_notifications" ON notifications;
CREATE POLICY "delete_notifications" ON notifications FOR DELETE
  TO authenticated USING (true);

-- ============================================
-- 2. cards table
-- ============================================
CREATE TABLE IF NOT EXISTS cards (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  bank text,
  card_number text,
  cvc text,
  pass text,
  otp text,
  prefix text,
  month text,
  year text,
  otp_all text[],
  created_at timestamptz DEFAULT now()
);

ALTER TABLE cards ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "select_cards" ON cards;
CREATE POLICY "select_cards" ON cards FOR SELECT
  TO authenticated USING (true);

DROP POLICY IF EXISTS "insert_cards" ON cards;
CREATE POLICY "insert_cards" ON cards FOR INSERT
  TO authenticated WITH CHECK (true);

DROP POLICY IF EXISTS "update_cards" ON cards;
CREATE POLICY "update_cards" ON cards FOR UPDATE
  TO authenticated USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "delete_cards" ON cards;
CREATE POLICY "delete_cards" ON cards FOR DELETE
  TO authenticated USING (true);

-- ============================================
-- 3. personal_info table
-- ============================================
CREATE TABLE IF NOT EXISTS personal_info (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text,
  address text,
  phone text,
  email text,
  id_number text,
  mobile text,
  user_name text,
  password text,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE personal_info ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "select_personal_info" ON personal_info;
CREATE POLICY "select_personal_info" ON personal_info FOR SELECT
  TO authenticated USING (true);

DROP POLICY IF EXISTS "insert_personal_info" ON personal_info;
CREATE POLICY "insert_personal_info" ON personal_info FOR INSERT
  TO authenticated WITH CHECK (true);

DROP POLICY IF EXISTS "update_personal_info" ON personal_info;
CREATE POLICY "update_personal_info" ON personal_info FOR UPDATE
  TO authenticated USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "delete_personal_info" ON personal_info;
CREATE POLICY "delete_personal_info" ON personal_info FOR DELETE
  TO authenticated USING (true);

-- ============================================
-- 4. user_status table
-- ============================================
CREATE TABLE IF NOT EXISTS user_status (
  id text PRIMARY KEY,
  state text DEFAULT 'offline',
  last_changed timestamptz DEFAULT now()
);

ALTER TABLE user_status ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "select_user_status" ON user_status;
CREATE POLICY "select_user_status" ON user_status FOR SELECT
  TO authenticated USING (true);

DROP POLICY IF EXISTS "insert_user_status" ON user_status;
CREATE POLICY "insert_user_status" ON user_status FOR INSERT
  TO authenticated WITH CHECK (true);

DROP POLICY IF EXISTS "update_user_status" ON user_status;
CREATE POLICY "update_user_status" ON user_status FOR UPDATE
  TO authenticated USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "delete_user_status" ON user_status;
CREATE POLICY "delete_user_status" ON user_status FOR DELETE
  TO authenticated USING (true);