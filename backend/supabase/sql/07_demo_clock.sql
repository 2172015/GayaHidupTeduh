-- ============================================================================
-- 07_DEMO_CLOCK.SQL — KONTROL TANGGAL SIMULASI UNTUK TESTING & DEMO
-- Terisolasi di schema `demo` (tidak menambah tabel di schema `public`)
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS demo;

CREATE TABLE IF NOT EXISTS demo.runtime_clock (
  id SMALLINT PRIMARY KEY CHECK (id = 1),
  offset_seconds BIGINT NOT NULL DEFAULT 0,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO demo.runtime_clock (id, offset_seconds)
VALUES (1, 0)
ON CONFLICT (id) DO NOTHING;

-- Fungsi waktu aplikasi: mengembalikan NOW() + offset simulasi
-- Saat offset_seconds = 0 (kondisi normal/rilis), hasilnya identik dengan NOW().
CREATE OR REPLACE FUNCTION public.app_now()
RETURNS TIMESTAMPTZ AS '
DECLARE
  v_offset BIGINT := 0;
BEGIN
  SELECT offset_seconds INTO v_offset
  FROM demo.runtime_clock
  WHERE id = 1;

  RETURN NOW() + (COALESCE(v_offset, 0) * INTERVAL ''1 second'');
END;
' LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = public, demo;

-- RPC baca offset saat ini (dipanggil Flutter saat inisialisasi AppClock)
CREATE OR REPLACE FUNCTION public.get_app_clock_offset()
RETURNS BIGINT AS '
DECLARE
  v_offset BIGINT := 0;
BEGIN
  SELECT offset_seconds INTO v_offset
  FROM demo.runtime_clock
  WHERE id = 1;

  RETURN COALESCE(v_offset, 0);
END;
' LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = public, demo;

-- RPC ubah offset simulasi dari panel demo Flutter (0 = reset ke waktu nyata)
CREATE OR REPLACE FUNCTION public.set_app_clock_offset(p_offset_seconds BIGINT DEFAULT 0)
RETURNS BIGINT AS '
DECLARE
  v_next BIGINT := COALESCE(p_offset_seconds, 0);
BEGIN
  INSERT INTO demo.runtime_clock (id, offset_seconds, updated_at)
  VALUES (1, v_next, NOW())
  ON CONFLICT (id) DO UPDATE
    SET offset_seconds = EXCLUDED.offset_seconds,
        updated_at = NOW();

  RETURN v_next;
END;
' LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = public, demo;

GRANT EXECUTE ON FUNCTION public.app_now() TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_app_clock_offset() TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.set_app_clock_offset(BIGINT) TO anon, authenticated;

-- ============================================================================
-- SINKRONISASI 3 TITIK SERVER YANG BERGANTUNG PADA TANGGAL SIMULASI:
-- 1) counselor_verification_status_view (masa tenggang verifikasi)
-- 2) counselor_ratings_view (status terverifikasi katalog Client)
-- 3) claim_eligible_monthly_vouchers (klaim voucher bulanan)
-- ============================================================================

CREATE OR REPLACE VIEW public.counselor_verification_status_view
WITH (security_invoker = true) AS
SELECT
  cd.user_data_id,
  latest_req.id AS latest_request_id,
  latest_req.created_at AS latest_request_created_at,
  latest_req.updated_at AS latest_request_updated_at,
  latest_rev.decision AS latest_review_decision,
  latest_rev.admin_user_data_id AS latest_review_admin_id,
  rev_admin.full_name AS latest_review_admin_name,
  latest_rev.reviewed_at AS latest_reviewed_at,
  CASE
    WHEN latest_req.id IS NULL THEN 'unverified'
    WHEN latest_rev.verification_request_id IS NULL THEN 'pending'
    WHEN latest_rev.decision = 'approved' THEN 'verified'
    ELSE 'rejected'
  END::VARCHAR(25) AS verification_status,
  CASE
    WHEN latest_req.id IS NOT NULL
      AND latest_rev.verification_request_id IS NULL
      AND prev_rev.decision = 'approved'
    THEN (
      (
        date_trunc('month', latest_req.created_at AT TIME ZONE 'Asia/Jakarta')
        + INTERVAL '1 month'
        - INTERVAL '1 second'
      ) AT TIME ZONE 'Asia/Jakarta'
    )
    ELSE NULL
  END AS verified_grace_until,
  CASE
    WHEN latest_rev.verification_request_id IS NOT NULL THEN latest_rev.note
    ELSE NULL
  END AS verification_note,
  COALESCE(
    latest_rev.decision = 'approved'
    OR (
      latest_req.id IS NOT NULL
      AND latest_rev.verification_request_id IS NULL
      AND prev_rev.decision = 'approved'
      AND public.app_now() <= (
        (
          date_trunc('month', latest_req.created_at AT TIME ZONE 'Asia/Jakarta')
          + INTERVAL '1 month'
          - INTERVAL '1 second'
        ) AT TIME ZONE 'Asia/Jakarta'
      )
    ),
    FALSE
  ) AS is_verified
