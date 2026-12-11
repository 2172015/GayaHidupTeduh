-- ============================================================================
-- 00_RESET_DATA.SQL — KHUSUS DEVELOPMENT (FULL RESET)
-- Menghapus seluruh struktur public (27 tabel, view, trigger, function) & auth.users
-- agar 01_schema.sql -> 02_seed.sql -> 03_rls_policies.sql bisa dijalankan ulang bersih
-- ============================================================================

DROP VIEW IF EXISTS public.counselor_ratings_view;

DROP TABLE IF EXISTS
  public.user_activity_logs,
  public.notifications,
  public.user_achievements,
  public.achievement_rewards,
  public.achievements,
  public.used_vouchers,
  public.user_vouchers,
  public.mail_attachments,
  public.mail_messages,
  public.mail_rooms,
  public.counseling_notes,
  public.transaction_details,
  public.counseling_sessions,
  public.transactions,
  public.vouchers,
  public.counseling_schedules,
  public.schedule_templates,
  public.mood_details,
  public.mood_records,
  public.mood_dimensions,
  public.diary_details,
  public.diaries,
  public.diary_aspects,
  public.user_settings,
  public.counselor_details,
  public.profiles,
  public.user_roles
CASCADE;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS public.handle_new_auth_user();
DROP FUNCTION IF EXISTS public.handle_new_counseling_session();
DROP FUNCTION IF EXISTS public.get_email_by_username(TEXT);
DROP FUNCTION IF EXISTS public.trg_set_updated_at();
DROP FUNCTION IF EXISTS public.trg_auto_generate_id();
DROP FUNCTION IF EXISTS public.generate_custom_id(TEXT, TEXT, TEXT, BOOLEAN);

-- Hapus akun di auth.users agar tidak bentrok saat re-seed
-- (Jika muncul pop-up peringatan destructive query di Supabase, klik Run query)
DELETE FROM auth.users;