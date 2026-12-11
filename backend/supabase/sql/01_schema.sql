-- ============================================================================
-- 01_SCHEMA.SQL — GAYA HIDUP TEDUH (REVISI FINAL)
-- 27 Public Tables (+ auth.users = 28 Tables), Triggers, Indexes, Realtime & Views
-- Konvensi FK: <nama_tabel_tunggal>_<PK>, seluruh FK NOT NULL
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;

-- ============================================================================
-- A. HELPER FUNCTIONS (ID GENERATOR, UPDATED_AT, USERNAME LOGIN)
-- ============================================================================

CREATE OR REPLACE FUNCTION public.generate_custom_id(
  p_prefix TEXT,
  p_table TEXT,
  p_column TEXT,
  p_with_date BOOLEAN DEFAULT TRUE
) RETURNS VARCHAR AS '
DECLARE
  v_date_str TEXT := '''';
  v_pattern TEXT;
  v_last_id TEXT;
  v_next_num INT;
  v_lock_key BIGINT;
BEGIN
  IF p_with_date THEN
    v_date_str := to_char(NOW() AT TIME ZONE ''Asia/Jakarta'', ''DDMMYY'');
  END IF;

  v_pattern := p_prefix || v_date_str;
  v_lock_key := hashtext(''idgen_'' || p_table || ''_'' || v_pattern);
  PERFORM pg_advisory_xact_lock(v_lock_key);

  EXECUTE format(
    ''SELECT MAX(%I) FROM public.%I WHERE %I LIKE %L'',
    p_column, p_table, p_column, v_pattern || ''%''
  ) INTO v_last_id;

  IF v_last_id IS NULL THEN
    v_next_num := 1;
  ELSE
    v_next_num := COALESCE(
      NULLIF(regexp_replace(substring(v_last_id FROM length(v_pattern) + 1), ''[^0-9]'', '''', ''g''), ''''),
      ''0''
    )::INT + 1;
  END IF;

  RETURN v_pattern || lpad(v_next_num::TEXT, 3, ''0'');
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

CREATE OR REPLACE FUNCTION public.trg_auto_generate_id()
RETURNS TRIGGER AS '
BEGIN
  IF NEW.id IS NULL OR btrim(NEW.id) = '''' THEN
    NEW.id := public.generate_custom_id(
      TG_ARGV[0],
      TG_TABLE_NAME,
      ''id'',
      (TG_ARGV[1])::BOOLEAN
    );
  END IF;
  RETURN NEW;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

CREATE OR REPLACE FUNCTION public.trg_set_updated_at()
RETURNS TRIGGER AS '
BEGIN
  NEW.updated_at := NOW();
  RETURN NEW;
END;
' LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION public.get_email_by_username(p_username TEXT)
RETURNS TEXT AS '
DECLARE
  v_email TEXT;
BEGIN
  SELECT u.email INTO v_email
  FROM auth.users u
  JOIN public.profiles p ON p.id = u.id
  WHERE lower(p.username) = lower(btrim(p_username))
    AND p.deleted_at IS NULL
  LIMIT 1;

  RETURN v_email;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth;

-- ============================================================================
-- B. DDL — MODUL A: AUTENTIKASI, PENGGUNA & PENGATURAN (4 TABEL)
-- ============================================================================

CREATE TABLE public.user_roles (
  id VARCHAR(8) PRIMARY KEY,
  role_name VARCHAR(20) NOT NULL UNIQUE,
  description VARCHAR(255)
);

CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  user_code VARCHAR(15) NOT NULL UNIQUE,
  user_role_id VARCHAR(8) NOT NULL REFERENCES public.user_roles(id),
  full_name VARCHAR(100) NOT NULL,
  username VARCHAR(30) NOT NULL UNIQUE,
  gender VARCHAR(20),
  avatar_asset VARCHAR(100),
  phone VARCHAR(20),
  bio VARCHAR(255),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at TIMESTAMPTZ NULL
);