FROM public.counselor_details cd
LEFT JOIN LATERAL (
  SELECT vr.id, vr.created_at, vr.updated_at
  FROM public.verification_requests vr
  WHERE vr.counselor_detail_user_data_id = cd.user_data_id
  ORDER BY vr.created_at DESC, vr.id DESC
  LIMIT 1
) latest_req ON TRUE
LEFT JOIN public.verification_reviews latest_rev
  ON latest_rev.verification_request_id = latest_req.id
LEFT JOIN public.user_data rev_admin
  ON rev_admin.id = latest_rev.admin_user_data_id
LEFT JOIN LATERAL (
  SELECT rev.decision, rev.reviewed_at
  FROM public.verification_requests vr2
  JOIN public.verification_reviews rev
    ON rev.verification_request_id = vr2.id
  WHERE vr2.counselor_detail_user_data_id = cd.user_data_id
    AND (latest_req.id IS NULL OR vr2.id <> latest_req.id)
  ORDER BY rev.reviewed_at DESC, vr2.created_at DESC
  LIMIT 1
) prev_rev ON TRUE;

CREATE OR REPLACE VIEW public.counselor_ratings_view AS
WITH counselor_verif AS (
  SELECT
    cd.user_data_id,
    CASE
      WHEN latest_req.id IS NULL THEN 'unverified'
      WHEN latest_rev.verification_request_id IS NULL THEN 'pending'
      WHEN latest_rev.decision = 'approved' THEN 'verified'
      ELSE 'rejected'
    END::VARCHAR(25) AS verification_status,
    CASE
      WHEN latest_req.id IS NOT NULL
        AND latest_rev.verification_request_id IS NULL
        AND prev_rev.decision = 'approved'
      THEN (
        (
          date_trunc('month', latest_req.created_at AT TIME ZONE 'Asia/Jakarta')
          + INTERVAL '1 month'
          - INTERVAL '1 second'
        ) AT TIME ZONE 'Asia/Jakarta'
      )
      ELSE NULL
    END AS verified_grace_until,
    COALESCE(
      latest_rev.decision = 'approved'
      OR (
        latest_req.id IS NOT NULL
        AND latest_rev.verification_request_id IS NULL
        AND prev_rev.decision = 'approved'
        AND public.app_now() <= (
          (
            date_trunc('month', latest_req.created_at AT TIME ZONE 'Asia/Jakarta')
            + INTERVAL '1 month'
            - INTERVAL '1 second'
          ) AT TIME ZONE 'Asia/Jakarta'
        )
      ),
      FALSE
    ) AS is_verified
  FROM public.counselor_details cd
  LEFT JOIN LATERAL (
    SELECT vr.id, vr.created_at
    FROM public.verification_requests vr
    WHERE vr.counselor_detail_user_data_id = cd.user_data_id
    ORDER BY vr.created_at DESC, vr.id DESC
    LIMIT 1
  ) latest_req ON TRUE
  LEFT JOIN public.verification_reviews latest_rev
    ON latest_rev.verification_request_id = latest_req.id
  LEFT JOIN LATERAL (
    SELECT rev.decision
    FROM public.verification_requests vr2
    JOIN public.verification_reviews rev
      ON rev.verification_request_id = vr2.id
    WHERE vr2.counselor_detail_user_data_id = cd.user_data_id
      AND (latest_req.id IS NULL OR vr2.id <> latest_req.id)
    ORDER BY rev.reviewed_at DESC, vr2.created_at DESC
    LIMIT 1
  ) prev_rev ON TRUE
)
SELECT
  p.id AS counselor_user_data_id,
  p.user_code,
  p.full_name,
  p.avatar_asset,
  cd.profession_title,
  cd.specialty,
  cd.default_fee,
  cv.verification_status,
  cv.verified_grace_until,
  cv.is_verified,
  COUNT(cs.id) FILTER (WHERE cs.status = 'completed') AS total_completed_sessions,
  COUNT(cs.user_rating) AS total_reviews,
  COALESCE(ROUND(AVG(cs.user_rating)::numeric, 2), 0.00) AS average_rating
FROM public.user_data p
JOIN public.counselor_details cd ON cd.user_data_id = p.id
JOIN counselor_verif cv ON cv.user_data_id = p.id
LEFT JOIN public.counseling_sessions cs ON cs.counselor_user_data_id = p.id
WHERE p.deleted_at IS NULL
GROUP BY
  p.id,
  p.user_code,
  p.full_name,
  p.avatar_asset,
  cd.profession_title,
  cd.specialty,
  cd.default_fee,
  cv.verification_status,
  cv.verified_grace_until,
  cv.is_verified;

CREATE OR REPLACE FUNCTION public.claim_eligible_monthly_vouchers()
RETURNS INT AS '
DECLARE
  v_uid         UUID := auth.uid();
  v_role_id     VARCHAR(8);
  v_app_now     TIMESTAMPTZ := public.app_now();
  v_now_wib     TIMESTAMP := (v_app_now AT TIME ZONE ''Asia/Jakarta'');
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
      INSERT INTO public.user_vouchers (user_data_id, voucher_id, is_used, acquired_at)
      VALUES (v_uid, v_vch.id, FALSE, v_app_now);
      v_granted := v_granted + 1;
    END IF;
  END LOOP;

  RETURN v_granted;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;