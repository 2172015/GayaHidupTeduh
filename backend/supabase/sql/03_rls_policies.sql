-- ============================================================================
-- 03_RLS_POLICIES.SQL — RLS 30 TABEL PUBLIC + RPC ADMIN & VOUCHER BULANAN
-- ============================================================================

-- ============================================================================
-- MODUL A: AUTENTIKASI, PROFIL (user_data) & PENGATURAN
-- ============================================================================

ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_data ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.counselor_details ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_settings ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "user_roles_select_authenticated" ON public.user_roles;
CREATE POLICY "user_roles_select_authenticated"
  ON public.user_roles FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "user_data_select_authenticated" ON public.user_data;
CREATE POLICY "user_data_select_authenticated"
  ON public.user_data FOR SELECT
  TO authenticated
  USING (deleted_at IS NULL);

DROP POLICY IF EXISTS "user_data_update_own" ON public.user_data;
CREATE POLICY "user_data_update_own"
  ON public.user_data FOR UPDATE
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
  USING (auth.uid() = user_data_id)
  WITH CHECK (auth.uid() = user_data_id);

DROP POLICY IF EXISTS "user_settings_select_own" ON public.user_settings;
CREATE POLICY "user_settings_select_own"
  ON public.user_settings FOR SELECT
  TO authenticated
  USING (auth.uid() = user_data_id);

DROP POLICY IF EXISTS "user_settings_update_own" ON public.user_settings;
CREATE POLICY "user_settings_update_own"
  ON public.user_settings FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_data_id)
  WITH CHECK (auth.uid() = user_data_id);

-- ============================================================================
-- MODUL B: DIARY (ME & MY EVERYDAY STORY) & MOOD TRACKING (POHON KEHIDUPAN)
-- ============================================================================

ALTER TABLE public.diary_aspects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.diaries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.diary_details ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mood_dimensions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mood_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mood_details ENABLE ROW LEVEL SECURITY;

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

DROP POLICY IF EXISTS "diaries_select_own_or_counselor" ON public.diaries;
CREATE POLICY "diaries_select_own_or_counselor"
  ON public.diaries FOR SELECT
  TO authenticated
  USING (
    user_data_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM public.counseling_sessions cs
      WHERE cs.client_user_data_id = diaries.user_data_id
        AND cs.counselor_user_data_id = auth.uid()
        AND cs.status <> 'cancelled'
    )
  );

DROP POLICY IF EXISTS "diaries_insert_own" ON public.diaries;
CREATE POLICY "diaries_insert_own"
  ON public.diaries FOR INSERT
  TO authenticated
  WITH CHECK (user_data_id = auth.uid());

DROP POLICY IF EXISTS "diaries_update_own" ON public.diaries;
CREATE POLICY "diaries_update_own"
  ON public.diaries FOR UPDATE
  TO authenticated
  USING (user_data_id = auth.uid())
  WITH CHECK (user_data_id = auth.uid());