CREATE TABLE public.counselor_details (
  profile_id UUID PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  profession_title VARCHAR(100) NOT NULL,
  default_fee INT NOT NULL DEFAULT 0 CHECK (default_fee >= 0),
  is_verified BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.user_settings (
  profile_id UUID PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  settings JSONB NOT NULL DEFAULT '{"daily_reminder": true, "reminder_time": "20:00", "theme": "teduh_light", "language": "system"}'::jsonb,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================================
-- C. DDL — MODUL B: DIARY & MOOD TRACKING (6 TABEL)
-- ============================================================================

CREATE TABLE public.diary_aspects (
  id VARCHAR(8) PRIMARY KEY,
  aspect_category VARCHAR(50) NOT NULL,
  question VARCHAR(255) NOT NULL,
  description VARCHAR(1000),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.diaries (
  created_at TIMESTAMPTZ PRIMARY KEY DEFAULT clock_timestamp(),
  profile_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  title VARCHAR(100) NOT NULL,
  ai_summary TEXT,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at TIMESTAMPTZ NULL
);

CREATE TABLE public.diary_details (
  diary_created_at TIMESTAMPTZ NOT NULL REFERENCES public.diaries(created_at) ON DELETE CASCADE,
  diary_aspect_id VARCHAR(8) NOT NULL REFERENCES public.diary_aspects(id),
  content VARCHAR(1000),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (diary_created_at, diary_aspect_id)
);

CREATE TABLE public.mood_dimensions (
  id VARCHAR(8) PRIMARY KEY,
  dimension VARCHAR(50) NOT NULL,
  question VARCHAR(255) NOT NULL,
  is_negative BOOLEAN NOT NULL DEFAULT FALSE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.mood_records (
  created_at TIMESTAMPTZ PRIMARY KEY DEFAULT clock_timestamp(),
  profile_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  recorded_date DATE NOT NULL,
  ai_summary TEXT,
  CONSTRAINT uq_mood_record_profile_date UNIQUE (profile_id, recorded_date)
);

CREATE TABLE public.mood_details (
  mood_record_created_at TIMESTAMPTZ NOT NULL REFERENCES public.mood_records(created_at) ON DELETE CASCADE,
  mood_dimension_id VARCHAR(8) NOT NULL REFERENCES public.mood_dimensions(id),
  score SMALLINT NOT NULL CHECK (score BETWEEN 1 AND 5),
  PRIMARY KEY (mood_record_created_at, mood_dimension_id)
);

-- ============================================================================
-- D. DDL — MODUL C: JADWAL, VOUCHER, SESI KONSELING & TRANSAKSI (9 TABEL)
-- ============================================================================

CREATE TABLE public.schedule_templates (
  id VARCHAR(15) PRIMARY KEY,
  profile_id UUID NOT NULL REFERENCES public.profiles(id),
  name VARCHAR(100) NOT NULL,
  slots_json JSONB NOT NULL DEFAULT '[]'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at TIMESTAMPTZ NULL
);

CREATE TABLE public.counseling_schedules (
  id VARCHAR(15) PRIMARY KEY,
  schedule_template_id VARCHAR(15) NOT NULL REFERENCES public.schedule_templates(id),
  profile_id UUID NOT NULL REFERENCES public.profiles(id),
  schedule_date DATE NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  fee INT NOT NULL CHECK (fee >= 0),
  status VARCHAR(20) NOT NULL DEFAULT 'available'
    CHECK (status IN ('available', 'reserved', 'booked', 'closed', 'cancelled')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at TIMESTAMPTZ NULL,
  CHECK (end_time > start_time)
);

CREATE TABLE public.vouchers (
  id VARCHAR(8) PRIMARY KEY,
  code VARCHAR(20) NOT NULL UNIQUE,
  title VARCHAR(100) NOT NULL,
  description VARCHAR(255),
  discount_type VARCHAR(20) NOT NULL
    CHECK (discount_type IN ('fixed_amount', 'percentage', 'free_session')),
  discount_value INT NOT NULL DEFAULT 0 CHECK (discount_value >= 0),
  max_discount_amount INT NULL CHECK (max_discount_amount IS NULL OR max_discount_amount >= 0),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  valid_until TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.user_vouchers (
  id VARCHAR(15) PRIMARY KEY,
  profile_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  voucher_id VARCHAR(8) NOT NULL REFERENCES public.vouchers(id),
  is_used BOOLEAN NOT NULL DEFAULT FALSE,
  acquired_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.counseling_sessions (
  id VARCHAR(15) PRIMARY KEY,
  counseling_schedule_id VARCHAR(15) NOT NULL REFERENCES public.counseling_schedules(id),
  client_profile_id UUID NOT NULL REFERENCES public.profiles(id),
  counselor_profile_id UUID NOT NULL REFERENCES public.profiles(id),
  client_notes VARCHAR(500),
  meet_link VARCHAR(255),
  status VARCHAR(20) NOT NULL DEFAULT 'pending_payment'
    CHECK (status IN ('pending_payment', 'scheduled', 'ongoing', 'completed', 'cancelled')),
  user_rating SMALLINT NULL CHECK (user_rating BETWEEN 1 AND 5),
  user_review VARCHAR(1000),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX uq_active_session_per_schedule
  ON public.counseling_sessions (counseling_schedule_id)
  WHERE status <> 'cancelled';

CREATE TABLE public.counseling_notes (
  id VARCHAR(15) PRIMARY KEY,
  counseling_session_id VARCHAR(15) NOT NULL REFERENCES public.counseling_sessions(id) ON DELETE CASCADE,
  content VARCHAR(1000) NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.transactions (
  id VARCHAR(15) PRIMARY KEY,
  profile_id UUID NOT NULL REFERENCES public.profiles(id),
  payment_method VARCHAR(30) NOT NULL,
  discount_amount INT NOT NULL DEFAULT 0 CHECK (discount_amount >= 0),
  total_payment INT NOT NULL DEFAULT 0 CHECK (total_payment >= 0),
  payment_status VARCHAR(20) NOT NULL DEFAULT 'pending'
    CHECK (payment_status IN ('pending', 'paid', 'failed', 'cancelled', 'refunded')),
  paid_at TIMESTAMPTZ NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at TIMESTAMPTZ NULL
);

CREATE TABLE public.transaction_details (
  transaction_id VARCHAR(15) NOT NULL REFERENCES public.transactions(id) ON DELETE CASCADE,
  counseling_session_id VARCHAR(15) NOT NULL REFERENCES public.counseling_sessions(id),
  subtotal_price INT NOT NULL CHECK (subtotal_price >= 0),
  PRIMARY KEY (transaction_id, counseling_session_id)
);

CREATE TABLE public.used_vouchers (
  transaction_id VARCHAR(15) NOT NULL REFERENCES public.transactions(id) ON DELETE CASCADE,
  user_voucher_id VARCHAR(15) NOT NULL REFERENCES public.user_vouchers(id) ON DELETE RESTRICT,
  used_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (transaction_id, user_voucher_id)
);

-- ============================================================================
-- E. DDL — MODUL D: MAILBOX, GAMIFIKASI & LOGS (8 TABEL)
-- ============================================================================

CREATE TABLE public.mail_rooms (
  counseling_session_id VARCHAR(15) PRIMARY KEY REFERENCES public.counseling_sessions(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.mail_messages (
  id VARCHAR(15) PRIMARY KEY,
  mail_room_counseling_session_id VARCHAR(15) NOT NULL REFERENCES public.mail_rooms(counseling_session_id) ON DELETE CASCADE,
  sender_profile_id UUID NOT NULL REFERENCES public.profiles(id),
  content VARCHAR(1000) NOT NULL,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE public.mail_attachments (
  id VARCHAR(15) PRIMARY KEY,
  mail_message_id VARCHAR(15) NOT NULL REFERENCES public.mail_messages(id) ON DELETE CASCADE,
  file_url VARCHAR(255) NOT NULL,
  file_name VARCHAR(150) NOT NULL,
  file_type VARCHAR(50) NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.achievements (
  id VARCHAR(8) PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  description VARCHAR(255),
  rule_type VARCHAR(30) NOT NULL,
  rule_value INT NOT NULL CHECK (rule_value > 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.achievement_rewards (
  achievement_id VARCHAR(8) NOT NULL REFERENCES public.achievements(id) ON DELETE CASCADE,
  voucher_id VARCHAR(8) NOT NULL REFERENCES public.vouchers(id) ON DELETE RESTRICT,
  PRIMARY KEY (achievement_id, voucher_id)
);

CREATE TABLE public.user_achievements (
  profile_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  achievement_id VARCHAR(8) NOT NULL REFERENCES public.achievements(id),
  acquired_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (profile_id, achievement_id)
);

CREATE TABLE public.notifications (
  id VARCHAR(15) PRIMARY KEY,
  profile_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  title VARCHAR(100) NOT NULL,
  body VARCHAR(255) NOT NULL,
  type VARCHAR(30) NOT NULL,
  reference_id VARCHAR(40) NULL,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at TIMESTAMPTZ NULL
);

CREATE TABLE public.user_activity_logs (
  id VARCHAR(15) PRIMARY KEY,
  profile_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  action VARCHAR(50) NOT NULL,
  description VARCHAR(255),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================================
-- F. INDEXES & REALTIME
-- ============================================================================

CREATE INDEX idx_diaries_profile_active ON public.diaries (profile_id, created_at DESC) WHERE deleted_at IS NULL;
CREATE INDEX idx_mood_records_profile_date ON public.mood_records (profile_id, recorded_date DESC);
CREATE INDEX idx_schedules_counselor_date ON public.counseling_schedules (profile_id, schedule_date) WHERE deleted_at IS NULL;
CREATE INDEX idx_sessions_client ON public.counseling_sessions (client_profile_id, status);
CREATE INDEX idx_sessions_counselor ON public.counseling_sessions (counselor_profile_id, status);
CREATE INDEX idx_mail_messages_room ON public.mail_messages (mail_room_counseling_session_id, created_at ASC, id ASC);
CREATE INDEX idx_notifications_profile_active ON public.notifications (profile_id, is_read, created_at DESC) WHERE deleted_at IS NULL;
CREATE INDEX idx_activity_logs_profile ON public.user_activity_logs (profile_id, created_at DESC);

ALTER PUBLICATION supabase_realtime ADD TABLE public.mail_messages;

-- ============================================================================
-- G. TRIGGERS
-- ============================================================================

CREATE TRIGGER trg_id_user_roles BEFORE INSERT ON public.user_roles
  FOR EACH ROW EXECUTE FUNCTION public.trg_auto_generate_id('ROL', 'false');
CREATE TRIGGER trg_id_diary_aspects BEFORE INSERT ON public.diary_aspects
  FOR EACH ROW EXECUTE FUNCTION public.trg_auto_generate_id('ASP', 'false');
CREATE TRIGGER trg_id_mood_dimensions BEFORE INSERT ON public.mood_dimensions
  FOR EACH ROW EXECUTE FUNCTION public.trg_auto_generate_id('DIM', 'false');
CREATE TRIGGER trg_id_vouchers BEFORE INSERT ON public.vouchers
  FOR EACH ROW EXECUTE FUNCTION public.trg_auto_generate_id('VCH', 'false');
CREATE TRIGGER trg_id_achievements BEFORE INSERT ON public.achievements
  FOR EACH ROW EXECUTE FUNCTION public.trg_auto_generate_id('ACH', 'false');

CREATE TRIGGER trg_id_schedule_templates BEFORE INSERT ON public.schedule_templates
  FOR EACH ROW EXECUTE FUNCTION public.trg_auto_generate_id('TPL', 'true');
CREATE TRIGGER trg_id_counseling_schedules BEFORE INSERT ON public.counseling_schedules
  FOR EACH ROW EXECUTE FUNCTION public.trg_auto_generate_id('SCH', 'true');
CREATE TRIGGER trg_id_transactions BEFORE INSERT ON public.transactions
  FOR EACH ROW EXECUTE FUNCTION public.trg_auto_generate_id('TRX', 'true');
CREATE TRIGGER trg_id_counseling_sessions BEFORE INSERT ON public.counseling_sessions
  FOR EACH ROW EXECUTE FUNCTION public.trg_auto_generate_id('SES', 'true');
CREATE TRIGGER trg_id_counseling_notes BEFORE INSERT ON public.counseling_notes
  FOR EACH ROW EXECUTE FUNCTION public.trg_auto_generate_id('NOT', 'true');
CREATE TRIGGER trg_id_mail_messages BEFORE INSERT ON public.mail_messages
  FOR EACH ROW EXECUTE FUNCTION public.trg_auto_generate_id('MSG', 'true');
CREATE TRIGGER trg_id_mail_attachments BEFORE INSERT ON public.mail_attachments
  FOR EACH ROW EXECUTE FUNCTION public.trg_auto_generate_id('ATT', 'true');
CREATE TRIGGER trg_id_user_vouchers BEFORE INSERT ON public.user_vouchers
  FOR EACH ROW EXECUTE FUNCTION public.trg_auto_generate_id('UVC', 'true');
CREATE TRIGGER trg_id_notifications BEFORE INSERT ON public.notifications
  FOR EACH ROW EXECUTE FUNCTION public.trg_auto_generate_id('NTF', 'true');
CREATE TRIGGER trg_id_user_activity_logs BEFORE INSERT ON public.user_activity_logs
  FOR EACH ROW EXECUTE FUNCTION public.trg_auto_generate_id('LOG', 'true');

CREATE TRIGGER trg_upd_profiles BEFORE UPDATE ON public.profiles FOR EACH ROW EXECUTE FUNCTION public.trg_set_updated_at();
CREATE TRIGGER trg_upd_counselor_details BEFORE UPDATE ON public.counselor_details FOR EACH ROW EXECUTE FUNCTION public.trg_set_updated_at();
CREATE TRIGGER trg_upd_user_settings BEFORE UPDATE ON public.user_settings FOR EACH ROW EXECUTE FUNCTION public.trg_set_updated_at();
CREATE TRIGGER trg_upd_diary_aspects BEFORE UPDATE ON public.diary_aspects FOR EACH ROW EXECUTE FUNCTION public.trg_set_updated_at();
CREATE TRIGGER trg_upd_diaries BEFORE UPDATE ON public.diaries FOR EACH ROW EXECUTE FUNCTION public.trg_set_updated_at();
CREATE TRIGGER trg_upd_diary_details BEFORE UPDATE ON public.diary_details FOR EACH ROW EXECUTE FUNCTION public.trg_set_updated_at();
CREATE TRIGGER trg_upd_mood_dimensions BEFORE UPDATE ON public.mood_dimensions FOR EACH ROW EXECUTE FUNCTION public.trg_set_updated_at();
CREATE TRIGGER trg_upd_schedule_templates BEFORE UPDATE ON public.schedule_templates FOR EACH ROW EXECUTE FUNCTION public.trg_set_updated_at();
CREATE TRIGGER trg_upd_counseling_schedules BEFORE UPDATE ON public.counseling_schedules FOR EACH ROW EXECUTE FUNCTION public.trg_set_updated_at();
CREATE TRIGGER trg_upd_vouchers BEFORE UPDATE ON public.vouchers FOR EACH ROW EXECUTE FUNCTION public.trg_set_updated_at();
CREATE TRIGGER trg_upd_transactions BEFORE UPDATE ON public.transactions FOR EACH ROW EXECUTE FUNCTION public.trg_set_updated_at();
CREATE TRIGGER trg_upd_counseling_sessions BEFORE UPDATE ON public.counseling_sessions FOR EACH ROW EXECUTE FUNCTION public.trg_set_updated_at();
CREATE TRIGGER trg_upd_mail_rooms BEFORE UPDATE ON public.mail_rooms FOR EACH ROW EXECUTE FUNCTION public.trg_set_updated_at();
CREATE TRIGGER trg_upd_achievements BEFORE UPDATE ON public.achievements FOR EACH ROW EXECUTE FUNCTION public.trg_set_updated_at();

CREATE OR REPLACE FUNCTION public.handle_new_auth_user()
RETURNS TRIGGER AS '
DECLARE
  v_user_role_id VARCHAR(8);
  v_prefix TEXT;
  v_user_code VARCHAR(15);
  v_username VARCHAR(30);
  v_full_name VARCHAR(100);
BEGIN
  v_user_role_id := COALESCE(
    NULLIF(NEW.raw_app_meta_data->>''user_role_id'', ''''),
    ''ROL001''
  );

  v_prefix := CASE v_user_role_id
    WHEN ''ROL002'' THEN ''CNS''
    WHEN ''ROL003'' THEN ''ADM''
    ELSE ''CLI''
  END;

  v_user_code := public.generate_custom_id(v_prefix, ''profiles'', ''user_code'', TRUE);
  v_username := COALESCE(
    NULLIF(NEW.raw_user_meta_data->>''username'', ''''),
    left(split_part(NEW.email, ''@'', 1), 24) || ''_'' || substr(NEW.id::text, 1, 5)
  );
  v_full_name := COALESCE(
    NULLIF(NEW.raw_user_meta_data->>''full_name'', ''''),
    split_part(NEW.email, ''@'', 1)
  );

  INSERT INTO public.profiles (
    id, user_code, user_role_id, full_name, username, gender, avatar_asset, phone, bio
  ) VALUES (
    NEW.id,
    v_user_code,
    v_user_role_id,
    v_full_name,
    v_username,
    NEW.raw_user_meta_data->>''gender'',
    COALESCE(
      NULLIF(NEW.raw_user_meta_data->>''avatar_asset'', ''''),
      CASE
        WHEN NEW.raw_user_meta_data->>''gender'' = ''female''
          THEN ''assets/images/profilepicture/female_1.jpg''
        ELSE ''assets/images/profilepicture/male_1.jpg''
      END
    ),
    NEW.raw_user_meta_data->>''phone'',
    left(NEW.raw_user_meta_data->>''bio'', 255)
  );

  INSERT INTO public.user_settings (profile_id)
  VALUES (NEW.id);

  RETURN NEW;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_auth_user();

CREATE OR REPLACE FUNCTION public.handle_new_counseling_session()
RETURNS TRIGGER AS '
BEGIN
  INSERT INTO public.mail_rooms (counseling_session_id)
  VALUES (NEW.id)
  ON CONFLICT (counseling_session_id) DO NOTHING;
  RETURN NEW;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

CREATE TRIGGER trg_auto_create_mail_room
  AFTER INSERT ON public.counseling_sessions
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_counseling_session();

-- ============================================================================
-- H. VIEWS
-- ============================================================================

CREATE OR REPLACE VIEW public.counselor_ratings_view AS
SELECT
  p.id AS counselor_profile_id,
  p.user_code,
  p.full_name,
  p.avatar_asset,
  cd.profession_title,
  cd.default_fee,
  cd.is_verified,
  COUNT(cs.id) FILTER (WHERE cs.status = 'completed') AS total_completed_sessions,
  COUNT(cs.user_rating) AS total_reviews,
  COALESCE(ROUND(AVG(cs.user_rating)::numeric, 2), 0.00) AS average_rating
FROM public.profiles p
JOIN public.counselor_details cd ON cd.profile_id = p.id
LEFT JOIN public.counseling_sessions cs ON cs.counselor_profile_id = p.id
WHERE p.deleted_at IS NULL
GROUP BY p.id, p.user_code, p.full_name, p.avatar_asset, cd.profession_title, cd.default_fee, cd.is_verified;