-- ============================================================================
-- 00_RESET_DATA.SQL — KHUSUS DEVELOPMENT (FULL RESET)
-- ============================================================================

-- 1. Bersihkan policy storage terlebih dahulu (ada yang bergantung pada is_admin())
DROP POLICY IF EXISTS "avatars_public_read" ON storage.objects;
DROP POLICY IF EXISTS "avatars_owner_insert" ON storage.objects;
DROP POLICY IF EXISTS "avatars_owner_update" ON storage.objects;
DROP POLICY IF EXISTS "avatars_owner_delete" ON storage.objects;
DROP POLICY IF EXISTS "mail_attachments_storage_select" ON storage.objects;
DROP POLICY IF EXISTS "mail_attachments_storage_insert" ON storage.objects;
DROP POLICY IF EXISTS "verification_docs_storage_select" ON storage.objects;
DROP POLICY IF EXISTS "verification_docs_storage_insert" ON storage.objects;
DROP POLICY IF EXISTS "verification_docs_storage_delete" ON storage.objects;
DROP POLICY IF EXISTS "master_assets_public_read" ON storage.objects;
DROP POLICY IF EXISTS "master_assets_admin_insert" ON storage.objects;
DROP POLICY IF EXISTS "master_assets_admin_update" ON storage.objects;
DROP POLICY IF EXISTS "master_assets_admin_delete" ON storage.objects;

-- 2. Hapus view & seluruh tabel public
DROP VIEW IF EXISTS public.counselor_ratings_view;
DROP VIEW IF EXISTS public.counselor_verification_status_view;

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
  public.verification_docs,
  public.verification_reviews,
  public.verification_requests,
  public.counselor_verification_docs,
  public.counselor_details,
  public.user_data,
  public.profiles,
  public.user_roles
CASCADE;

-- 3. Hapus trigger & function
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS public.handle_new_auth_user() CASCADE;
DROP FUNCTION IF EXISTS public.handle_new_counseling_session() CASCADE;
DROP FUNCTION IF EXISTS public.handle_new_mail_message_notification() CASCADE;
DROP FUNCTION IF EXISTS public.handle_transaction_paid_notification() CASCADE;
DROP FUNCTION IF EXISTS public.handle_counseling_session_status_notification() CASCADE;
DROP FUNCTION IF EXISTS public.handle_new_counseling_note_notification() CASCADE;
DROP FUNCTION IF EXISTS public.handle_new_user_voucher_notification() CASCADE;
DROP FUNCTION IF EXISTS public.handle_new_user_achievement_notification() CASCADE;
DROP FUNCTION IF EXISTS public.handle_counselor_verification_notification() CASCADE;
DROP FUNCTION IF EXISTS public.handle_mood_checkin_gamification() CASCADE;
DROP FUNCTION IF EXISTS public.handle_diary_create_gamification() CASCADE;
DROP FUNCTION IF EXISTS public.handle_session_create_activity_log() CASCADE;
DROP FUNCTION IF EXISTS public.grant_eligible_achievements(UUID, VARCHAR, INT) CASCADE;
DROP FUNCTION IF EXISTS public.insert_counseling_schedules_batch(JSONB) CASCADE;
DROP FUNCTION IF EXISTS public.admin_create_user(TEXT, TEXT, TEXT, TEXT, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, INT, VARCHAR) CASCADE;
DROP FUNCTION IF EXISTS public.admin_soft_delete_user(UUID) CASCADE;
DROP FUNCTION IF EXISTS public.protect_user_data_sensitive_cols() CASCADE;
DROP FUNCTION IF EXISTS public.prevent_duplicate_pending_verification_request() CASCADE;
DROP FUNCTION IF EXISTS public.is_admin() CASCADE;
DROP FUNCTION IF EXISTS public.get_email_by_username(TEXT) CASCADE;
DROP FUNCTION IF EXISTS public.trg_set_updated_at() CASCADE;
DROP FUNCTION IF EXISTS public.trg_auto_generate_id() CASCADE;
DROP FUNCTION IF EXISTS public.generate_custom_id(TEXT, TEXT, TEXT, BOOLEAN) CASCADE;
DROP FUNCTION IF EXISTS public.trg_set_user_voucher_expiry() CASCADE;
DROP FUNCTION IF EXISTS public.claim_eligible_monthly_vouchers() CASCADE;
DROP FUNCTION IF EXISTS public.expire_overdue_pending_transactions() CASCADE;
DROP FUNCTION IF EXISTS public.send_mail_message_with_attachments(VARCHAR, VARCHAR, JSONB) CASCADE;

-- 4. Hapus akun di auth.users agar tidak bentrok saat re-seed
DELETE FROM auth.users;