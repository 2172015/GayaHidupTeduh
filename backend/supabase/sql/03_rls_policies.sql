-- ============================================================================
-- RLS POLICIES — MODUL A: AUTENTIKASI & PROFIL
-- ============================================================================

ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.counselor_details ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_settings ENABLE ROW LEVEL SECURITY;

-- 1. user_roles: semua user yang login boleh membaca master role
DROP POLICY IF EXISTS "user_roles_select_authenticated" ON public.user_roles;
CREATE POLICY "user_roles_select_authenticated"
  ON public.user_roles FOR SELECT
  TO authenticated
  USING (true);

-- 2. profiles: user yang login bisa baca profil (klien butuh lihat profil konselor & sebaliknya),
--    namun hanya boleh mengubah profil miliknya sendiri
DROP POLICY IF EXISTS "profiles_select_authenticated" ON public.profiles;
CREATE POLICY "profiles_select_authenticated"
  ON public.profiles FOR SELECT
  TO authenticated
  USING (deleted_at IS NULL);

DROP POLICY IF EXISTS "profiles_update_own" ON public.profiles;
CREATE POLICY "profiles_update_own"
  ON public.profiles FOR UPDATE
  TO authenticated
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- 3. counselor_details: semua user yang login boleh melihat daftar & tarif konselor
DROP POLICY IF EXISTS "counselor_details_select_authenticated" ON public.counselor_details;
CREATE POLICY "counselor_details_select_authenticated"
  ON public.counselor_details FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "counselor_details_update_own" ON public.counselor_details;
CREATE POLICY "counselor_details_update_own"
  ON public.counselor_details FOR UPDATE
  TO authenticated
  USING (auth.uid() = counselor_id)
  WITH CHECK (auth.uid() = counselor_id);

-- 4. user_settings: hanya pemilik akun yang bisa membaca & mengubah pengaturannya sendiri
DROP POLICY IF EXISTS "user_settings_select_own" ON public.user_settings;
CREATE POLICY "user_settings_select_own"
  ON public.user_settings FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "user_settings_update_own" ON public.user_settings;
CREATE POLICY "user_settings_update_own"
  ON public.user_settings FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);