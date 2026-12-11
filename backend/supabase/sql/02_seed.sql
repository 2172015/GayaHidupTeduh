-- ============================================================================
-- 02_SEED.SQL — GAYA HIDUP TEDUH (REVISI FINAL: 5 ASPEK DIARY & 7 DIMENSI MOOD)
-- Jalankan setelah 01_schema.sql berhasil dieksekusi
-- ============================================================================

-- 1. Master Roles
INSERT INTO public.user_roles (id, role_name, description) VALUES
  ('ROL001', 'client', 'Pengguna umum yang menggunakan diary, mood tracker, dan layanan konseling.'),
  ('ROL002', 'counselor', 'Psikolog atau konselor terverifikasi yang membuka jadwal dan menangani sesi.'),
  ('ROL003', 'admin', 'Administrator sistem pengelola master data, verifikasi konselor, dan laporan.');

-- 2. Master Diary Aspects (5 Aspek Resmi Me & My Everyday Story)
INSERT INTO public.diary_aspects (id, aspect_category, question, description, is_active) VALUES
  (
    'ASP001',
    'Me & My God',
    'Apakah hari ini kau sudah bercakap-cakap dengan Tuhan?',
    E'Bagian ini tentang:\n• Sikap hatimu untuk menyapa Tuhan dengan penuh cinta hari ini.\n• Pesan yang kau dapatkan pada waktu kau datang pada Tuhan dan berdoa.\n• Peristiwa yang membuatmu merasa Tuhan sungguh hadir sangat dekat di hidupmu, menemani dan mengatur semua yang baik untukmu.\n• Doa dan keinginan hatimu. Juga hari dan tanggal ketika Tuhan menjawab doa-doamu di waktu dan dengan cara yang tak terduga.',
    TRUE
  ),
  (
    'ASP002',
    'Me & My Beloved',
    'Apakah hari ini kau digerakkan Tuhan melakukan sesuatu untuk seseorang?',
    E'Bagian ini tentang:\n• Hal-hal yang kau lakukan untuk menunjukkan kasih dan perhatian kepada orang-orang di sekitarmu.\n• Kegiatan yang kau lakukan untuk membangun waktu yang berkualitas bersama keluarga.\n• Percakapan paling berkesan hari ini dengan orang-orang yang kau sayangi.\n• Kebaikan indah dan sebuah pemberian untuk seseorang. Sesuatu yang menyentuh hatinya dan membuatnya merasa dicintai.',
    TRUE
  ),
  (
    'ASP003',
    'Me & My Feeling',
    'Apakah hari ini kau sudah mengungkapkan perasaan-perasaanmu?',
    E'Bagian ini tentang:\n• Perasaan-perasaan yang mengganggumu dan caramu berespon untuk mengendalikannya.\n• Masalah-masalah yang membebanimu dan bagaimana kau berusaha bijaksana untuk mengatasinya.\n• Kebiasaan dan perilaku buruk yang ingin kau hilangkan yang selama ini membelenggu dan merusak hidupmu.\n• Perubahan karakter dan sikap hati yang kau rindukan terjadi dalam dirimu.',
    TRUE
  ),
  (
    'ASP004',
    'Me & My Lifestyle',
    'Apakah hari ini kau sudah mengelola tubuhmu nyaman, senang dan sehat?',
    E'Bagian ini tentang:\n• Kebiasaan baik yang kau lakukan agar tubuh serta pikiranmu lebih sehat.\n• Hal-hal yang kau lakukan untuk memperbaiki penampilan dengan cara yang sederhana namun membuatmu menjadi menarik dan percaya diri.\n• Daftar musik dan lagu yang kau dengarkan, buku yang kau baca dan film inspiratif yang kau tonton.\n• Jadwal kegiatan, olahraga, belanja dan catatan pengeluaranmu setiap hari.',
    TRUE
  ),
  (
    'ASP005',
    'Me & My Passion',
    'Apakah hari ini kau sudah menggunakan karuniamu untuk mengembangkan diri?',
    E'Bagian ini tentang:\n• Jadwal pekerjaan, studi, meeting dan pengingat akan tugas-tugasmu.\n• Hobi, kegiatan yang kau gemari, dan rencana proyek-proyek impianmu.\n• Ide-ide menarik dan kreatif untuk memaksimalkan potensi yang ada dalammu.\n• Usahamu untuk meningkatkan keterampilan dan talentamu.\n• Hal-hal yang kau lakukan dengan bakat dan semua kelebihanmu untuk melayani Tuhan dan sesama.',
    TRUE
  );

