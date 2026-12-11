-- ============================================================================
-- 03_RLS_POLICIES.SQL — MODUL A (AUTH & PROFIL) + MODUL B (DIARY & MOOD)
-- ============================================================================

-- ============================================================================
-- MODUL A: AUTENTIKASI, PROFIL & PENGATURAN
-- ============================================================================

ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.counselor_details ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_settings ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "user_roles_select_authenticated" ON public.user_roles;
CREATE POLICY "user_roles_select_authenticated"
  ON public.user_roles FOR SELECT
  TO authenticated
  USING (true);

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

DROP POLICY IF EXISTS "counselor_details_select_authenticated" ON public.counselor_details;
CREATE POLICY "counselor_details_select_authenticated"
  ON public.counselor_details FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "counselor_details_update_own" ON public.counselor_details;
CREATE POLICY "counselor_details_update_own"
  ON public.counselor_details FOR UPDATE
  TO authenticated
  USING (auth.uid() = profile_id)
  WITH CHECK (auth.uid() = profile_id);

DROP POLICY IF EXISTS "user_settings_select_own" ON public.user_settings;
CREATE POLICY "user_settings_select_own"
  ON public.user_settings FOR SELECT
  TO authenticated
  USING (auth.uid() = profile_id);

DROP POLICY IF EXISTS "user_settings_update_own" ON public.user_settings;
CREATE POLICY "user_settings_update_own"
  ON public.user_settings FOR UPDATE
  TO authenticated
  USING (auth.uid() = profile_id)
  WITH CHECK (auth.uid() = profile_id);

-- ============================================================================
-- MODUL B: DIARY (ME & MY EVERYDAY STORY) & MOOD TRACKING (POHON KEHIDUPAN)
-- ============================================================================

ALTER TABLE public.diary_aspects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.diaries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.diary_details ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mood_dimensions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mood_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mood_details ENABLE ROW LEVEL SECURITY;

-- 1. Master Diary Aspects & Mood Dimensions (baca untuk semua user login)
DROP POLICY IF EXISTS "diary_aspects_select_authenticated" ON public.diary_aspects;
CREATE POLICY "diary_aspects_select_authenticated"
  ON public.diary_aspects FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "mood_dimensions_select_authenticated" ON public.mood_dimensions;
CREATE POLICY "mood_dimensions_select_authenticated"
  ON public.mood_dimensions FOR SELECT
  TO authenticated
  USING (true);

-- 2. Diaries: pemilik bebas baca/buat/ubah; konselor terkait boleh baca
DROP POLICY IF EXISTS "diaries_select_own_or_counselor" ON public.diaries;
CREATE POLICY "diaries_select_own_or_counselor"
  ON public.diaries FOR SELECT
  TO authenticated
  USING (
    profile_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM public.counseling_sessions cs
      WHERE cs.client_profile_id = diaries.profile_id
        AND cs.counselor_profile_id = auth.uid()
        AND cs.status <> 'cancelled'
    )
  );

DROP POLICY IF EXISTS "diaries_insert_own" ON public.diaries;
CREATE POLICY "diaries_insert_own"
  ON public.diaries FOR INSERT
  TO authenticated
  WITH CHECK (profile_id = auth.uid());

DROP POLICY IF EXISTS "diaries_update_own" ON public.diaries;
CREATE POLICY "diaries_update_own"
  ON public.diaries FOR UPDATE
  TO authenticated
  USING (profile_id = auth.uid())
  WITH CHECK (profile_id = auth.uid());

-- 3. Diary Details: mengikuti kepemilikan header diary
DROP POLICY IF EXISTS "diary_details_select_own_or_counselor" ON public.diary_details;
CREATE POLICY "diary_details_select_own_or_counselor"
  ON public.diary_details FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.diaries d
      WHERE d.created_at = diary_details.diary_created_at
        AND (
          d.profile_id = auth.uid()
          OR EXISTS (
            SELECT 1 FROM public.counseling_sessions cs
            WHERE cs.client_profile_id = d.profile_id
              AND cs.counselor_profile_id = auth.uid()
              AND cs.status <> 'cancelled'
          )
        )
    )
  );

DROP POLICY IF EXISTS "diary_details_insert_own" ON public.diary_details;
CREATE POLICY "diary_details_insert_own"
  ON public.diary_details FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.diaries d
      WHERE d.created_at = diary_details.diary_created_at
        AND d.profile_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "diary_details_update_own" ON public.diary_details;
CREATE POLICY "diary_details_update_own"
  ON public.diary_details FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.diaries d
      WHERE d.created_at = diary_details.diary_created_at
        AND d.profile_id = auth.uid()
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.diaries d
      WHERE d.created_at = diary_details.diary_created_at
        AND d.profile_id = auth.uid()
    )
  );

-- 4. Mood Records: pemilik boleh baca & buat (1x/hari); konselor terkait boleh baca
DROP POLICY IF EXISTS "mood_records_select_own_or_counselor" ON public.mood_records;
CREATE POLICY "mood_records_select_own_or_counselor"
  ON public.mood_records FOR SELECT
  TO authenticated
  USING (
    profile_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM public.counseling_sessions cs
      WHERE cs.client_profile_id = mood_records.profile_id
        AND cs.counselor_profile_id = auth.uid()
        AND cs.status <> 'cancelled'
    )
  );

DROP POLICY IF EXISTS "mood_records_insert_own" ON public.mood_records;
CREATE POLICY "mood_records_insert_own"
  ON public.mood_records FOR INSERT
  TO authenticated
  WITH CHECK (profile_id = auth.uid());

-- 5. Mood Details: mengikuti kepemilikan mood_records
DROP POLICY IF EXISTS "mood_details_select_own_or_counselor" ON public.mood_details;
CREATE POLICY "mood_details_select_own_or_counselor"
  ON public.mood_details FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.mood_records m
      WHERE m.created_at = mood_details.mood_record_created_at
        AND (
          m.profile_id = auth.uid()
          OR EXISTS (
            SELECT 1 FROM public.counseling_sessions cs
            WHERE cs.client_profile_id = m.profile_id
              AND cs.counselor_profile_id = auth.uid()
              AND cs.status <> 'cancelled'
          )
        )
    )
  );

DROP POLICY IF EXISTS "mood_details_insert_own" ON public.mood_details;
CREATE POLICY "mood_details_insert_own"
  ON public.mood_details FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.mood_records m
      WHERE m.created_at = mood_details.mood_record_created_at
        AND m.profile_id = auth.uid()
    )
  );