DROP POLICY IF EXISTS "diary_details_select_own_or_counselor" ON public.diary_details;
CREATE POLICY "diary_details_select_own_or_counselor"
  ON public.diary_details FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.diaries d
      WHERE d.created_at = diary_details.diary_created_at
        AND (
          d.user_data_id = auth.uid()
          OR EXISTS (
            SELECT 1 FROM public.counseling_sessions cs
            WHERE cs.client_user_data_id = d.user_data_id
              AND cs.counselor_user_data_id = auth.uid()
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
        AND d.user_data_id = auth.uid()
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
        AND d.user_data_id = auth.uid()
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.diaries d
      WHERE d.created_at = diary_details.diary_created_at
        AND d.user_data_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "mood_records_select_own_or_counselor" ON public.mood_records;
CREATE POLICY "mood_records_select_own_or_counselor"
  ON public.mood_records FOR SELECT
  TO authenticated
  USING (
    user_data_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM public.counseling_sessions cs
      WHERE cs.client_user_data_id = mood_records.user_data_id
        AND cs.counselor_user_data_id = auth.uid()
        AND cs.status <> 'cancelled'
    )
  );

DROP POLICY IF EXISTS "mood_records_insert_own" ON public.mood_records;
CREATE POLICY "mood_records_insert_own"
  ON public.mood_records FOR INSERT
  TO authenticated
  WITH CHECK (user_data_id = auth.uid());

DROP POLICY IF EXISTS "mood_details_select_own_or_counselor" ON public.mood_details;
CREATE POLICY "mood_details_select_own_or_counselor"
  ON public.mood_details FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.mood_records m
      WHERE m.created_at = mood_details.mood_record_created_at
        AND (
          m.user_data_id = auth.uid()
          OR EXISTS (
            SELECT 1 FROM public.counseling_sessions cs
            WHERE cs.client_user_data_id = m.user_data_id
              AND cs.counselor_user_data_id = auth.uid()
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
        AND m.user_data_id = auth.uid()
    )
  );

-- ============================================================================
-- MODUL D (PARSIAL): NOTIFICATIONS
-- ============================================================================

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "notifications_select_own" ON public.notifications;
CREATE POLICY "notifications_select_own"
  ON public.notifications FOR SELECT
  TO authenticated
  USING (user_data_id = auth.uid() AND deleted_at IS NULL);

DROP POLICY IF EXISTS "notifications_insert_own" ON public.notifications;
CREATE POLICY "notifications_insert_own"
  ON public.notifications FOR INSERT
  TO authenticated
  WITH CHECK (user_data_id = auth.uid());

DROP POLICY IF EXISTS "notifications_update_own" ON public.notifications;
CREATE POLICY "notifications_update_own"
  ON public.notifications FOR UPDATE
  TO authenticated
  USING (user_data_id = auth.uid())
  WITH CHECK (user_data_id = auth.uid());

-- ============================================================================
-- MODUL C (PARSIAL): VOUCHERS & USER VOUCHERS
-- ============================================================================

ALTER TABLE public.vouchers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_vouchers ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "vouchers_select_authenticated" ON public.vouchers;
CREATE POLICY "vouchers_select_authenticated"
  ON public.vouchers FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "user_vouchers_select_own" ON public.user_vouchers;
CREATE POLICY "user_vouchers_select_own"
  ON public.user_vouchers FOR SELECT
  TO authenticated
  USING (user_data_id = auth.uid());

DROP POLICY IF EXISTS "user_vouchers_insert_own" ON public.user_vouchers;
CREATE POLICY "user_vouchers_insert_own"
  ON public.user_vouchers FOR INSERT
  TO authenticated
  WITH CHECK (user_data_id = auth.uid());

DROP POLICY IF EXISTS "user_vouchers_update_own" ON public.user_vouchers;
CREATE POLICY "user_vouchers_update_own"
  ON public.user_vouchers FOR UPDATE
  TO authenticated
  USING (user_data_id = auth.uid())
  WITH CHECK (user_data_id = auth.uid());

-- ============================================================================
-- MODUL C (PARSIAL): JADWAL KONSELOR & SESI KONSELING
-- ============================================================================

ALTER TABLE public.counseling_schedules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.counseling_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.counseling_notes ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "schedules_select_authenticated" ON public.counseling_schedules;
CREATE POLICY "schedules_select_authenticated"
  ON public.counseling_schedules FOR SELECT
  TO authenticated
  USING (deleted_at IS NULL);

DROP POLICY IF EXISTS "schedules_manage_own_counselor" ON public.counseling_schedules;
CREATE POLICY "schedules_manage_own_counselor"
  ON public.counseling_schedules FOR ALL
  TO authenticated
  USING (user_data_id = auth.uid())
  WITH CHECK (user_data_id = auth.uid());

DROP POLICY IF EXISTS "sessions_select_involved_or_public_review" ON public.counseling_sessions;
CREATE POLICY "sessions_select_involved_or_public_review"
  ON public.counseling_sessions FOR SELECT
  TO authenticated
  USING (
    client_user_data_id = auth.uid()
    OR counselor_user_data_id = auth.uid()
    OR (status = 'completed' AND user_rating IS NOT NULL)
  );

DROP POLICY IF EXISTS "sessions_insert_client" ON public.counseling_sessions;
CREATE POLICY "sessions_insert_client"
  ON public.counseling_sessions FOR INSERT
  TO authenticated
  WITH CHECK (client_user_data_id = auth.uid());

DROP POLICY IF EXISTS "sessions_update_involved" ON public.counseling_sessions;
CREATE POLICY "sessions_update_involved"
  ON public.counseling_sessions FOR UPDATE
  TO authenticated
  USING (client_user_data_id = auth.uid() OR counselor_user_data_id = auth.uid())
  WITH CHECK (client_user_data_id = auth.uid() OR counselor_user_data_id = auth.uid());

DROP POLICY IF EXISTS "notes_select_involved" ON public.counseling_notes;
CREATE POLICY "notes_select_involved"
  ON public.counseling_notes FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.counseling_sessions cs
      WHERE cs.id = counseling_notes.counseling_session_id
        AND (cs.client_user_data_id = auth.uid() OR cs.counselor_user_data_id = auth.uid())
    )
  );

DROP POLICY IF EXISTS "notes_insert_counselor" ON public.counseling_notes;
CREATE POLICY "notes_insert_counselor"
  ON public.counseling_notes FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.counseling_sessions cs
      WHERE cs.id = counseling_notes.counseling_session_id
        AND cs.counselor_user_data_id = auth.uid()
    )
  );

-- ============================================================================
-- MODUL C (LANJUTAN): TRANSACTIONS, TRANSACTION DETAILS & USED VOUCHERS
-- ============================================================================

ALTER TABLE public.transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transaction_details ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.used_vouchers ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "schedules_update_status_authenticated" ON public.counseling_schedules;
CREATE POLICY "schedules_update_status_authenticated"
  ON public.counseling_schedules FOR UPDATE
  TO authenticated
  USING (deleted_at IS NULL)
  WITH CHECK (deleted_at IS NULL);

DROP POLICY IF EXISTS "transactions_select_own" ON public.transactions;
CREATE POLICY "transactions_select_own"
  ON public.transactions FOR SELECT
  TO authenticated
  USING (user_data_id = auth.uid() AND deleted_at IS NULL);

DROP POLICY IF EXISTS "transactions_insert_own" ON public.transactions;
CREATE POLICY "transactions_insert_own"
  ON public.transactions FOR INSERT
  TO authenticated
  WITH CHECK (user_data_id = auth.uid());

DROP POLICY IF EXISTS "transactions_update_own" ON public.transactions;
CREATE POLICY "transactions_update_own"
  ON public.transactions FOR UPDATE
  TO authenticated
  USING (user_data_id = auth.uid())
  WITH CHECK (user_data_id = auth.uid());

DROP POLICY IF EXISTS "transaction_details_select_own" ON public.transaction_details;
CREATE POLICY "transaction_details_select_own"
  ON public.transaction_details FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.transactions t
      WHERE t.id = transaction_details.transaction_id
        AND t.user_data_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "transaction_details_insert_own" ON public.transaction_details;
CREATE POLICY "transaction_details_insert_own"
  ON public.transaction_details FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.transactions t
      WHERE t.id = transaction_details.transaction_id
        AND t.user_data_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "used_vouchers_select_own" ON public.used_vouchers;