-- 3. Master Mood Dimensions (7 Dimensi Resmi — Skala Likert 1-5)
INSERT INTO public.mood_dimensions (id, dimension, question, is_negative, is_active) VALUES
  ('DIM001', 'Bahagia', 'Seberapa cerah hatimu hari ini? Hal kecil apa yang memantik senyummu?', FALSE, TRUE),
  ('DIM002', 'Tenang', 'Seberapa damai hening yang kau rasakan? Bagaimana caramu merawat jeda hari ini?', FALSE, TRUE),
  ('DIM003', 'Puas', 'Seberapa utuh perasaanmu hari ini? Pencapaian apa yang sedang kau syukuri?', FALSE, TRUE),
  ('DIM004', 'Energi', 'Seberapa penuh tenaga fisik dan batinmu? Apakah tubuhmu sedang meminta istirahat?', FALSE, TRUE),
  ('DIM005', 'Cemas', 'Seberapa riuh pikiranmu saat ini? Kekhawatiran apa yang sedang melintas?', TRUE, TRUE),
  ('DIM006', 'Marah', 'Seberapa panas emosimu hari ini? Apa yang sedang mengusik ketenanganmu?', TRUE, TRUE),
  ('DIM007', 'Sedih', 'Seberapa berat awan yang memayungi harimu? Adakah hal yang sedang membebanimu?', TRUE, TRUE);

-- 4. Master Vouchers
INSERT INTO public.vouchers (id, code, title, description, discount_type, discount_value, max_discount_amount, is_active, valid_until) VALUES
  ('VCH001', 'TEDUH25K', 'Potongan Rp25.000', 'Potongan langsung Rp25.000 untuk sesi konseling.', 'fixed_amount', 25000, NULL, TRUE, NOW() + INTERVAL '90 days'),
  ('VCH002', 'DISKON20', 'Diskon 20% (Maks. Rp50.000)', 'Potongan 20% dengan batas maksimal Rp50.000 untuk checkout sesi.', 'percentage', 20, 50000, TRUE, NOW() + INTERVAL '90 days'),
  ('VCH003', 'FREESESI', 'Gratis 1 Sesi Konseling', 'Gratis biaya 1 sesi konseling sebagai hadiah pencapaian gamifikasi.', 'free_session', 1, NULL, TRUE, NOW() + INTERVAL '180 days'),
  ('VCH004', 'EXPIRED10', 'Promo Lama Rp10.000', 'Contoh voucher tidak aktif / kadaluarsa untuk pengujian validasi.', 'fixed_amount', 10000, NULL, FALSE, NOW() - INTERVAL '10 days');

-- 5. Master Achievements & Achievement Rewards
INSERT INTO public.achievements (id, name, description, rule_type, rule_value) VALUES
  ('ACH001', 'Langkah Pertama', 'Menulis halaman Me & My Everyday Story pertamamu.', 'diary_count', 1),
  ('ACH002', 'Tunas Ketenangan', 'Menjaga konsistensi Pohon Kehidupan selama 3 hari berturut-turut.', 'mood_streak', 3),
  ('ACH003', 'Pohon Kehidupan Rimbun', 'Menjaga streak check-in mood harian selama 30 hari berturut-turut.', 'mood_streak', 30),
  ('ACH004', 'Refleksi Mingguan', 'Menyelesaikan 7 catatan diary penuh dalam satu minggu (tanpa hadiah voucher).', 'diary_count', 7);

INSERT INTO public.achievement_rewards (achievement_id, voucher_id) VALUES
  ('ACH001', 'VCH001'),
  ('ACH002', 'VCH002'),
  ('ACH003', 'VCH003');

