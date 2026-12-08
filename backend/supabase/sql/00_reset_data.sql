-- ============================================================================
-- 00_RESET_DATA.SQL — KHUSUS DEVELOPMENT
-- Mengosongkan isi data seluruh tabel tanpa menghapus struktur, trigger, & view
-- ============================================================================

-- 1. Kosongkan seluruh 25 tabel public sekaligus
TRUNCATE TABLE
  public.user_activity_logs,
  public.notifications,
  public.user_achievements,
  public.achievements,
  public.user_vouchers,
  public.mail_attachments,
  public.mail_messages,
  public.mail_rooms,
  public.counseling_notes,
  public.counseling_sessions,
  public.transaction_details,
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

-- 2. Hapus akun di auth.users agar tidak bentrok saat re-seed
--    (Saat muncul pop-up peringatan destructive query di Supabase, klik Run query)
DELETE FROM auth.users;