CREATE POLICY "used_vouchers_select_own"
  ON public.used_vouchers FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.transactions t
      WHERE t.id = used_vouchers.transaction_id
        AND t.user_data_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "used_vouchers_insert_own" ON public.used_vouchers;
CREATE POLICY "used_vouchers_insert_own"
  ON public.used_vouchers FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.transactions t
      WHERE t.id = used_vouchers.transaction_id
        AND t.user_data_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "used_vouchers_delete_own" ON public.used_vouchers;
CREATE POLICY "used_vouchers_delete_own"
  ON public.used_vouchers FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.transactions t
      WHERE t.id = used_vouchers.transaction_id
        AND t.user_data_id = auth.uid()
        AND t.payment_status IN ('pending', 'cancelled')
    )
  );

-- ============================================================================
-- MODUL D (LANJUTAN): MAIL ROOMS, MAIL MESSAGES & MAIL ATTACHMENTS
-- ============================================================================

ALTER TABLE public.mail_rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mail_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mail_attachments ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "mail_rooms_select_involved" ON public.mail_rooms;
CREATE POLICY "mail_rooms_select_involved"
  ON public.mail_rooms FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.counseling_sessions cs
      WHERE cs.id = mail_rooms.counseling_session_id
        AND (cs.client_user_data_id = auth.uid() OR cs.counselor_user_data_id = auth.uid())
    )
  );

DROP POLICY IF EXISTS "mail_rooms_insert_involved" ON public.mail_rooms;
CREATE POLICY "mail_rooms_insert_involved"
  ON public.mail_rooms FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.counseling_sessions cs
      WHERE cs.id = mail_rooms.counseling_session_id
        AND (cs.client_user_data_id = auth.uid() OR cs.counselor_user_data_id = auth.uid())
    )
  );

DROP POLICY IF EXISTS "mail_messages_select_involved" ON public.mail_messages;
CREATE POLICY "mail_messages_select_involved"
  ON public.mail_messages FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.counseling_sessions cs
      WHERE cs.id = mail_messages.mail_room_counseling_session_id
        AND (cs.client_user_data_id = auth.uid() OR cs.counselor_user_data_id = auth.uid())
    )
  );

DROP POLICY IF EXISTS "mail_messages_insert_involved" ON public.mail_messages;
CREATE POLICY "mail_messages_insert_involved"
  ON public.mail_messages FOR INSERT
  TO authenticated
  WITH CHECK (
    sender_user_data_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.counseling_sessions cs
      WHERE cs.id = mail_messages.mail_room_counseling_session_id
        AND cs.status <> 'cancelled'
        AND (cs.client_user_data_id = auth.uid() OR cs.counselor_user_data_id = auth.uid())
    )
  );

DROP POLICY IF EXISTS "mail_attachments_select_involved" ON public.mail_attachments;
CREATE POLICY "mail_attachments_select_involved"
  ON public.mail_attachments FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.mail_messages mm
      JOIN public.counseling_sessions cs ON cs.id = mm.mail_room_counseling_session_id
      WHERE mm.id = mail_attachments.mail_message_id
        AND (cs.client_user_data_id = auth.uid() OR cs.counselor_user_data_id = auth.uid())
    )
  );

DROP POLICY IF EXISTS "mail_attachments_insert_sender" ON public.mail_attachments;
CREATE POLICY "mail_attachments_insert_sender"
  ON public.mail_attachments FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.mail_messages mm
      WHERE mm.id = mail_attachments.mail_message_id
        AND mm.sender_user_data_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "mail_messages_update_read_recipient" ON public.mail_messages;
CREATE POLICY "mail_messages_update_read_recipient"
  ON public.mail_messages FOR UPDATE
  TO authenticated
  USING (
    sender_user_data_id <> auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.counseling_sessions cs
      WHERE cs.id = mail_messages.mail_room_counseling_session_id
        AND (cs.client_user_data_id = auth.uid() OR cs.counselor_user_data_id = auth.uid())
    )
  )
  WITH CHECK (
    sender_user_data_id <> auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.counseling_sessions cs
      WHERE cs.id = mail_messages.mail_room_counseling_session_id
        AND (cs.client_user_data_id = auth.uid() OR cs.counselor_user_data_id = auth.uid())
    )
  );

-- ============================================================================
-- MODUL D (PENUTUP): ACHIEVEMENTS, REWARDS, USER ACHIEVEMENTS & ACTIVITY LOGS
-- ============================================================================

ALTER TABLE public.achievements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.achievement_rewards ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_achievements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_activity_logs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "achievements_select_authenticated" ON public.achievements;
CREATE POLICY "achievements_select_authenticated"
  ON public.achievements FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "achievement_rewards_select_authenticated" ON public.achievement_rewards;
CREATE POLICY "achievement_rewards_select_authenticated"
  ON public.achievement_rewards FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "user_achievements_select_own" ON public.user_achievements;
CREATE POLICY "user_achievements_select_own"
  ON public.user_achievements FOR SELECT
  TO authenticated
  USING (user_data_id = auth.uid());

DROP POLICY IF EXISTS "user_activity_logs_select_own" ON public.user_activity_logs;
CREATE POLICY "user_activity_logs_select_own"
  ON public.user_activity_logs FOR SELECT
  TO authenticated
  USING (user_data_id = auth.uid());

-- ============================================================================
-- RLS: schedule_templates & counseling_schedules (POV Counselor)
-- ============================================================================

ALTER TABLE public.schedule_templates ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "schedule_templates_select_own" ON public.schedule_templates;
CREATE POLICY "schedule_templates_select_own"
  ON public.schedule_templates FOR SELECT
  TO authenticated
  USING (user_data_id = auth.uid());

DROP POLICY IF EXISTS "schedule_templates_insert_own" ON public.schedule_templates;
CREATE POLICY "schedule_templates_insert_own"
  ON public.schedule_templates FOR INSERT
  TO authenticated
  WITH CHECK (user_data_id = auth.uid());