-- 6. Dummy Users & Semua Case Transaksional
DO '
DECLARE
  v_client_id      UUID := ''11111111-1111-4111-8111-111111111111'';
  v_counselor_id   UUID := ''22222222-2222-4222-8222-222222222222'';
  v_admin_id       UUID := ''33333333-3333-4333-8333-333333333333'';
  v_client2_id     UUID := ''44444444-4444-4444-8444-444444444444'';
  v_counselor2_id  UUID := ''55555555-5555-4555-8555-555555555555'';
  v_pw_hash        TEXT := extensions.crypt(''123456'', extensions.gen_salt(''bf''));

  v_diary_today    TIMESTAMPTZ := NOW() - INTERVAL ''2 hours'';
  v_diary_old      TIMESTAMPTZ := NOW() - INTERVAL ''2 days'';
  v_diary_deleted  TIMESTAMPTZ := NOW() - INTERVAL ''4 days'';

  v_mood_d1        TIMESTAMPTZ := NOW() - INTERVAL ''2 days'';
  v_mood_d2        TIMESTAMPTZ := NOW() - INTERVAL ''1 day'';
  v_mood_d3        TIMESTAMPTZ := NOW() - INTERVAL ''1 hour'';

  v_tpl_active     VARCHAR(15);
  v_tpl_deleted    VARCHAR(15);

  v_sch_completed  VARCHAR(15);
  v_sch_ongoing    VARCHAR(15);
  v_sch_scheduled  VARCHAR(15);
  v_sch_reserved   VARCHAR(15);
  v_sch_available  VARCHAR(15);
  v_sch_closed     VARCHAR(15);

  v_ses_completed  VARCHAR(15);
  v_ses_ongoing    VARCHAR(15);
  v_ses_scheduled  VARCHAR(15);
  v_ses_pending    VARCHAR(15);
  v_ses_cancelled  VARCHAR(15);

  v_uvc_1          VARCHAR(15);
  v_uvc_2          VARCHAR(15);
  v_uvc_3          VARCHAR(15);

  v_trx_paid_1     VARCHAR(15);
  v_trx_paid_multi VARCHAR(15);
  v_trx_pending    VARCHAR(15);
  v_trx_cancelled  VARCHAR(15);

  v_msg_2          VARCHAR(15);
