-- ============================================================================
-- 06_GAMIFICATION_TRIGGERS.SQL — OTOMATISASI ACHIEVEMENT, REWARD & ACTIVITY LOGS
-- WAJIB dijalankan SETELAH 02_seed.sql dan 05_notification_triggers.sql
-- ============================================================================

-- Helper: Buka achievement yang memenuhi syarat + berikan reward voucher aktif otomatis
CREATE OR REPLACE FUNCTION public.grant_eligible_achievements(
  p_user_data_id UUID,
  p_rule_type  VARCHAR(30),
  p_value      INT
) RETURNS VOID AS '
DECLARE
  v_ach RECORD;
  v_rew RECORD;
BEGIN
  FOR v_ach IN
    SELECT a.id
    FROM public.achievements a
    WHERE a.rule_type = p_rule_type
      AND a.rule_value <= p_value
      AND NOT EXISTS (
        SELECT 1 FROM public.user_achievements ua
        WHERE ua.user_data_id = p_user_data_id
          AND ua.achievement_id = a.id
      )
  LOOP
    INSERT INTO public.user_achievements (user_data_id, achievement_id)
    VALUES (p_user_data_id, v_ach.id)
    ON CONFLICT (user_data_id, achievement_id) DO NOTHING;

    FOR v_rew IN
      SELECT ar.voucher_id
      FROM public.achievement_rewards ar
      JOIN public.vouchers v ON v.id = ar.voucher_id
      WHERE ar.achievement_id = v_ach.id
        AND v.is_active = TRUE
    LOOP
      INSERT INTO public.user_vouchers (user_data_id, voucher_id, is_used)
      VALUES (p_user_data_id, v_rew.voucher_id, FALSE);
    END LOOP;
  END LOOP;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- 1. Trigger Mood Check-In: Hitung streak beruntun -> Log Aktivitas -> Cek Achievement
CREATE OR REPLACE FUNCTION public.handle_mood_checkin_gamification()
RETURNS TRIGGER AS '
DECLARE
  v_streak     INT := 0;
  v_check_date DATE := NEW.recorded_date;
  v_exists     BOOLEAN;
BEGIN
  LOOP
    SELECT EXISTS (
      SELECT 1 FROM public.mood_records
      WHERE user_data_id = NEW.user_data_id
        AND recorded_date = v_check_date
    ) INTO v_exists;

    EXIT WHEN NOT v_exists;
    v_streak := v_streak + 1;
    v_check_date := v_check_date - 1;
  END LOOP;

  INSERT INTO public.user_activity_logs (user_data_id, action, description)
  VALUES (
    NEW.user_data_id,
    ''CHECKIN_MOOD'',
    ''Mengisi Pohon Kehidupan harian (Streak ke-'' || v_streak || '').''
  );

  PERFORM public.grant_eligible_achievements(NEW.user_data_id, ''mood_streak'', v_streak);
  RETURN NEW;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP TRIGGER IF EXISTS trg_gamification_mood_checkin ON public.mood_records;
CREATE TRIGGER trg_gamification_mood_checkin
  AFTER INSERT ON public.mood_records
  FOR EACH ROW EXECUTE FUNCTION public.handle_mood_checkin_gamification();

-- 2. Trigger Diary Baru: Hitung total diary aktif -> Log Aktivitas -> Cek Achievement
CREATE OR REPLACE FUNCTION public.handle_diary_create_gamification()
RETURNS TRIGGER AS '
DECLARE
  v_diary_count INT;
BEGIN
  SELECT COUNT(*) INTO v_diary_count
  FROM public.diaries
  WHERE user_data_id = NEW.user_data_id
    AND deleted_at IS NULL;

  INSERT INTO public.user_activity_logs (user_data_id, action, description)
  VALUES (
    NEW.user_data_id,
    ''CREATE_DIARY'',
    left(''Menulis diary baru: '' || COALESCE(NEW.title, ''Tanpa Judul''), 255)
  );

  PERFORM public.grant_eligible_achievements(NEW.user_data_id, ''diary_count'', v_diary_count);
  RETURN NEW;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP TRIGGER IF EXISTS trg_gamification_diary_create ON public.diaries;
CREATE TRIGGER trg_gamification_diary_create
  AFTER INSERT ON public.diaries
  FOR EACH ROW EXECUTE FUNCTION public.handle_diary_create_gamification();

-- 3. Trigger Sesi Konseling Baru: Catat Log Aktivitas Booking
CREATE OR REPLACE FUNCTION public.handle_session_create_activity_log()
RETURNS TRIGGER AS '
BEGIN
  INSERT INTO public.user_activity_logs (user_data_id, action, description)
  VALUES (
    NEW.client_user_data_id,
    ''BOOK_SESSION'',
    ''Membuat pemesanan sesi konseling ('' || NEW.id || '').''
  );
  RETURN NEW;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP TRIGGER IF EXISTS trg_activity_log_book_session ON public.counseling_sessions;
CREATE TRIGGER trg_activity_log_book_session
  AFTER INSERT ON public.counseling_sessions
  FOR EACH ROW EXECUTE FUNCTION public.handle_session_create_activity_log();