DROP POLICY IF EXISTS "schedule_templates_update_own" ON public.schedule_templates;
CREATE POLICY "schedule_templates_update_own"
  ON public.schedule_templates FOR UPDATE
  TO authenticated
  USING (user_data_id = auth.uid())
  WITH CHECK (user_data_id = auth.uid());

DROP POLICY IF EXISTS "schedule_templates_delete_own" ON public.schedule_templates;
CREATE POLICY "schedule_templates_delete_own"
  ON public.schedule_templates FOR DELETE
  TO authenticated
  USING (user_data_id = auth.uid());

DROP POLICY IF EXISTS "counseling_schedules_insert_own" ON public.counseling_schedules;
CREATE POLICY "counseling_schedules_insert_own"
  ON public.counseling_schedules FOR INSERT
  TO authenticated
  WITH CHECK (user_data_id = auth.uid());

DROP POLICY IF EXISTS "counseling_schedules_update_own" ON public.counseling_schedules;
CREATE POLICY "counseling_schedules_update_own"
  ON public.counseling_schedules FOR UPDATE
  TO authenticated
  USING (user_data_id = auth.uid())
  WITH CHECK (user_data_id = auth.uid());

CREATE OR REPLACE FUNCTION public.insert_counseling_schedules_batch(
  p_rows JSONB
) RETURNS SETOF public.counseling_schedules AS '
DECLARE
  v_item JSONB;
  v_row public.counseling_schedules;