BEGIN
  -- 6A. Users (auth.users + auth.identities; user_role_id di raw_app_meta_data)
  INSERT INTO auth.users (
    instance_id, id, aud, role, email, encrypted_password,
    email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
    created_at, updated_at, confirmation_token, email_change,
    email_change_token_new, recovery_token
  ) VALUES
  (
    ''00000000-0000-0000-0000-000000000000'', v_client_id, ''authenticated'', ''authenticated'',
    ''client@teduh.app'', v_pw_hash, NOW(),
    ''{"provider":"email","providers":["email"],"user_role_id":"ROL001"}''::jsonb,
    ''{"username":"client","full_name":"Nadia Pratama","gender":"female","phone":"081234567801","bio":"Belajar hidup lebih tenang satu hari pada satu waktu.","avatar_asset":"assets/images/profilepicture/female_1.jpg"}''::jsonb,
    NOW(), NOW(), '''', '''', '''', ''''
  ),
  (
    ''00000000-0000-0000-0000-000000000000'', v_counselor_id, ''authenticated'', ''authenticated'',
    ''counselor@teduh.app'', v_pw_hash, NOW(),
    ''{"provider":"email","providers":["email"],"user_role_id":"ROL002"}''::jsonb,
    ''{"username":"counselor","full_name":"Dr. Sarah Wijaya, M.Psi.","gender":"female","phone":"081234567802","bio":"Psikolog klinis dewasa fokus pada stres kerja, kecemasan, dan regulasi emosi.","avatar_asset":"assets/images/profilepicture/female_1.jpg"}''::jsonb,
    NOW(), NOW(), '''', '''', '''', ''''
  ),
  (
    ''00000000-0000-0000-0000-000000000000'', v_admin_id, ''authenticated'', ''authenticated'',
    ''admin@teduh.app'', v_pw_hash, NOW(),
    ''{"provider":"email","providers":["email"],"user_role_id":"ROL003"}''::jsonb,
    ''{"username":"admin","full_name":"Admin Gaya Hidup Teduh","gender":"male","phone":"081234567803","bio":"Pengelola operasional platform Gaya Hidup Teduh.","avatar_asset":"assets/images/profilepicture/male_1.jpg"}''::jsonb,
    NOW(), NOW(), '''', '''', '''', ''''
  ),
  (
    ''00000000-0000-0000-0000-000000000000'', v_client2_id, ''authenticated'', ''authenticated'',
    ''client2@teduh.app'', v_pw_hash, NOW(),
    ''{"provider":"email","providers":["email"],"user_role_id":"ROL001"}''::jsonb,
    ''{"username":"client2","full_name":"Raka Mahendra","gender":"male","phone":"081234567804","bio":"Mahasiswa tingkat akhir mencari keseimbangan hidup.","avatar_asset":"assets/images/profilepicture/male_1.jpg"}''::jsonb,
    NOW(), NOW(), '''', '''', '''', ''''
  ),
  (
    ''00000000-0000-0000-0000-000000000000'', v_counselor2_id, ''authenticated'', ''authenticated'',
    ''counselor2@teduh.app'', v_pw_hash, NOW(),
    ''{"provider":"email","providers":["email"],"user_role_id":"ROL002"}''::jsonb,
    ''{"username":"counselor2","full_name":"Bima Santoso, M.Psi.","gender":"male","phone":"081234567805","bio":"Konselor karir dan relasi interpersonal.","avatar_asset":"assets/images/profilepicture/male_1.jpg"}''::jsonb,
    NOW(), NOW(), '''', '''', '''', ''''
  );

  INSERT INTO auth.identities (
    id, user_id, identity_data, provider, provider_id, last_sign_in_at, created_at, updated_at
  ) VALUES
    (gen_random_uuid(), v_client_id, jsonb_build_object(''sub'', v_client_id::text, ''email'', ''client@teduh.app''), ''email'', v_client_id::text, NOW(), NOW(), NOW()),
    (gen_random_uuid(), v_counselor_id, jsonb_build_object(''sub'', v_counselor_id::text, ''email'', ''counselor@teduh.app''), ''email'', v_counselor_id::text, NOW(), NOW(), NOW()),
    (gen_random_uuid(), v_admin_id, jsonb_build_object(''sub'', v_admin_id::text, ''email'', ''admin@teduh.app''), ''email'', v_admin_id::text, NOW(), NOW(), NOW()),
    (gen_random_uuid(), v_client2_id, jsonb_build_object(''sub'', v_client2_id::text, ''email'', ''client2@teduh.app''), ''email'', v_client2_id::text, NOW(), NOW(), NOW()),
    (gen_random_uuid(), v_counselor2_id, jsonb_build_object(''sub'', v_counselor2_id::text, ''email'', ''counselor2@teduh.app''), ''email'', v_counselor2_id::text, NOW(), NOW(), NOW());

  -- 6B. Counselor Details
  INSERT INTO public.counselor_details (profile_id, profession_title, default_fee, is_verified) VALUES
    (v_counselor_id, ''Psikolog Klinis Dewasa'', 150000, TRUE),
    (v_counselor2_id, ''Konselor Karir & Relasi'', 120000, FALSE);

  -- 6C. Diaries & Diary Details (5 Aspek: ASP001..ASP005)
  INSERT INTO public.diaries (created_at, profile_id, title, ai_summary, deleted_at) VALUES
    (v_diary_today, v_client_id, ''Pagi yang Lebih Tenang'', NULL, NULL),
    (v_diary_old, v_client_id, ''Tekanan Deadline Minggu Ini'', ''Pengguna merasakan kelelahan akibat beban tugas, namun mulai menemukan kelegaan setelah berbagi cerita dengan orang terdekat.'', NULL),
    (v_diary_deleted, v_client_id, ''Catatan Draft Lama (Terhapus)'', NULL, NOW() - INTERVAL ''3 days'');

  INSERT INTO public.diary_details (diary_created_at, diary_aspect_id, content) VALUES
    -- Diary hari ini sengaja baru diisi 2 dari 5 aspek (untuk tes state belum lengkap di Home)
    (v_diary_today, ''ASP001'', ''Bersyukur pagi ini bisa memulai hari dengan doa yang tenang sebelum beraktivitas.''),
    (v_diary_today, ''ASP003'', ''Pikiran terasa lebih jernih dan ringan setelah bangun lebih awal.''),
    -- Diary lama terisi lengkap 5 aspek
    (v_diary_old, ''ASP001'', ''Belajar berserah saat jadwal terasa padat dan meminta ketenangan hati.''),
    (v_diary_old, ''ASP002'', ''Sempat menelepon sahabat di malam hari dan merasa sangat didengarkan.''),
    (v_diary_old, ''ASP003'', ''Cukup cemas karena revisi menumpuk sejak awal minggu, namun perlahan reda.''),
    (v_diary_old, ''ASP004'', ''Peregangan ringan 15 menit dan tidur lebih awal membantu memulihkan tubuh.''),
    (v_diary_old, ''ASP005'', ''Berhasil menyusun ulang prioritas pekerjaan menjadi langkah-langkah kecil.''),
    -- Diary terhapus
    (v_diary_deleted, ''ASP003'', ''Ini adalah isi catatan yang sudah dihapus pengguna.'');

  -- 6D. Mood Records & Mood Details (Streak 3 Hari, 7 Dimensi Skala 1-5)
  INSERT INTO public.mood_records (created_at, profile_id, recorded_date, ai_summary) VALUES
    (v_mood_d1, v_client_id, CURRENT_DATE - 2, ''Kecemasan dan kelelahan cukup tinggi, disarankan mengambil jeda istirahat.''),
    (v_mood_d2, v_client_id, CURRENT_DATE - 1, ''Kondisi emosi mulai stabil dengan penurunan kecemasan yang signifikan.''),
    (v_mood_d3, v_client_id, CURRENT_DATE, ''Keseimbangan emosi sangat baik; ketenangan dan energi berada di level optimal.'');

  INSERT INTO public.mood_details (mood_record_created_at, mood_dimension_id, score) VALUES
    -- 2 hari lalu (cenderung rendah)
    (v_mood_d1, ''DIM001'', 2), (v_mood_d1, ''DIM002'', 2), (v_mood_d1, ''DIM003'', 2), (v_mood_d1, ''DIM004'', 2),
    (v_mood_d1, ''DIM005'', 4), (v_mood_d1, ''DIM006'', 3), (v_mood_d1, ''DIM007'', 4),
    -- Kemarin (seimbang)
    (v_mood_d2, ''DIM001'', 3), (v_mood_d2, ''DIM002'', 3), (v_mood_d2, ''DIM003'', 3), (v_mood_d2, ''DIM004'', 3),
    (v_mood_d2, ''DIM005'', 3), (v_mood_d2, ''DIM006'', 2), (v_mood_d2, ''DIM007'', 2),
    -- Hari ini (tinggi / optimal)
    (v_mood_d3, ''DIM001'', 4), (v_mood_d3, ''DIM002'', 5), (v_mood_d3, ''DIM003'', 4), (v_mood_d3, ''DIM004'', 4),
    (v_mood_d3, ''DIM005'', 2), (v_mood_d3, ''DIM006'', 1), (v_mood_d3, ''DIM007'', 1);

  -- 6E. Schedule Templates
  INSERT INTO public.schedule_templates (profile_id, name, slots_json, deleted_at)
  VALUES (
    v_counselor_id,
    ''Preset Reguler Harian'',
    ''[{"start":"09:00","end":"10:00"},{"start":"13:00","end":"14:00"},{"start":"16:00","end":"17:00"}]''::jsonb,
    NULL
  ) RETURNING id INTO v_tpl_active;

  INSERT INTO public.schedule_templates (profile_id, name, slots_json, deleted_at)
  VALUES (
    v_counselor_id,
    ''Preset Akhir Pekan Lama'',
    ''[{"start":"10:00","end":"11:00"}]''::jsonb,
    NOW() - INTERVAL ''1 day''
  ) RETURNING id INTO v_tpl_deleted;

  -- 6F. Counseling Schedules
  INSERT INTO public.counseling_schedules (schedule_template_id, profile_id, schedule_date, start_time, end_time, fee, status)
  VALUES (v_tpl_deleted, v_counselor_id, CURRENT_DATE - 3, ''10:00'', ''11:00'', 150000, ''booked'')
  RETURNING id INTO v_sch_completed;

  INSERT INTO public.counseling_schedules (schedule_template_id, profile_id, schedule_date, start_time, end_time, fee, status)
  VALUES (v_tpl_active, v_counselor_id, CURRENT_DATE, ''13:00'', ''14:00'', 150000, ''booked'')
  RETURNING id INTO v_sch_ongoing;

  INSERT INTO public.counseling_schedules (schedule_template_id, profile_id, schedule_date, start_time, end_time, fee, status)
  VALUES (v_tpl_active, v_counselor_id, CURRENT_DATE + 1, ''09:00'', ''10:00'', 150000, ''booked'')
  RETURNING id INTO v_sch_scheduled;

  INSERT INTO public.counseling_schedules (schedule_template_id, profile_id, schedule_date, start_time, end_time, fee, status)
  VALUES (v_tpl_active, v_counselor_id, CURRENT_DATE + 2, ''16:00'', ''17:00'', 150000, ''reserved'')
  RETURNING id INTO v_sch_reserved;

  INSERT INTO public.counseling_schedules (schedule_template_id, profile_id, schedule_date, start_time, end_time, fee, status)
  VALUES (v_tpl_active, v_counselor_id, CURRENT_DATE + 3, ''09:00'', ''10:00'', 150000, ''available'')
  RETURNING id INTO v_sch_available;

  INSERT INTO public.counseling_schedules (schedule_template_id, profile_id, schedule_date, start_time, end_time, fee, status)
  VALUES (v_tpl_active, v_counselor_id, CURRENT_DATE + 3, ''13:00'', ''14:00'', 150000, ''closed'')
  RETURNING id INTO v_sch_closed;

  -- 6G. Counseling Sessions
  INSERT INTO public.counseling_sessions (counseling_schedule_id, client_profile_id, counselor_profile_id, client_notes, meet_link, status, user_rating, user_review)
  VALUES (
    v_sch_completed, v_client_id, v_counselor_id,
    ''Ingin membahas cara mengelola stres akibat deadline dan pola tidur yang berantakan.'',
    ''https://meet.google.com/teduh-sesi-001'',
    ''completed'', 5, ''Sesi sangat menenangkan, dr. Sarah membantu saya memetakan pemicu stres dengan jelas.''
  ) RETURNING id INTO v_ses_completed;

  INSERT INTO public.counseling_sessions (counseling_schedule_id, client_profile_id, counselor_profile_id, client_notes, meet_link, status)
  VALUES (
    v_sch_ongoing, v_client_id, v_counselor_id,
    ''Sesi lanjutan evaluasi latihan pernapasan dan diary mingguan.'',
    ''https://meet.google.com/teduh-sesi-002'',
    ''ongoing''
  ) RETURNING id INTO v_ses_ongoing;

  INSERT INTO public.counseling_sessions (counseling_schedule_id, client_profile_id, counselor_profile_id, client_notes, meet_link, status)
  VALUES (
    v_sch_scheduled, v_client_id, v_counselor_id,
    ''Membahas batasan sehat (boundaries) di lingkungan kerja.'',
    ''https://meet.google.com/teduh-sesi-003'',
    ''scheduled''
  ) RETURNING id INTO v_ses_scheduled;

  INSERT INTO public.counseling_sessions (counseling_schedule_id, client_profile_id, counselor_profile_id, client_notes, meet_link, status)
  VALUES (
    v_sch_reserved, v_client_id, v_counselor_id,
    ''Persiapan menghadapi presentasi besar bulan depan.'',
    NULL,
    ''pending_payment''
  ) RETURNING id INTO v_ses_pending;

  INSERT INTO public.counseling_sessions (counseling_schedule_id, client_profile_id, counselor_profile_id, client_notes, meet_link, status)
  VALUES (
    v_sch_scheduled, v_client2_id, v_counselor_id,
    ''Jadwal bentrok, terpaksa membatalkan pesanan.'',
    NULL,
    ''cancelled''
  ) RETURNING id INTO v_ses_cancelled;

  -- 6H. User Achievements & User Vouchers
  INSERT INTO public.user_achievements (profile_id, achievement_id, acquired_at) VALUES
    (v_client_id, ''ACH001'', NOW() - INTERVAL ''4 days''),
    (v_client_id, ''ACH002'', NOW() - INTERVAL ''1 hour'');

  INSERT INTO public.user_vouchers (profile_id, voucher_id, is_used, acquired_at)
  VALUES (v_client_id, ''VCH001'', TRUE, NOW() - INTERVAL ''4 days'')
  RETURNING id INTO v_uvc_1;

  INSERT INTO public.user_vouchers (profile_id, voucher_id, is_used, acquired_at)
  VALUES (v_client_id, ''VCH002'', TRUE, NOW() - INTERVAL ''2 days'')
  RETURNING id INTO v_uvc_2;

  INSERT INTO public.user_vouchers (profile_id, voucher_id, is_used, acquired_at)
  VALUES (v_client_id, ''VCH003'', FALSE, NOW() - INTERVAL ''1 hour'')
  RETURNING id INTO v_uvc_3;

  -- 6I. Transactions, Transaction Details & Used Vouchers
  INSERT INTO public.transactions (profile_id, payment_method, discount_amount, total_payment, payment_status, paid_at)
  VALUES (v_client_id, ''qris'', 25000, 125000, ''paid'', NOW() - INTERVAL ''4 days'')
  RETURNING id INTO v_trx_paid_1;

  INSERT INTO public.transaction_details (transaction_id, counseling_session_id, subtotal_price)
  VALUES (v_trx_paid_1, v_ses_completed, 150000);

  INSERT INTO public.used_vouchers (transaction_id, user_voucher_id, used_at)
  VALUES (v_trx_paid_1, v_uvc_1, NOW() - INTERVAL ''4 days'');

  INSERT INTO public.transactions (profile_id, payment_method, discount_amount, total_payment, payment_status, paid_at)
  VALUES (v_client_id, ''bca_va'', 50000, 250000, ''paid'', NOW() - INTERVAL ''1 day'')
  RETURNING id INTO v_trx_paid_multi;

  INSERT INTO public.transaction_details (transaction_id, counseling_session_id, subtotal_price) VALUES
    (v_trx_paid_multi, v_ses_ongoing, 150000),
    (v_trx_paid_multi, v_ses_scheduled, 150000);

  INSERT INTO public.used_vouchers (transaction_id, user_voucher_id, used_at)
  VALUES (v_trx_paid_multi, v_uvc_2, NOW() - INTERVAL ''1 day'');

  INSERT INTO public.transactions (profile_id, payment_method, discount_amount, total_payment, payment_status, paid_at)
  VALUES (v_client_id, ''voucher_full'', 150000, 0, ''pending'', NULL)
  RETURNING id INTO v_trx_pending;

  INSERT INTO public.transaction_details (transaction_id, counseling_session_id, subtotal_price)
  VALUES (v_trx_pending, v_ses_pending, 150000);

  INSERT INTO public.used_vouchers (transaction_id, user_voucher_id, used_at)
  VALUES (v_trx_pending, v_uvc_3, NOW() - INTERVAL ''30 minutes'');

  INSERT INTO public.transactions (profile_id, payment_method, discount_amount, total_payment, payment_status, paid_at)
  VALUES (v_client2_id, ''gopay'', 0, 150000, ''cancelled'', NULL)
  RETURNING id INTO v_trx_cancelled;

  INSERT INTO public.transaction_details (transaction_id, counseling_session_id, subtotal_price)
  VALUES (v_trx_cancelled, v_ses_cancelled, 150000);

  -- 6J. Counseling Notes
  INSERT INTO public.counseling_notes (counseling_session_id, content) VALUES
    (v_ses_completed, ''Klien menunjukkan respons sangat baik terhadap teknik grounding 5-4-3-2-1. Direkomendasikan konsisten mengisi diary setiap malam sebelum pukul 22.00.''),
    (v_ses_ongoing, ''Perkembangan positif dibanding sesi pertama. Pola tidur membaik dari 4 jam menjadi 6,5 jam per malam.'');

  -- 6K. Mail Messages & Mail Attachments
  INSERT INTO public.mail_messages (mail_room_counseling_session_id, sender_profile_id, content, is_read, created_at)
  VALUES (
    v_ses_completed, v_client_id,
    ''Halo Dok, terima kasih untuk sesi kemarin. Saya boleh minta salinan lembar latihan pernapasan yang tadi sempat dibahas?'',
    TRUE, NOW() - INTERVAL ''2 days''
  );

  INSERT INTO public.mail_messages (mail_room_counseling_session_id, sender_profile_id, content, is_read, created_at)
  VALUES (
    v_ses_completed, v_counselor_id,
    ''Halo Nadia, tentu saja. Berikut saya lampirkan panduan latihan pernapasan 4-7-8 dalam format PDF. Silakan dicoba setiap malam ya.'',
    TRUE, NOW() - INTERVAL ''1 day 20 hours''
  ) RETURNING id INTO v_msg_2;

  INSERT INTO public.mail_attachments (mail_message_id, file_url, file_name, file_type)
  VALUES (
    v_msg_2,
    ''mail-attachments/panduan_pernapasan_478.pdf'',
    ''panduan_pernapasan_478.pdf'',
    ''application/pdf''
  );

  INSERT INTO public.mail_messages (mail_room_counseling_session_id, sender_profile_id, content, is_read, created_at)
  VALUES (
    v_ses_completed, v_client_id,
    ''Sudah saya unduh, Dok. Terima kasih banyak atas panduannya!'',
    FALSE, NOW() - INTERVAL ''1 day 18 hours''
  );

  INSERT INTO public.mail_messages (mail_room_counseling_session_id, sender_profile_id, content, is_read)
  VALUES (
    v_ses_scheduled, v_counselor_id,
    ''Halo Nadia, sampai bertemu besok pukul 09.00 WIB. Jika ada topik tambahan yang ingin disiapkan, boleh kabari lewat ruang pesan ini ya.'',
    FALSE
  );

  -- 6L. Notifications
  INSERT INTO public.notifications (profile_id, title, body, type, reference_id, is_read, deleted_at) VALUES
    (v_client_id, ''Pencapaian Baru: Tunas Ketenangan!'', ''Selamat! Streak Pohon Kehidupanmu mencapai 3 hari berturut-turut.'', ''achievement'', ''ACH002'', FALSE, NULL),
    (v_client_id, ''Pesan Baru dari Dr. Sarah Wijaya'', ''Halo Nadia, sampai bertemu besok pukul 09.00 WIB...'', ''mail_message'', v_ses_scheduled, FALSE, NULL),
    (v_client_id, ''Pembayaran Berhasil'', ''Pembayaran transaksi sesi konseling telah dikonfirmasi.'', ''transaction'', v_trx_paid_multi, TRUE, NULL),
    (v_client_id, ''Notifikasi Lama (Terhapus)'', ''Contoh notifikasi yang sudah dihapus oleh pengguna.'', ''system'', NULL, TRUE, NOW() - INTERVAL ''1 day''),
    (v_counselor_id, ''Booking Sesi Baru'', ''Nadia Pratama telah menjadwalkan sesi konseling untuk besok pukul 09.00 WIB.'', ''session'', v_ses_scheduled, FALSE, NULL);

  -- 6M. User Activity Logs
  INSERT INTO public.user_activity_logs (profile_id, action, description) VALUES
    (v_client_id, ''CREATE_DIARY'', ''Menulis halaman diary baru: Pagi yang Lebih Tenang.''),
    (v_client_id, ''CHECKIN_MOOD'', ''Mengisi Pohon Kehidupan harian (Streak ke-3).''),
    (v_client_id, ''BOOK_SESSION'', ''Melakukan checkout 2 sesi konseling dengan kode voucher DISKON20.''),
    (v_admin_id, ''VERIFY_COUNSELOR'', ''Memverifikasi akun konselor Dr. Sarah Wijaya, M.Psi.'');
END;
';