BEGIN
  IF p_rows IS NULL OR jsonb_typeof(p_rows) <> ''array'' THEN
    RETURN;
  END IF;

  FOR v_item IN SELECT * FROM jsonb_array_elements(p_rows)
  LOOP
    INSERT INTO public.counseling_schedules (
      schedule_template_id,
      user_data_id,
      schedule_date,
      start_time,
      end_time,
      fee,
      status
    ) VALUES (
      v_item->>''schedule_template_id'',
      (v_item->>''user_data_id'')::UUID,
      (v_item->>''schedule_date'')::DATE,
      (v_item->>''start_time'')::TIME,
      (v_item->>''end_time'')::TIME,
      (v_item->>''fee'')::INT,
      COALESCE(NULLIF(v_item->>''status'', ''''), ''available'')
    )
    RETURNING * INTO v_row;

    RETURN NEXT v_row;
  END LOOP;
END;
' LANGUAGE plpgsql SECURITY INVOKER SET search_path = public;

-- ============================================================================
-- HELPER ADMIN & RLS VERIFICATION (REQUESTS, REVIEWS, DOCS) + POV ADMIN (ROL003)
-- ============================================================================

CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN AS '
  SELECT EXISTS (
    SELECT 1
    FROM public.user_data
    WHERE id = auth.uid()
      AND user_role_id = ''ROL003''
      AND deleted_at IS NULL
  );
' LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public;

-- 1A. Verification Requests (1:N dari counselor_details)
ALTER TABLE public.verification_requests ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "verification_requests_select_own_or_admin" ON public.verification_requests;
CREATE POLICY "verification_requests_select_own_or_admin"
  ON public.verification_requests FOR SELECT
  TO authenticated
  USING (
    counselor_detail_user_data_id = auth.uid()
    OR public.is_admin()
  );

DROP POLICY IF EXISTS "verification_requests_insert_own_or_admin" ON public.verification_requests;
CREATE POLICY "verification_requests_insert_own_or_admin"
  ON public.verification_requests FOR INSERT
  TO authenticated
  WITH CHECK (
    counselor_detail_user_data_id = auth.uid()
    OR public.is_admin()
  );

DROP POLICY IF EXISTS "verification_requests_update_own_pending_or_admin" ON public.verification_requests;
CREATE POLICY "verification_requests_update_own_pending_or_admin"
  ON public.verification_requests FOR UPDATE
  TO authenticated
  USING (
    public.is_admin()
    OR (
      counselor_detail_user_data_id = auth.uid()
      AND NOT EXISTS (
        SELECT 1 FROM public.verification_reviews rev
        WHERE rev.verification_request_id = verification_requests.id
      )
    )
  )
  WITH CHECK (
    public.is_admin()
    OR counselor_detail_user_data_id = auth.uid()
  );

DROP POLICY IF EXISTS "verification_requests_delete_admin" ON public.verification_requests;
CREATE POLICY "verification_requests_delete_admin"
  ON public.verification_requests FOR DELETE
  TO authenticated
  USING (public.is_admin());

-- 1B. Verification Reviews (1:0..1 dari verification_requests, dicatat oleh Admin)
ALTER TABLE public.verification_reviews ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "verification_reviews_select_own_or_admin" ON public.verification_reviews;
CREATE POLICY "verification_reviews_select_own_or_admin"
  ON public.verification_reviews FOR SELECT
  TO authenticated
  USING (
    public.is_admin()
    OR EXISTS (
      SELECT 1 FROM public.verification_requests vr
      WHERE vr.id = verification_reviews.verification_request_id
        AND vr.counselor_detail_user_data_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "verification_reviews_insert_admin" ON public.verification_reviews;
CREATE POLICY "verification_reviews_insert_admin"
  ON public.verification_reviews FOR INSERT
  TO authenticated
  WITH CHECK (
    public.is_admin()
    AND admin_user_data_id = auth.uid()
  );

-- 1C. Verification Docs (1:N dari verification_requests; konselor hanya bisa tambah/hapus selama belum direview)
ALTER TABLE public.verification_docs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "verification_docs_select_own_or_admin" ON public.verification_docs;
CREATE POLICY "verification_docs_select_own_or_admin"
  ON public.verification_docs FOR SELECT
  TO authenticated
  USING (
    public.is_admin()
    OR EXISTS (
      SELECT 1 FROM public.verification_requests vr
      WHERE vr.id = verification_docs.verification_request_id
        AND vr.counselor_detail_user_data_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "verification_docs_insert_own" ON public.verification_docs;
CREATE POLICY "verification_docs_insert_own"
  ON public.verification_docs FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.verification_requests vr
      LEFT JOIN public.verification_reviews rev
        ON rev.verification_request_id = vr.id
      WHERE vr.id = verification_docs.verification_request_id
        AND vr.counselor_detail_user_data_id = auth.uid()
        AND rev.verification_request_id IS NULL
    )
  );

DROP POLICY IF EXISTS "verification_docs_delete_own_or_admin" ON public.verification_docs;
CREATE POLICY "verification_docs_delete_own_or_admin"
  ON public.verification_docs FOR DELETE
  TO authenticated
  USING (
    public.is_admin()
    OR EXISTS (
      SELECT 1
      FROM public.verification_requests vr
      LEFT JOIN public.verification_reviews rev
        ON rev.verification_request_id = vr.id
      WHERE vr.id = verification_docs.verification_request_id
        AND vr.counselor_detail_user_data_id = auth.uid()
        AND rev.verification_request_id IS NULL
    )
  );

-- 2. Admin: Kelola User & Detail Konselor
DROP POLICY IF EXISTS "user_data_select_admin" ON public.user_data;
CREATE POLICY "user_data_select_admin"
  ON public.user_data FOR SELECT
  TO authenticated
  USING (public.is_admin());

DROP POLICY IF EXISTS "user_data_update_admin" ON public.user_data;
CREATE POLICY "user_data_update_admin"
  ON public.user_data FOR UPDATE
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "counselor_details_manage_admin" ON public.counselor_details;
CREATE POLICY "counselor_details_manage_admin"
  ON public.counselor_details FOR ALL
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

-- 3. Admin: Pantau Semua Transaksi (Read-Only), Sesi & Activity Logs
DROP POLICY IF EXISTS "transactions_manage_admin" ON public.transactions;
DROP POLICY IF EXISTS "transactions_select_admin" ON public.transactions;
CREATE POLICY "transactions_select_admin"
  ON public.transactions FOR SELECT
  TO authenticated
  USING (public.is_admin());

DROP POLICY IF EXISTS "transaction_details_select_admin" ON public.transaction_details;
CREATE POLICY "transaction_details_select_admin"
  ON public.transaction_details FOR SELECT
  TO authenticated
  USING (public.is_admin());

DROP POLICY IF EXISTS "used_vouchers_select_admin" ON public.used_vouchers;
CREATE POLICY "used_vouchers_select_admin"
  ON public.used_vouchers FOR SELECT
  TO authenticated
  USING (public.is_admin());

DROP POLICY IF EXISTS "user_vouchers_manage_admin" ON public.user_vouchers;
DROP POLICY IF EXISTS "user_vouchers_select_admin" ON public.user_vouchers;
CREATE POLICY "user_vouchers_select_admin"
  ON public.user_vouchers FOR SELECT
  TO authenticated
  USING (public.is_admin());

DROP POLICY IF EXISTS "sessions_select_admin" ON public.counseling_sessions;
CREATE POLICY "sessions_select_admin"
  ON public.counseling_sessions FOR SELECT
  TO authenticated
  USING (public.is_admin());

DROP POLICY IF EXISTS "activity_logs_select_admin" ON public.user_activity_logs;
CREATE POLICY "activity_logs_select_admin"
  ON public.user_activity_logs FOR SELECT
  TO authenticated
  USING (public.is_admin());

DROP POLICY IF EXISTS "activity_logs_insert_admin" ON public.user_activity_logs;
CREATE POLICY "activity_logs_insert_admin"
  ON public.user_activity_logs FOR INSERT
  TO authenticated
  WITH CHECK (public.is_admin() AND user_data_id = auth.uid());

-- 4. Admin: Kelola Master Data (Diary Aspects & Mood Dimensions full CRUD; Vouchers toggle is_active saja)
DROP POLICY IF EXISTS "diary_aspects_manage_admin" ON public.diary_aspects;
CREATE POLICY "diary_aspects_manage_admin"
  ON public.diary_aspects FOR ALL
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "mood_dimensions_manage_admin" ON public.mood_dimensions;
CREATE POLICY "mood_dimensions_manage_admin"
  ON public.mood_dimensions FOR ALL
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "achievements_manage_admin" ON public.achievements;
DROP POLICY IF EXISTS "achievement_rewards_manage_admin" ON public.achievement_rewards;

DROP POLICY IF EXISTS "vouchers_manage_admin" ON public.vouchers;
DROP POLICY IF EXISTS "vouchers_update_admin" ON public.vouchers;
CREATE POLICY "vouchers_update_admin"
  ON public.vouchers FOR UPDATE
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

-- ============================================================================
-- RPC ADMIN: BUAT AKUN BARU (CLIENT / COUNSELOR / ADMIN) TANPA EDGE FUNCTION
-- ============================================================================

CREATE OR REPLACE FUNCTION public.admin_create_user(
  p_email TEXT,
  p_password TEXT,
  p_username TEXT,
  p_full_name TEXT,
  p_user_role_id VARCHAR(8) DEFAULT 'ROL002',
  p_gender VARCHAR(20) DEFAULT 'prefer_not_to_say',
  p_phone VARCHAR(20) DEFAULT '',
  p_bio VARCHAR(255) DEFAULT '',
  p_profession_title VARCHAR(100) DEFAULT 'Konselor',
  p_specialty VARCHAR(100) DEFAULT '',
  p_default_fee INT DEFAULT 150000,
  p_verification_status VARCHAR(25) DEFAULT 'verified'
) RETURNS UUID AS '
DECLARE
  v_new_id UUID := gen_random_uuid();
  v_email TEXT := lower(btrim(COALESCE(p_email, '''')));
  v_username TEXT := btrim(COALESCE(p_username, ''''));
  v_full_name TEXT := btrim(COALESCE(p_full_name, ''''));
  v_role_id VARCHAR(8) := upper(btrim(COALESCE(p_user_role_id, ''ROL002'')));
  v_gender VARCHAR(20) := COALESCE(NULLIF(btrim(p_gender), ''''), ''prefer_not_to_say'');
  v_phone VARCHAR(20) := btrim(COALESCE(p_phone, ''''));
  v_bio VARCHAR(255) := left(btrim(COALESCE(p_bio, '''')), 255);
  v_avatar TEXT;
  v_verif_status VARCHAR(25);
  v_req_id VARCHAR(15);
  v_pw_hash TEXT;
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION ''Akses ditolak: hanya Admin yang dapat membuat akun.'';
  END IF;

  IF v_email = '''' OR position(''@'' IN v_email) = 0 THEN
    RAISE EXCEPTION ''Email tidak valid.'';
  END IF;

  IF length(COALESCE(p_password, '''')) < 6 THEN
    RAISE EXCEPTION ''Kata sandi minimal 6 karakter.'';
  END IF;

  IF length(v_username) < 3 THEN
    RAISE EXCEPTION ''Username minimal 3 karakter.'';
  END IF;

  IF length(v_full_name) < 2 THEN
    RAISE EXCEPTION ''Nama lengkap wajib diisi.'';
  END IF;

  IF v_role_id NOT IN (''ROL001'', ''ROL002'', ''ROL003'') THEN
    RAISE EXCEPTION ''Role tidak valid.'';
  END IF;

  IF EXISTS (SELECT 1 FROM auth.users WHERE lower(email) = v_email) THEN
    RAISE EXCEPTION ''Email sudah terdaftar.'';
  END IF;

  IF EXISTS (SELECT 1 FROM public.user_data WHERE lower(username) = lower(v_username)) THEN
    RAISE EXCEPTION ''Username sudah digunakan.'';
  END IF;

  v_avatar := CASE
    WHEN v_gender = ''female'' THEN ''assets/images/profilepicture/female_1.jpg''
    ELSE ''assets/images/profilepicture/male_1.jpg''
  END;

  v_pw_hash := extensions.crypt(p_password, extensions.gen_salt(''bf''));

  INSERT INTO auth.users (
    instance_id, id, aud, role, email, encrypted_password,
    email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
    created_at, updated_at, confirmation_token, email_change,
    email_change_token_new, recovery_token
  ) VALUES (
    ''00000000-0000-0000-0000-000000000000'',
    v_new_id,
    ''authenticated'',
    ''authenticated'',
    v_email,
    v_pw_hash,
    NOW(),
    jsonb_build_object(
      ''provider'', ''email'',
      ''providers'', jsonb_build_array(''email''),
      ''user_role_id'', v_role_id
    ),
    jsonb_build_object(
      ''username'', v_username,
      ''full_name'', v_full_name,
      ''gender'', v_gender,
      ''phone'', v_phone,
      ''bio'', v_bio,
      ''avatar_asset'', v_avatar
    ),
    NOW(),
    NOW(),
    '''', '''', '''', ''''
  );

  INSERT INTO auth.identities (
    id, user_id, identity_data, provider, provider_id,
    last_sign_in_at, created_at, updated_at
  ) VALUES (
    gen_random_uuid(),
    v_new_id,
    jsonb_build_object(''sub'', v_new_id::text, ''email'', v_email),
    ''email'',
    v_new_id::text,
    NOW(), NOW(), NOW()
  );

  IF v_role_id = ''ROL002'' THEN
    INSERT INTO public.counselor_details (
      user_data_id, profession_title, specialty, default_fee
    ) VALUES (
      v_new_id,
      COALESCE(NULLIF(btrim(p_profession_title), ''''), ''Konselor''),
      btrim(COALESCE(p_specialty, '''')),
      GREATEST(COALESCE(p_default_fee, 150000), 0)
    );

    v_verif_status := lower(btrim(COALESCE(p_verification_status, ''verified'')));
    IF v_verif_status IN (''verified'', ''approved'') THEN
      INSERT INTO public.verification_requests (counselor_detail_user_data_id)
      VALUES (v_new_id)
      RETURNING id INTO v_req_id;

      INSERT INTO public.verification_reviews (
        verification_request_id, admin_user_data_id, decision, note
      ) VALUES (
        v_req_id, auth.uid(), ''approved'', ''Diverifikasi saat pembuatan akun oleh Admin.''
      );
    ELSIF v_verif_status = ''pending'' THEN
      INSERT INTO public.verification_requests (counselor_detail_user_data_id)
      VALUES (v_new_id);
    ELSIF v_verif_status = ''rejected'' THEN
      INSERT INTO public.verification_requests (counselor_detail_user_data_id)
      VALUES (v_new_id)
      RETURNING id INTO v_req_id;

      INSERT INTO public.verification_reviews (
        verification_request_id, admin_user_data_id, decision, note
      ) VALUES (
        v_req_id, auth.uid(), ''rejected'', ''Belum memenuhi persyaratan verifikasi.''
      );
    END IF;
  END IF;

  INSERT INTO public.user_activity_logs (user_data_id, action, description)
  VALUES (
    auth.uid(),
    ''CREATE_USER'',
    left(''Membuat akun baru ('' || v_role_id || ''): '' || v_full_name || '' (@'' || v_username || '').'', 255)
  );

  RETURN v_new_id;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, extensions;

-- ============================================================================
-- PENGAMAN KOLOM SENSITIF user_data & RPC SOFT-DELETE ADMIN
-- ============================================================================

CREATE OR REPLACE FUNCTION public.protect_user_data_sensitive_cols()
RETURNS TRIGGER AS '
BEGIN
  IF auth.uid() IS NOT NULL AND NOT public.is_admin() THEN
    IF NEW.user_role_id IS DISTINCT FROM OLD.user_role_id THEN
      RAISE EXCEPTION ''Tidak memiliki izin mengubah peran pengguna.'';
    END IF;
    IF NEW.user_code IS DISTINCT FROM OLD.user_code THEN
      RAISE EXCEPTION ''Tidak memiliki izin mengubah kode pengguna.'';
    END IF;
    IF NEW.deleted_at IS DISTINCT FROM OLD.deleted_at THEN
      RAISE EXCEPTION ''Tidak memiliki izin mengubah status penghapusan akun.'';
    END IF;
  END IF;
  RETURN NEW;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP TRIGGER IF EXISTS trg_protect_user_data_cols ON public.user_data;
CREATE TRIGGER trg_protect_user_data_cols
  BEFORE UPDATE ON public.user_data
  FOR EACH ROW EXECUTE FUNCTION public.protect_user_data_sensitive_cols();

CREATE OR REPLACE FUNCTION public.admin_soft_delete_user(
  p_target_user_id UUID
) RETURNS VOID AS '
DECLARE
  v_target_name VARCHAR(100);
  v_target_username VARCHAR(30);
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION ''Akses ditolak: hanya Admin yang dapat menghapus akun.'';
  END IF;

  IF p_target_user_id IS NULL OR p_target_user_id = auth.uid() THEN
    RAISE EXCEPTION ''Kamu tidak dapat menghapus akunmu sendiri.'';
  END IF;

  SELECT full_name, username
  INTO v_target_name, v_target_username
  FROM public.user_data
  WHERE id = p_target_user_id
    AND deleted_at IS NULL;

  IF v_target_name IS NULL THEN
    RAISE EXCEPTION ''Akun pengguna tidak ditemukan atau sudah dihapus.'';
  END IF;

  UPDATE public.user_data
  SET deleted_at = NOW()
  WHERE id = p_target_user_id;

  UPDATE auth.users
  SET banned_until = ''2099-12-31 23:59:59+00''::timestamptz
  WHERE id = p_target_user_id;

  INSERT INTO public.user_activity_logs (user_data_id, action, description)
  VALUES (
    auth.uid(),
    ''DELETE_USER'',
    left(''Menonaktifkan akun '' || v_target_name || '' (@'' || v_target_username || '').'', 255)
  );
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth;

-- ============================================================================
-- RPC CLIENT: KLAIM OTOMATIS VOUCHER BULANAN (monthly_all & monthly_streak)
-- ============================================================================

CREATE OR REPLACE FUNCTION public.claim_eligible_monthly_vouchers()
RETURNS INT AS '
DECLARE
  v_uid         UUID := auth.uid();
  v_role_id     VARCHAR(8);
  v_now_wib     TIMESTAMP := (NOW() AT TIME ZONE ''Asia/Jakarta'');
  v_today_wib   DATE := v_now_wib::date;
  v_month_start TIMESTAMPTZ := (date_trunc(''month'', v_now_wib) AT TIME ZONE ''Asia/Jakarta'');
  v_day_now     INT := EXTRACT(DAY FROM v_today_wib)::INT;
  v_streak      INT := 0;
  v_cursor      DATE;
  v_exists      BOOLEAN;
  v_vch         RECORD;
  v_rule_type   TEXT;
  v_rule_day    INT;
  v_min_streak  INT;
  v_granted     INT := 0;
BEGIN
  IF v_uid IS NULL THEN
    RETURN 0;
  END IF;

  SELECT user_role_id INTO v_role_id
  FROM public.user_data
  WHERE id = v_uid AND deleted_at IS NULL;

  IF v_role_id IS DISTINCT FROM ''ROL001'' THEN
    RETURN 0;
  END IF;

  SELECT EXISTS (
    SELECT 1 FROM public.mood_records
    WHERE user_data_id = v_uid AND recorded_date = v_today_wib
  ) INTO v_exists;

  IF v_exists THEN
    v_cursor := v_today_wib;
  ELSE
    SELECT EXISTS (
      SELECT 1 FROM public.mood_records
      WHERE user_data_id = v_uid AND recorded_date = v_today_wib - 1
    ) INTO v_exists;
    IF v_exists THEN
      v_cursor := v_today_wib - 1;
    ELSE
      v_cursor := NULL;
    END IF;
  END IF;

  WHILE v_cursor IS NOT NULL LOOP
    SELECT EXISTS (
      SELECT 1 FROM public.mood_records
      WHERE user_data_id = v_uid AND recorded_date = v_cursor
    ) INTO v_exists;
    EXIT WHEN NOT v_exists;
    v_streak := v_streak + 1;
    v_cursor := v_cursor - 1;
  END LOOP;

  FOR v_vch IN
    SELECT id, distribution_rules
    FROM public.vouchers
    WHERE is_active = TRUE
      AND distribution_rules->>''type'' IN (''monthly_all'', ''monthly_streak'')
  LOOP
    v_rule_type := v_vch.distribution_rules->>''type'';
    v_rule_day := GREATEST(1, LEAST(28, COALESCE((v_vch.distribution_rules->>''day_of_month'')::INT, 1)));

    IF v_day_now < v_rule_day THEN
      CONTINUE;
    END IF;

    IF v_rule_type = ''monthly_streak'' THEN
      v_min_streak := GREATEST(1, COALESCE((v_vch.distribution_rules->>''min_streak'')::INT, 7));
      IF v_streak < v_min_streak THEN
        CONTINUE;
      END IF;
    END IF;

    IF NOT EXISTS (
      SELECT 1 FROM public.user_vouchers uv
      WHERE uv.user_data_id = v_uid
        AND uv.voucher_id = v_vch.id
        AND uv.acquired_at >= v_month_start
    ) THEN
      INSERT INTO public.user_vouchers (user_data_id, voucher_id, is_used)
      VALUES (v_uid, v_vch.id, FALSE);
      v_granted := v_granted + 1;
    END IF;
  END LOOP;

  RETURN v_granted;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- ============================================================================
-- RPC: AUTO-CANCEL TRANSAKSI PENDING YANG MELEWATI BATAS WAKTU (15 MENIT)
-- Mengembalikan slot jadwal ke 'available' dan mengembalikan voucher terpakai
-- ============================================================================

CREATE OR REPLACE FUNCTION public.expire_overdue_pending_transactions()
RETURNS INT AS '
DECLARE
  v_trx RECORD;
  v_count INT := 0;
BEGIN
  FOR v_trx IN
    SELECT id
    FROM public.transactions
    WHERE payment_status = ''pending''
      AND deleted_at IS NULL
      AND COALESCE(expires_at, created_at + INTERVAL ''15 minutes'') < NOW()
  LOOP
    UPDATE public.transactions
    SET payment_status = ''cancelled'',
        updated_at = NOW()
    WHERE id = v_trx.id
      AND payment_status = ''pending'';

    UPDATE public.counseling_schedules sch
    SET status = ''available'',
        updated_at = NOW()
    WHERE sch.id IN (
      SELECT cs.counseling_schedule_id
      FROM public.transaction_details td
      JOIN public.counseling_sessions cs ON cs.id = td.counseling_session_id
      WHERE td.transaction_id = v_trx.id
        AND cs.status = ''pending_payment''
    )
    AND sch.status = ''reserved'';

    UPDATE public.counseling_sessions cs
    SET status = ''cancelled'',
        updated_at = NOW()
    WHERE cs.id IN (
      SELECT td.counseling_session_id
      FROM public.transaction_details td
      WHERE td.transaction_id = v_trx.id
    )
    AND cs.status = ''pending_payment'';

    UPDATE public.user_vouchers uv
    SET is_used = FALSE
    WHERE uv.id IN (
      SELECT used.user_voucher_id
      FROM public.used_vouchers used
      WHERE used.transaction_id = v_trx.id
    );

    DELETE FROM public.used_vouchers
    WHERE transaction_id = v_trx.id;

    v_count := v_count + 1;
  END LOOP;

  RETURN v_count;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- ============================================================================
-- RPC: KIRIM PESAN MAIL + LAMPIRAN SECARA ATOMIK (BEBAS RACE CONDITION REALTIME)
-- ============================================================================

CREATE OR REPLACE FUNCTION public.send_mail_message_with_attachments(
  p_session_id VARCHAR(15),
  p_content VARCHAR(1000),
  p_attachments JSONB DEFAULT '[]'::jsonb
) RETURNS JSONB AS '
DECLARE
  v_uid UUID := auth.uid();
  v_msg_id VARCHAR(15);
  v_created_at TIMESTAMPTZ;
  v_item JSONB;
  v_att_row RECORD;
  v_saved_atts JSONB := ''[]''::jsonb;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION ''Sesi login tidak valid.'';
  END IF;

  IF p_session_id IS NULL OR btrim(p_session_id) = '''' THEN
    RAISE EXCEPTION ''ID sesi tidak valid.'';
  END IF;

  -- Pastikan mail_room tersedia (mengikuti RLS mail_rooms_insert_involved)
  INSERT INTO public.mail_rooms (counseling_session_id)
  VALUES (btrim(p_session_id))
  ON CONFLICT (counseling_session_id) DO NOTHING;

  -- Insert pesan utama (mengikuti RLS mail_messages_insert_involved)
  INSERT INTO public.mail_messages (
    mail_room_counseling_session_id,
    sender_user_data_id,
    content
  ) VALUES (
    btrim(p_session_id),
    v_uid,
    COALESCE(btrim(p_content), '''')
  )
  RETURNING id, created_at INTO v_msg_id, v_created_at;

  -- Insert seluruh lampiran dalam 1 transaksi yang sama sebelum Realtime commit
  IF p_attachments IS NOT NULL AND jsonb_typeof(p_attachments) = ''array'' THEN
    FOR v_item IN SELECT * FROM jsonb_array_elements(p_attachments)
    LOOP
      INSERT INTO public.mail_attachments (
        mail_message_id,
        file_url,
        file_name,
        file_type
      ) VALUES (
        v_msg_id,
        left(COALESCE(v_item->>''file_url'', ''''), 255),
        left(COALESCE(v_item->>''file_name'', ''file''), 150),
        left(COALESCE(v_item->>''file_type'', ''application/octet-stream''), 50)
      )
      RETURNING id, file_url, file_name, file_type INTO v_att_row;

      v_saved_atts := v_saved_atts || jsonb_build_array(
        jsonb_build_object(
          ''id'', v_att_row.id,
          ''file_url'', v_att_row.file_url,
          ''file_name'', v_att_row.file_name,
          ''file_type'', v_att_row.file_type
        )
      );
    END LOOP;
  END IF;

  RETURN jsonb_build_object(
    ''id'', v_msg_id,
    ''created_at'', v_created_at,
    ''attachments'', v_saved_atts
  );
END;
' LANGUAGE plpgsql SECURITY INVOKER SET search_path = public;