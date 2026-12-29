-- ============================================================================
-- 02_SEED.SQL — GAYA HIDUP TEDUH (3 CLIENT, 7 COUNSELOR, 1 ADMIN)
-- Seluruh data mood & diary paling baru adalah KEMARIN (WIB / Asia/Jakarta)
-- Tanpa data sesi pending_payment / transaksi pending (diuji langsung via Midtrans)
-- Jalankan setelah 01_schema.sql berhasil dieksekusi
-- ============================================================================

-- 1. Master Roles
INSERT INTO public.user_roles (id, role_name, description) VALUES
  ('ROL001', 'client', 'Pengguna umum yang menggunakan diary, mood tracker, dan layanan konseling.'),
  ('ROL002', 'counselor', 'Psikolog atau konselor yang membuka jadwal dan menangani sesi.'),
  ('ROL003', 'admin', 'Administrator sistem pengelola master data, verifikasi konselor, dan laporan.');

-- 2. Master Diary Aspects (dengan icon_name)
INSERT INTO public.diary_aspects (id, aspect_category, question, description, icon_name, is_active) VALUES
  (
    'ASP001',
    'Me & My God',
    'Apakah hari ini kau sudah bercakap-cakap dengan Tuhan?',
    E'Bagian ini tentang:\n• Sikap hatimu untuk menyapa Tuhan dengan penuh cinta hari ini.\n• Pesan yang kau dapatkan pada waktu kau datang pada Tuhan dan berdoa.\n• Peristiwa yang membuatmu merasa Tuhan sungguh hadir sangat dekat di hidupmu, menemani dan mengatur semua yang baik untukmu.\n• Doa dan keinginan hatimu. Juga hari dan tanggal ketika Tuhan menjawab doa-doamu di waktu dan dengan cara yang tak terduga.',
    'auto_awesome',
    TRUE
  ),
  (
    'ASP002',
    'Me & My Beloved',
    'Apakah hari ini kau digerakkan Tuhan melakukan sesuatu untuk seseorang?',
    E'Bagian ini tentang:\n• Hal-hal yang kau lakukan untuk menunjukkan kasih dan perhatian kepada orang-orang di sekitarmu.\n• Kegiatan yang kau lakukan untuk membangun waktu yang berkualitas bersama keluarga.\n• Percakapan paling berkesan hari ini dengan orang-orang yang kau sayangi.\n• Kebaikan indah dan sebuah pemberian untuk seseorang. Sesuatu yang menyentuh hatinya dan membuatnya merasa dicintai.',
    'favorite',
    TRUE
  ),
  (
    'ASP003',
    'Me & My Feeling',
    'Apakah hari ini kau sudah mengungkapkan perasaan-perasaanmu?',
    E'Bagian ini tentang:\n• Perasaan-perasaan yang mengganggumu dan caramu berespon untuk mengendalikannya.\n• Masalah-masalah yang membebanimu dan bagaimana kau berusaha bijaksana untuk mengatasinya.\n• Kebiasaan dan perilaku buruk yang ingin kau hilangkan yang selama ini membelenggu dan merusak hidupmu.\n• Perubahan karakter dan sikap hati yang kau rindukan terjadi dalam dirimu.',
    'sentiment_satisfied',
    TRUE
  ),
  (
    'ASP004',
    'Me & My Lifestyle',
    'Apakah hari ini kau sudah mengelola tubuhmu nyaman, senang dan sehat?',
    E'Bagian ini tentang:\n• Kebiasaan baik yang kau lakukan agar tubuh serta pikiranmu lebih sehat.\n• Hal-hal yang kau lakukan untuk memperbaiki penampilan dengan cara yang sederhana namun membuatmu menjadi menarik dan percaya diri.\n• Daftar musik dan lagu yang kau dengarkan, buku yang kau baca dan film inspiratif yang kau tonton.\n• Jadwal kegiatan, olahraga, belanja dan catatan pengeluaranmu setiap hari.',
    'spa',
    TRUE
  ),
  (
    'ASP005',
    'Me & My Passion',
    'Apakah hari ini kau sudah menggunakan karuniamu untuk mengembangkan diri?',
    E'Bagian ini tentang:\n• Jadwal pekerjaan, studi, meeting dan pengingat akan tugas-tugasmu.\n• Hobi, kegiatan yang kau gemari, dan rencana proyek-proyek impianmu.\n• Ide-ide menarik dan kreatif untuk memaksimalkan potensi yang ada dalammu.\n• Usahamu untuk meningkatkan keterampilan dan talentamu.\n• Hal-hal yang kau lakukan dengan bakat dan semua kelebihanmu untuk melayani Tuhan dan sesama.',
    'local_fire_department',
    TRUE
  );

-- 3. Master Mood Dimensions (dengan image_url)
INSERT INTO public.mood_dimensions (id, dimension, question, image_url, is_negative, is_active) VALUES
  ('DIM001', 'Bahagia', 'Seberapa cerah hatimu hari ini? Hal kecil apa yang memantik senyummu?', 'assets/images/moodtracker/Bahagia.png', FALSE, TRUE),
  ('DIM002', 'Tenang', 'Seberapa damai hening yang kau rasakan? Bagaimana caramu merawat jeda hari ini?', 'assets/images/moodtracker/Tenang.png', FALSE, TRUE),
  ('DIM003', 'Puas', 'Seberapa utuh perasaanmu hari ini? Pencapaian apa yang sedang kau syukuri?', 'assets/images/moodtracker/Puas.png', FALSE, TRUE),
  ('DIM004', 'Energi', 'Seberapa penuh tenaga fisik dan batinmu? Apakah tubuhmu sedang meminta istirahat?', 'assets/images/moodtracker/Energi.png', FALSE, TRUE),
  ('DIM005', 'Cemas', 'Seberapa riuh pikiranmu saat ini? Kekhawatiran apa yang sedang melintas?', 'assets/images/moodtracker/Cemas.png', TRUE, TRUE),
  ('DIM006', 'Marah', 'Seberapa panas emosimu hari ini? Apa yang sedang mengusik ketenanganmu?', 'assets/images/moodtracker/Marah.png', TRUE, TRUE),
  ('DIM007', 'Sedih', 'Seberapa berat awan yang memayungi harimu? Adakah hal yang sedang membebanimu?', 'assets/images/moodtracker/Sedih.png', TRUE, TRUE);

-- 4. Master Vouchers (validity_days & distribution_rules JSONB)
INSERT INTO public.vouchers (
  id, code, title, description, discount_type, discount_value,
  max_discount_amount, distribution_rules, is_active, validity_days
) VALUES
  ('VCH001', 'TEDUH25K', 'Potongan Rp25.000', 'Potongan langsung Rp25.000 untuk sesi konseling.', 'fixed_amount', 25000, NULL, '{"type":"manual"}'::jsonb, TRUE, 30),
  ('VCH002', 'DISKON20', 'Diskon 20% (Maks. Rp50.000)', 'Potongan 20% bulanan untuk klien dengan streak aktif minimal 7 hari.', 'percentage', 20, 50000, '{"type":"monthly_streak","min_streak":7,"day_of_month":1}'::jsonb, TRUE, 30),
  ('VCH003', 'FREESESI', 'Gratis 1 Sesi Konseling', 'Gratis biaya 1 sesi konseling sebagai hadiah pencapaian gamifikasi.', 'free_session', 1, NULL, '{"type":"manual"}'::jsonb, TRUE, 60),
  ('VCH004', 'EXPIRED10', 'Promo Lama Rp10.000', 'Contoh voucher tidak aktif atau kedaluwarsa untuk pengujian validasi.', 'fixed_amount', 10000, NULL, '{"type":"manual"}'::jsonb, FALSE, 7),
  ('VCH005', 'WELCOME15', 'Voucher Klien Baru Rp15.000', 'Potongan otomatis untuk pengguna baru Gaya Hidup Teduh.', 'fixed_amount', 15000, NULL, '{"type":"new_client"}'::jsonb, TRUE, 14);

-- 5. Master Achievements & Achievement Rewards (6 Lencana Resmi)
INSERT INTO public.achievements (id, name, description, icon_url, rule_type, rule_value) VALUES
  ('ACH001', 'Tunas Ketenangan', 'Menjaga konsistensi Pohon Kehidupan selama 7 hari berturut-turut.', 'assets/images/achievement_badges/streak_1.png', 'mood_streak', 7),
  ('ACH002', 'Pohon Rindang', 'Menjaga konsistensi Pohon Kehidupan selama 14 hari berturut-turut.', 'assets/images/achievement_badges/streak_2.png', 'mood_streak', 14),
  ('ACH003', 'Pohon Kehidupan Bercahaya', 'Menjaga streak check-in mood harian selama 30 hari berturut-turut.', 'assets/images/achievement_badges/streak_3.png', 'mood_streak', 30),
  ('ACH004', 'Penulis Konsisten', 'Menyelesaikan 7 catatan Me & My Everyday Story.', 'assets/images/achievement_badges/diary_1.png', 'diary_count', 7),
  ('ACH005', 'Perawat Refleksi', 'Menyelesaikan 14 catatan Me & My Everyday Story.', 'assets/images/achievement_badges/diary_2.png', 'diary_count', 14),
  ('ACH006', 'Penjaga Kisah Harian', 'Menyelesaikan 30 catatan Me & My Everyday Story.', 'assets/images/achievement_badges/diary_3.png', 'diary_count', 30);

INSERT INTO public.achievement_rewards (achievement_id, voucher_id) VALUES
  ('ACH001', 'VCH001'),
  ('ACH002', 'VCH002'),
  ('ACH003', 'VCH003'),
  ('ACH004', 'VCH001'),
  ('ACH005', 'VCH002'),
  ('ACH006', 'VCH003');

-- 6. Users & Semua Skenario Transaksional (3 Client, 7 Counselor, 1 Admin)
DO '
DECLARE
  v_today_wib       DATE := (NOW() AT TIME ZONE ''Asia/Jakarta'')::date;
  v_pw_hash         TEXT := extensions.crypt(''123456'', extensions.gen_salt(''bf''));

  -- 3 Clients, 7 Counselors, 1 Admin
  v_client1_id      UUID := ''11111111-1111-4111-8111-111111111111'';
  v_client2_id      UUID := ''44444444-4444-4444-8444-444444444444'';
  v_client3_id      UUID := ''66666666-6666-4666-8666-666666666666'';

  v_counselor1_id   UUID := ''22222222-2222-4222-8222-222222222222'';
  v_counselor2_id   UUID := ''55555555-5555-4555-8555-555555555555'';
  v_counselor3_id   UUID := ''77777777-7777-4777-8777-777777777777'';
  v_counselor4_id   UUID := ''88888888-8888-4888-8888-888888888888'';
  v_counselor5_id   UUID := ''99999999-9999-4999-8999-999999999999'';
  v_counselor6_id   UUID := ''aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'';
  v_counselor7_id   UUID := ''bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'';

  v_admin_id        UUID := ''33333333-3333-4333-8333-333333333333'';

  -- Verification Request IDs
  v_req_c1          VARCHAR(15);
  v_req_c2          VARCHAR(15);
  v_req_c3          VARCHAR(15);
  v_req_c4          VARCHAR(15);
  v_req_c5_old      VARCHAR(15);
  v_req_c5_new      VARCHAR(15);
  v_req_c6          VARCHAR(15);

  -- Loop helper
  v_i               INT;
  v_rec_date        DATE;
  v_ts              TIMESTAMPTZ;

  -- Timestamps Diary (seluruhnya unik dan maksimal kemarin)
  v_d_c1_1          TIMESTAMPTZ;
  v_d_c1_2          TIMESTAMPTZ;
  v_d_c1_3          TIMESTAMPTZ;
  v_d_c1_4          TIMESTAMPTZ;
  v_d_c1_del        TIMESTAMPTZ;

  v_d_c2_1          TIMESTAMPTZ;
  v_d_c2_2          TIMESTAMPTZ;

  v_d_c3_1          TIMESTAMPTZ;
  v_d_c3_2          TIMESTAMPTZ;
  v_d_c3_3          TIMESTAMPTZ;
  v_d_c3_4          TIMESTAMPTZ;
  v_d_c3_5          TIMESTAMPTZ;
  v_d_c3_6          TIMESTAMPTZ;

  -- Schedule Templates
  v_tpl_c1_active   VARCHAR(15);
  v_tpl_c1_deleted  VARCHAR(15);
  v_tpl_c2_active   VARCHAR(15);
  v_tpl_c3_active   VARCHAR(15);
  v_tpl_c4_active   VARCHAR(15);
  v_tpl_c5_active   VARCHAR(15);
  v_tpl_c6_active   VARCHAR(15);
  v_tpl_c7_active   VARCHAR(15);

  -- Schedules yang terhubung ke sesi
  v_sch_c1_comp_cl1 VARCHAR(15);
  v_sch_c1_comp_cl3 VARCHAR(15);
  v_sch_c1_sch_cl1  VARCHAR(15);

  v_sch_c2_comp_cl2 VARCHAR(15);
  v_sch_c2_sch_cl3  VARCHAR(15);

  v_sch_c3_avail_1  VARCHAR(15);

  -- Sessions (tanpa pending_payment)
  v_ses_cl1_comp    VARCHAR(15);
  v_ses_cl1_sched   VARCHAR(15);

  v_ses_cl2_comp    VARCHAR(15);
  v_ses_cl2_cancel  VARCHAR(15);

  v_ses_cl3_comp    VARCHAR(15);
  v_ses_cl3_sched   VARCHAR(15);

  -- User Vouchers
  v_uvc_cl1_1       VARCHAR(15);
  v_uvc_cl1_2       VARCHAR(15);
  v_uvc_cl1_3       VARCHAR(15);
  v_uvc_cl1_4       VARCHAR(15);
  v_uvc_cl2_1       VARCHAR(15);
  v_uvc_cl3_1       VARCHAR(15);
  v_uvc_cl3_2       VARCHAR(15);
  v_uvc_cl3_3       VARCHAR(15);

  -- Transactions (tanpa pending)
  v_trx_cl1_paid1   VARCHAR(15);
  v_trx_cl1_paid2   VARCHAR(15);
  v_trx_cl2_paid    VARCHAR(15);
  v_trx_cl2_cancel  VARCHAR(15);
  v_trx_cl3_paid    VARCHAR(15);

  -- Mail message id untuk lampiran
  v_msg_pdf         VARCHAR(15);
BEGIN
  -- ==========================================================================
  -- 6A. USERS (3 Client, 7 Counselor, 1 Admin)
  -- ==========================================================================
  INSERT INTO auth.users (
    instance_id, id, aud, role, email, encrypted_password,
    email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
    created_at, updated_at, confirmation_token, email_change,
    email_change_token_new, recovery_token
  ) VALUES
  (
    ''00000000-0000-0000-0000-000000000000'', v_client1_id, ''authenticated'', ''authenticated'',
    ''client@teduh.app'', v_pw_hash, NOW(),
    ''{"provider":"email","providers":["email"],"user_role_id":"ROL001"}''::jsonb,
    ''{"username":"client","full_name":"Nadia Pratama","gender":"female","phone":"081234567801","bio":"Belajar hidup lebih tenang satu hari pada satu waktu.","avatar_asset":"assets/images/profilepicture/female_1.jpg"}''::jsonb,
    NOW(), NOW(), '''', '''', '''', ''''
  ),
  (
    ''00000000-0000-0000-0000-000000000000'', v_client2_id, ''authenticated'', ''authenticated'',
    ''client2@teduh.app'', v_pw_hash, NOW(),
    ''{"provider":"email","providers":["email"],"user_role_id":"ROL001"}''::jsonb,
    ''{"username":"client2","full_name":"Raka Mahendra","gender":"male","phone":"081234567804","bio":"Mahasiswa tingkat akhir mencari keseimbangan hidup dan fokus.","avatar_asset":"assets/images/profilepicture/male_1.jpg"}''::jsonb,
    NOW(), NOW(), '''', '''', '''', ''''
  ),
  (
    ''00000000-0000-0000-0000-000000000000'', v_client3_id, ''authenticated'', ''authenticated'',
    ''client3@teduh.app'', v_pw_hash, NOW(),
    ''{"provider":"email","providers":["email"],"user_role_id":"ROL001"}''::jsonb,
    ''{"username":"client3","full_name":"Dimas Kurniawan","gender":"male","phone":"081234567806","bio":"Menjaga rutinitas refleksi harian dan keseimbangan kerja.","avatar_asset":"assets/images/profilepicture/male_2.jpg"}''::jsonb,
    NOW(), NOW(), '''', '''', '''', ''''
  ),
  (
    ''00000000-0000-0000-0000-000000000000'', v_counselor1_id, ''authenticated'', ''authenticated'',
    ''counselor@teduh.app'', v_pw_hash, NOW(),
    ''{"provider":"email","providers":["email"],"user_role_id":"ROL002"}''::jsonb,
    ''{"username":"counselor","full_name":"Dr. Sarah Wijaya, M.Psi.","gender":"female","phone":"081234567802","bio":"Psikolog klinis dewasa fokus pada stres kerja, kecemasan, dan regulasi emosi.","avatar_asset":"assets/images/profilepicture/female_1.jpg"}''::jsonb,
    NOW(), NOW(), '''', '''', '''', ''''
  ),
  (
    ''00000000-0000-0000-0000-000000000000'', v_counselor2_id, ''authenticated'', ''authenticated'',
    ''counselor2@teduh.app'', v_pw_hash, NOW(),
    ''{"provider":"email","providers":["email"],"user_role_id":"ROL002"}''::jsonb,
    ''{"username":"counselor2","full_name":"Bima Santoso, M.Psi.","gender":"male","phone":"081234567805","bio":"Konselor karir, transisi hidup, dan relasi interpersonal.","avatar_asset":"assets/images/profilepicture/male_1.jpg"}''::jsonb,
    NOW(), NOW(), '''', '''', '''', ''''
  ),
  (
    ''00000000-0000-0000-0000-000000000000'', v_counselor3_id, ''authenticated'', ''authenticated'',
    ''counselor3@teduh.app'', v_pw_hash, NOW(),
    ''{"provider":"email","providers":["email"],"user_role_id":"ROL002"}''::jsonb,
    ''{"username":"counselor3","full_name":"Clara Elson, M.Psi.","gender":"female","phone":"081234567807","bio":"Pendekatan empatik berbasis mindfulness, pemulihan burnout, dan keharmonisan keluarga.","avatar_asset":"assets/images/profilepicture/female_2.jpg"}''::jsonb,
    NOW(), NOW(), '''', '''', '''', ''''
  ),
  (
    ''00000000-0000-0000-0000-000000000000'', v_counselor4_id, ''authenticated'', ''authenticated'',
    ''counselor4@teduh.app'', v_pw_hash, NOW(),
    ''{"provider":"email","providers":["email"],"user_role_id":"ROL002"}''::jsonb,
    ''{"username":"counselor4","full_name":"Kevin Pratama, M.Psi.","gender":"male","phone":"081234567808","bio":"Mendampingi pemulihan kecemasan sosial, kepercayaan diri, dan adaptasi kerja.","avatar_asset":"assets/images/profilepicture/male_2.jpg"}''::jsonb,
    NOW(), NOW(), '''', '''', '''', ''''
  ),
  (
    ''00000000-0000-0000-0000-000000000000'', v_counselor5_id, ''authenticated'', ''authenticated'',
    ''counselor5@teduh.app'', v_pw_hash, NOW(),
    ''{"provider":"email","providers":["email"],"user_role_id":"ROL002"}''::jsonb,
    ''{"username":"counselor5","full_name":"Rina Kusuma, M.Psi.","gender":"female","phone":"081234567809","bio":"Psikolog keluarga dan pasangan dengan pendekatan kognitif perilaku.","avatar_asset":"assets/images/profilepicture/female_1.jpg"}''::jsonb,
    NOW(), NOW(), '''', '''', '''', ''''
  ),
  (
    ''00000000-0000-0000-0000-000000000000'', v_counselor6_id, ''authenticated'', ''authenticated'',
    ''counselor6@teduh.app'', v_pw_hash, NOW(),
    ''{"provider":"email","providers":["email"],"user_role_id":"ROL002"}''::jsonb,
    ''{"username":"counselor6","full_name":"Andi Nugroho, S.Psi.","gender":"male","phone":"081234567810","bio":"Konselor pengembangan diri dan manajemen stres akademik mahasiswa.","avatar_asset":"assets/images/profilepicture/male_1.jpg"}''::jsonb,
    NOW(), NOW(), '''', '''', '''', ''''
  ),
  (
    ''00000000-0000-0000-0000-000000000000'', v_counselor7_id, ''authenticated'', ''authenticated'',
    ''counselor7@teduh.app'', v_pw_hash, NOW(),
    ''{"provider":"email","providers":["email"],"user_role_id":"ROL002"}''::jsonb,
    ''{"username":"counselor7","full_name":"Larasati Putri, S.Psi.","gender":"female","phone":"081234567811","bio":"Pendampingan kebiasaan sehat, pengelolaan emosi, dan keseimbangan hidup.","avatar_asset":"assets/images/profilepicture/female_2.jpg"}''::jsonb,
    NOW(), NOW(), '''', '''', '''', ''''
  ),
  (
    ''00000000-0000-0000-0000-000000000000'', v_admin_id, ''authenticated'', ''authenticated'',
    ''admin@teduh.app'', v_pw_hash, NOW(),
    ''{"provider":"email","providers":["email"],"user_role_id":"ROL003"}''::jsonb,
    ''{"username":"admin","full_name":"Admin Gaya Hidup Teduh","gender":"male","phone":"081234567803","bio":"Pengelola operasional platform Gaya Hidup Teduh.","avatar_asset":"assets/images/profilepicture/male_1.jpg"}''::jsonb,
    NOW(), NOW(), '''', '''', '''', ''''
  );

  INSERT INTO auth.identities (
    id, user_id, identity_data, provider, provider_id, last_sign_in_at, created_at, updated_at
  ) VALUES
    (gen_random_uuid(), v_client1_id, jsonb_build_object(''sub'', v_client1_id::text, ''email'', ''client@teduh.app''), ''email'', v_client1_id::text, NOW(), NOW(), NOW()),
    (gen_random_uuid(), v_client2_id, jsonb_build_object(''sub'', v_client2_id::text, ''email'', ''client2@teduh.app''), ''email'', v_client2_id::text, NOW(), NOW(), NOW()),
    (gen_random_uuid(), v_client3_id, jsonb_build_object(''sub'', v_client3_id::text, ''email'', ''client3@teduh.app''), ''email'', v_client3_id::text, NOW(), NOW(), NOW()),
    (gen_random_uuid(), v_counselor1_id, jsonb_build_object(''sub'', v_counselor1_id::text, ''email'', ''counselor@teduh.app''), ''email'', v_counselor1_id::text, NOW(), NOW(), NOW()),
    (gen_random_uuid(), v_counselor2_id, jsonb_build_object(''sub'', v_counselor2_id::text, ''email'', ''counselor2@teduh.app''), ''email'', v_counselor2_id::text, NOW(), NOW(), NOW()),
    (gen_random_uuid(), v_counselor3_id, jsonb_build_object(''sub'', v_counselor3_id::text, ''email'', ''counselor3@teduh.app''), ''email'', v_counselor3_id::text, NOW(), NOW(), NOW()),
    (gen_random_uuid(), v_counselor4_id, jsonb_build_object(''sub'', v_counselor4_id::text, ''email'', ''counselor4@teduh.app''), ''email'', v_counselor4_id::text, NOW(), NOW(), NOW()),
    (gen_random_uuid(), v_counselor5_id, jsonb_build_object(''sub'', v_counselor5_id::text, ''email'', ''counselor5@teduh.app''), ''email'', v_counselor5_id::text, NOW(), NOW(), NOW()),
    (gen_random_uuid(), v_counselor6_id, jsonb_build_object(''sub'', v_counselor6_id::text, ''email'', ''counselor6@teduh.app''), ''email'', v_counselor6_id::text, NOW(), NOW(), NOW()),
    (gen_random_uuid(), v_counselor7_id, jsonb_build_object(''sub'', v_counselor7_id::text, ''email'', ''counselor7@teduh.app''), ''email'', v_counselor7_id::text, NOW(), NOW(), NOW()),
    (gen_random_uuid(), v_admin_id, jsonb_build_object(''sub'', v_admin_id::text, ''email'', ''admin@teduh.app''), ''email'', v_admin_id::text, NOW(), NOW(), NOW());

  -- ==========================================================================
  -- 6B. COUNSELOR DETAILS, VERIFICATION REQUESTS, REVIEWS & DOCS
  -- - counselor1, counselor2 : verified (centang biru aktif)
  -- - counselor3, counselor4 : pending tanpa grace (belum pernah approved -> demo Setujui/Tolak)
  -- - counselor5             : pending + grace akhir bulan (sebelumnya approved, lalu ajukan ulang bulan ini)
  -- - counselor6             : rejected + catatan penolakan (tanpa centang biru)
  -- - counselor7             : unverified (belum pernah mengajukan verifikasi)
  -- ==========================================================================
  INSERT INTO public.counselor_details (
    user_data_id, profession_title, specialty, default_fee
  ) VALUES
    (v_counselor1_id, ''Psikolog Klinis'', ''Stres Kerja & Regulasi Emosi'', 150000),
    (v_counselor2_id, ''Konselor'', ''Karir & Relasi Interpersonal'', 120000),
    (v_counselor3_id, ''Therapist'', ''Mindfulness & Pemulihan Burnout'', 180000),
    (v_counselor4_id, ''Psikolog Klinis'', ''Kecemasan Sosial & Kepercayaan Diri'', 165000),
    (v_counselor5_id, ''Psikolog Keluarga'', ''Konseling Pasangan & Keluarga'', 175000),
    (v_counselor6_id, ''Konselor Pendidikan'', ''Stres Akademik & Manajemen Waktu'', 110000),
    (v_counselor7_id, ''Konselor'', ''Kebiasaan Sehat & Keseimbangan Hidup'', 125000);

  -- Counselor 1: approved
  INSERT INTO public.verification_requests (counselor_detail_user_data_id, created_at, updated_at)
  VALUES (v_counselor1_id, NOW() - INTERVAL ''20 days'', NOW() - INTERVAL ''20 days'')
  RETURNING id INTO v_req_c1;

  INSERT INTO public.verification_reviews (verification_request_id, admin_user_data_id, decision, note, reviewed_at)
  VALUES (v_req_c1, v_admin_id, ''approved'', ''Dokumen SIPP dan STR valid.'', NOW() - INTERVAL ''19 days'');

  -- Counselor 2: approved
  INSERT INTO public.verification_requests (counselor_detail_user_data_id, created_at, updated_at)
  VALUES (v_counselor2_id, NOW() - INTERVAL ''18 days'', NOW() - INTERVAL ''18 days'')
  RETURNING id INTO v_req_c2;

  INSERT INTO public.verification_reviews (verification_request_id, admin_user_data_id, decision, note, reviewed_at)
  VALUES (v_req_c2, v_admin_id, ''approved'', ''Sertifikasi konselor terverifikasi.'', NOW() - INTERVAL ''17 days'');

  -- Counselor 3: pending (belum pernah approved)
  INSERT INTO public.verification_requests (counselor_detail_user_data_id, created_at, updated_at)
  VALUES (v_counselor3_id, NOW() - INTERVAL ''2 days'', NOW() - INTERVAL ''2 days'')
  RETURNING id INTO v_req_c3;

  -- Counselor 4: pending (belum pernah approved)
  INSERT INTO public.verification_requests (counselor_detail_user_data_id, created_at, updated_at)
  VALUES (v_counselor4_id, NOW() - INTERVAL ''1 day'', NOW() - INTERVAL ''1 day'')
  RETURNING id INTO v_req_c4;

  -- Counselor 5: sebelumnya approved (bulan lalu), lalu mengajukan ulang bulan ini (masa tenggang aktif sampai akhir bulan WIB)
  INSERT INTO public.verification_requests (counselor_detail_user_data_id, created_at, updated_at)
  VALUES (v_counselor5_id, NOW() - INTERVAL ''35 days'', NOW() - INTERVAL ''35 days'')
  RETURNING id INTO v_req_c5_old;

  INSERT INTO public.verification_reviews (verification_request_id, admin_user_data_id, decision, note, reviewed_at)
  VALUES (v_req_c5_old, v_admin_id, ''approved'', ''Verifikasi awal disetujui.'', NOW() - INTERVAL ''34 days'');

  INSERT INTO public.verification_requests (counselor_detail_user_data_id, created_at, updated_at)
  VALUES (v_counselor5_id, NOW(), NOW())
  RETURNING id INTO v_req_c5_new;

  -- Counselor 6: rejected
  INSERT INTO public.verification_requests (counselor_detail_user_data_id, created_at, updated_at)
  VALUES (v_counselor6_id, NOW() - INTERVAL ''5 days'', NOW() - INTERVAL ''5 days'')
  RETURNING id INTO v_req_c6;

  INSERT INTO public.verification_reviews (verification_request_id, admin_user_data_id, decision, note, reviewed_at)
  VALUES (v_req_c6, v_admin_id, ''rejected'', ''Dokumen SIPP kurang terbaca, mohon unggah ulang berkas yang lebih jelas.'', NOW() - INTERVAL ''4 days'');

  -- Dokumen pendukung terikat pada masing-masing verification_request_id
  INSERT INTO public.verification_docs (
    verification_request_id, file_url, file_name, file_type
  ) VALUES
    (
      v_req_c3,
      v_counselor3_id::text || ''/sertifikat_mindfulness_clara.pdf'',
      ''sertifikat_mindfulness_clara.pdf'',
      ''application/pdf''
    ),
    (
      v_req_c4,
      v_counselor4_id::text || ''/sipp_kevin_pratama.pdf'',
      ''sipp_kevin_pratama.pdf'',
      ''application/pdf''
    ),
    (
      v_req_c4,
      v_counselor4_id::text || ''/str_psikolog_kevin.pdf'',
      ''str_psikolog_kevin.pdf'',
      ''application/pdf''
    ),
    (
      v_req_c5_new,
      v_counselor5_id::text || ''/sertifikat_konseling_keluarga_rina.pdf'',
      ''sertifikat_konseling_keluarga_rina.pdf'',
      ''application/pdf''
    ),
    (
      v_req_c6,
      v_counselor6_id::text || ''/sipp_andi_nugroho.pdf'',
      ''sipp_andi_nugroho.pdf'',
      ''application/pdf''
    );

  -- ==========================================================================
  -- 6C. MOOD RECORDS & MOOD DETAILS (TIDAK ADA DATA HARI INI; MAKS. KEMARIN)
  -- Client 1 = Streak 7 hari (H-7..H-1)
  -- Client 2 = Streak 3 hari (H-3..H-1)
  -- Client 3 = Streak 14 hari (H-14..H-1)
  -- ==========================================================================

  -- Client 1: 7 hari berturut-turut berakhir kemarin (18:10 WIB)
  FOR v_i IN 1..7 LOOP
    v_rec_date := v_today_wib - v_i;
    v_ts := ((v_rec_date + TIME ''18:10:00'') AT TIME ZONE ''Asia/Jakarta'');

    INSERT INTO public.mood_records (created_at, user_data_id, recorded_date, ai_summary)
    VALUES (
      v_ts,
      v_client1_id,
      v_rec_date,
      CASE
        WHEN v_i <= 2 THEN ''Keseimbangan emosi membaik, ketenangan terjaga dengan kecemasan rendah.''
        WHEN v_i <= 5 THEN ''Suasana hati cukup stabil di tengah rutinitas harian.''
        ELSE ''Tekanan tugas terasa cukup berat, jeda istirahat sangat disarankan.''
      END
    );

    INSERT INTO public.mood_details (mood_record_created_at, mood_dimension_id, score) VALUES
      (v_ts, ''DIM001'', CASE WHEN v_i <= 2 THEN 4 WHEN v_i <= 5 THEN 3 ELSE 2 END),
      (v_ts, ''DIM002'', CASE WHEN v_i = 1 THEN 5 WHEN v_i <= 4 THEN 4 ELSE 2 END),
      (v_ts, ''DIM003'', CASE WHEN v_i <= 3 THEN 4 ELSE 3 END),
      (v_ts, ''DIM004'', CASE WHEN v_i % 2 = 1 THEN 4 ELSE 3 END),
      (v_ts, ''DIM005'', CASE WHEN v_i <= 2 THEN 2 WHEN v_i <= 5 THEN 3 ELSE 4 END),
      (v_ts, ''DIM006'', CASE WHEN v_i <= 4 THEN 1 ELSE 2 END),
      (v_ts, ''DIM007'', CASE WHEN v_i <= 3 THEN 1 WHEN v_i <= 5 THEN 2 ELSE 3 END);
  END LOOP;

  -- Client 2: 3 hari berturut-turut berakhir kemarin (19:20 WIB)
  FOR v_i IN 1..3 LOOP
    v_rec_date := v_today_wib - v_i;
    v_ts := ((v_rec_date + TIME ''19:20:00'') AT TIME ZONE ''Asia/Jakarta'');

    INSERT INTO public.mood_records (created_at, user_data_id, recorded_date, ai_summary)
    VALUES (
      v_ts,
      v_client2_id,
      v_rec_date,
      CASE
        WHEN v_i = 1 THEN ''Energi dan ketenangan mulai pulih setelah menyelesaikan target kuliah.''
        WHEN v_i = 2 THEN ''Masih ada rasa cemas ringan menjelang tenggat waktu.''
        ELSE ''Mulai membangun kebiasaan check-in harian untuk mengenali emosi.''
      END
    );

    INSERT INTO public.mood_details (mood_record_created_at, mood_dimension_id, score) VALUES
      (v_ts, ''DIM001'', 5 - v_i),
      (v_ts, ''DIM002'', CASE WHEN v_i = 1 THEN 4 ELSE 3 END),
      (v_ts, ''DIM003'', 4 - (v_i - 1)),
      (v_ts, ''DIM004'', CASE WHEN v_i = 1 THEN 4 ELSE 2 END),
      (v_ts, ''DIM005'', 1 + v_i),
      (v_ts, ''DIM006'', CASE WHEN v_i = 3 THEN 3 ELSE 2 END),
      (v_ts, ''DIM007'', CASE WHEN v_i = 1 THEN 1 ELSE 2 END);
  END LOOP;

  -- Client 3: 14 hari berturut-turut berakhir kemarin (20:30 WIB)
  FOR v_i IN 1..14 LOOP
    v_rec_date := v_today_wib - v_i;
    v_ts := ((v_rec_date + TIME ''20:30:00'') AT TIME ZONE ''Asia/Jakarta'');

    INSERT INTO public.mood_records (created_at, user_data_id, recorded_date, ai_summary)
    VALUES (
      v_ts,
      v_client3_id,
      v_rec_date,
      CASE
        WHEN v_i <= 4 THEN ''Konsistensi refleksi 2 minggu menjaga kestabilan emosi dan energi sangat prima.''
        WHEN v_i <= 9 THEN ''Ritme emosi seimbang dengan pengelolaan stres yang terkendali.''
        ELSE ''Fluktuasi ringan akibat kepadatan pekerjaan, namun perlahan membaik.''
      END
    );

    INSERT INTO public.mood_details (mood_record_created_at, mood_dimension_id, score) VALUES
      (v_ts, ''DIM001'', CASE WHEN v_i <= 5 THEN 5 WHEN v_i <= 10 THEN 4 ELSE 3 END),
      (v_ts, ''DIM002'', CASE WHEN v_i <= 6 THEN 4 ELSE 3 END),
      (v_ts, ''DIM003'', CASE WHEN v_i % 3 = 0 THEN 4 ELSE 5 END),
      (v_ts, ''DIM004'', CASE WHEN v_i % 2 = 0 THEN 4 ELSE 3 END),
      (v_ts, ''DIM005'', CASE WHEN v_i <= 7 THEN 1 ELSE 2 END),
      (v_ts, ''DIM006'', CASE WHEN v_i <= 10 THEN 1 ELSE 2 END),
      (v_ts, ''DIM007'', CASE WHEN v_i <= 8 THEN 1 ELSE 2 END);
  END LOOP;

  -- ==========================================================================
  -- 6D. DIARIES & DIARY DETAILS (TIDAK ADA DATA HARI INI; MAKS. KEMARIN)
  -- ==========================================================================
  v_d_c1_1   := ((v_today_wib - 1  + TIME ''20:10:00'') AT TIME ZONE ''Asia/Jakarta'');
  v_d_c1_2   := ((v_today_wib - 3  + TIME ''20:10:00'') AT TIME ZONE ''Asia/Jakarta'');
  v_d_c1_3   := ((v_today_wib - 6  + TIME ''20:10:00'') AT TIME ZONE ''Asia/Jakarta'');
  v_d_c1_4   := ((v_today_wib - 12 + TIME ''20:10:00'') AT TIME ZONE ''Asia/Jakarta'');
  v_d_c1_del := ((v_today_wib - 15 + TIME ''20:10:00'') AT TIME ZONE ''Asia/Jakarta'');

  v_d_c2_1   := ((v_today_wib - 1  + TIME ''21:15:00'') AT TIME ZONE ''Asia/Jakarta'');
  v_d_c2_2   := ((v_today_wib - 4  + TIME ''21:15:00'') AT TIME ZONE ''Asia/Jakarta'');

  v_d_c3_1   := ((v_today_wib - 1  + TIME ''22:20:00'') AT TIME ZONE ''Asia/Jakarta'');
  v_d_c3_2   := ((v_today_wib - 2  + TIME ''22:20:00'') AT TIME ZONE ''Asia/Jakarta'');
  v_d_c3_3   := ((v_today_wib - 5  + TIME ''22:20:00'') AT TIME ZONE ''Asia/Jakarta'');
  v_d_c3_4   := ((v_today_wib - 9  + TIME ''22:20:00'') AT TIME ZONE ''Asia/Jakarta'');
  v_d_c3_5   := ((v_today_wib - 18 + TIME ''22:20:00'') AT TIME ZONE ''Asia/Jakarta'');
  v_d_c3_6   := ((v_today_wib - 35 + TIME ''22:20:00'') AT TIME ZONE ''Asia/Jakarta'');

  -- Client 1 Diaries (4 aktif + 1 soft-deleted)
  INSERT INTO public.diaries (created_at, user_data_id, title, ai_summary, deleted_at) VALUES
    (v_d_c1_1, v_client1_id, ''Sore yang Lebih Tenang'', NULL, NULL),
    (v_d_c1_2, v_client1_id, ''Tekanan Deadline Minggu Ini'', ''Pengguna merasakan kelelahan akibat beban tugas, namun mulai menemukan kelegaan setelah berbagi cerita dengan sahabat.'', NULL),
    (v_d_c1_3, v_client1_id, ''Belajar Mengatur Batas Waktu'', ''Fokus utama berada pada keseimbangan waktu kerja dan istirahat yang lebih disiplin.'', NULL),
    (v_d_c1_4, v_client1_id, ''Awal Bulan Penuh Syukur'', ''Refleksi syukur dan energi positif terasa kuat di seluruh aspek kehidupan.'', NULL),
    (v_d_c1_del, v_client1_id, ''Catatan Draft Lama (Terhapus)'', NULL, ((v_today_wib - 14 + TIME ''09:00:00'') AT TIME ZONE ''Asia/Jakarta''));

  INSERT INTO public.diary_details (diary_created_at, diary_aspect_id, content) VALUES
    (v_d_c1_1, ''ASP001'', ''Bersyukur kemarin bisa menutup hari dengan doa tenang dan hati yang lebih lega.''),
    (v_d_c1_1, ''ASP003'', ''Pikiran jauh lebih jernih setelah mencoba latihan napas 4-7-8 di sore hari.''),
    (v_d_c1_1, ''ASP004'', ''Berhasil berjalan kaki 25 menit dan tidur sebelum pukul 22.30.''),
    (v_d_c1_2, ''ASP001'', ''Belajar berserah saat jadwal terasa padat dan meminta ketenangan hati.''),
    (v_d_c1_2, ''ASP002'', ''Sempat menelepon sahabat di malam hari dan merasa sangat didengarkan.''),
    (v_d_c1_2, ''ASP003'', ''Cukup cemas karena revisi menumpuk sejak awal minggu, namun perlahan reda.''),
    (v_d_c1_2, ''ASP004'', ''Peregangan ringan 15 menit dan minum air hangat membantu tubuh lebih rileks.''),
    (v_d_c1_2, ''ASP005'', ''Berhasil menyusun ulang prioritas pekerjaan menjadi langkah-langkah kecil.''),
    (v_d_c1_3, ''ASP001'', ''Membaca renungan singkat sebelum memulai aktivitas pagi.''),
    (v_d_c1_3, ''ASP002'', ''Makan malam bersama keluarga tanpa membuka ponsel.''),
    (v_d_c1_3, ''ASP003'', ''Mulai berani berkata tidak pada pekerjaan tambahan di luar jam kerja.''),
    (v_d_c1_3, ''ASP004'', ''Mengurangi konsumsi kafein sore hari agar kualitas tidur membaik.''),
    (v_d_c1_3, ''ASP005'', ''Menyelesaikan rancangan presentasi dengan ritme yang lebih teratur.''),
    (v_d_c1_4, ''ASP001'', ''Mengucap syukur atas kesehatan dan kesempatan baru di bulan ini.''),
    (v_d_c1_4, ''ASP002'', ''Mengirim pesan apresiasi kepada rekan tim yang membantu proyek.''),
    (v_d_c1_4, ''ASP003'', ''Merasa hangat dan antusias menjalani minggu baru.''),
    (v_d_c1_4, ''ASP004'', ''Olahraga ringan pagi hari dan menyiapkan bekal sehat.''),
    (v_d_c1_4, ''ASP005'', ''Mencatat ide pengembangan keterampilan untuk kuartal mendatang.''),
    (v_d_c1_del, ''ASP003'', ''Ini adalah catatan draft lama yang sudah dihapus.'');

  -- Client 2 Diaries (2 aktif)
  INSERT INTO public.diaries (created_at, user_data_id, title, ai_summary, deleted_at) VALUES
    (v_d_c2_1, v_client2_id, ''Progres Bimbingan Tugas Akhir'', NULL, NULL),
    (v_d_c2_2, v_client2_id, ''Mencari Ritme Belajar Baru'', ''Pengguna mulai menemukan strategi belajar bertahap untuk mengurangi rasa kewalahan.'', NULL);

  INSERT INTO public.diary_details (diary_created_at, diary_aspect_id, content) VALUES
    (v_d_c2_1, ''ASP002'', ''Diskusi hangat bersama teman satu bimbingan membantu menyegarkan sudut pandang.''),
    (v_d_c2_1, ''ASP005'', ''Berhasil menyelesaikan revisi Bab 3 dan menyusun daftar pengujian aplikasi.''),
    (v_d_c2_2, ''ASP001'', ''Berdoa meminta hikmat dan ketenangan menghadapi masa sidang.''),
    (v_d_c2_2, ''ASP002'', ''Berbagi cerita dengan orang tua tentang progres kuliah minggu ini.''),
    (v_d_c2_2, ''ASP003'', ''Rasa gugup mulai berkurang setelah target harian dipecah lebih kecil.''),
    (v_d_c2_2, ''ASP004'', ''Tidur cukup 7 jam dan menghindari begadang.''),
    (v_d_c2_2, ''ASP005'', ''Mencoba teknik pomodoro 25 menit agar fokus coding lebih konsisten.'');

  -- Client 3 Diaries (6 aktif lintas bulan untuk uji filter arsip)
  INSERT INTO public.diaries (created_at, user_data_id, title, ai_summary, deleted_at) VALUES
    (v_d_c3_1, v_client3_id, ''Refleksi Dua Minggu Konsisten'', ''Stabilitas emosi dan kedisiplinan kebiasaan sehat sangat menonjol.'', NULL),
    (v_d_c3_2, v_client3_id, ''Akhir Pekan Penuh Ketenangan'', ''Waktu berkualitas bersama orang terdekat memberi pemulihan energi yang baik.'', NULL),
    (v_d_c3_3, v_client3_id, ''Menjaga Fokus di Tengah Rapat'', ''Pengguna mampu merespons tekanan rapat dengan sikap lebih tenang.'', NULL),
    (v_d_c3_4, v_client3_id, ''Jeda Kecil di Tengah Rutinitas'', ''Kebiasaan istirahat singkat membantu menjaga kejernihan pikiran.'', NULL),
    (v_d_c3_5, v_client3_id, ''Evaluasi Target Tengah Bulan'', ''Perkembangan positif pada pengelolaan waktu dan tujuan pribadi.'', NULL),
    (v_d_c3_6, v_client3_id, ''Catatan Bulan Lalu: Langkah Awal'', ''Titik awal membangun kebiasaan menulis diary secara rutin.'', NULL);

  INSERT INTO public.diary_details (diary_created_at, diary_aspect_id, content) VALUES
    (v_d_c3_1, ''ASP001'', ''Bersyukur diberi ketekunan menjaga refleksi harian selama dua minggu.''),
    (v_d_c3_1, ''ASP002'', ''Menyiapkan sarapan bersama keluarga dan berbincang santai.''),
    (v_d_c3_1, ''ASP003'', ''Hati terasa damai dan tidak mudah terpancing oleh gangguan kecil.''),
    (v_d_c3_1, ''ASP004'', ''Jogging pagi 30 menit dan menjaga asupan air putih.''),
    (v_d_c3_1, ''ASP005'', ''Menyelesaikan seluruh agenda prioritas sebelum sore.''),
    (v_d_c3_2, ''ASP001'', ''Mengambil waktu hening di pagi hari dengan penuh syukur.''),
    (v_d_c3_2, ''ASP002'', ''Mengunjungi kerabat dan berbagi kabar baik.''),
    (v_d_c3_2, ''ASP003'', ''Perasaan sangat ringan dan terisi kembali.''),
    (v_d_c3_2, ''ASP004'', ''Memasak menu sehat di rumah dan beristirahat cukup.''),
    (v_d_c3_2, ''ASP005'', ''Membaca dua bab buku pengembangan diri.''),
    (v_d_c3_3, ''ASP001'', ''Meminta kesabaran sebelum memulai rangkaian rapat panjang.''),
    (v_d_c3_3, ''ASP002'', ''Memberikan dukungan kepada rekan kerja yang sedang tertekan.''),
    (v_d_c3_3, ''ASP003'', ''Sempat lelah di siang hari namun cepat pulih setelah jeda 10 menit.''),
    (v_d_c3_3, ''ASP004'', ''Peregangan leher dan bahu di sela jam kerja.''),
    (v_d_c3_3, ''ASP005'', ''Menyusun notulen dan tindak lanjut proyek secara rapi.''),
    (v_d_c3_4, ''ASP001'', ''Mengucap syukur atas jawaban doa kecil minggu ini.''),
    (v_d_c3_4, ''ASP002'', ''Bercengkrama hangat dengan sahabat lama.''),
    (v_d_c3_4, ''ASP003'', ''Merasa lebih percaya diri dalam mengambil keputusan.''),
    (v_d_c3_4, ''ASP004'', ''Mengurangi waktu layar sebelum tidur.''),
    (v_d_c3_4, ''ASP005'', ''Melanjutkan proyek sampingan yang sempat tertunda.''),
    (v_d_c3_5, ''ASP001'', ''Menyerahkan kekhawatiran masa depan dalam doa malam.''),
    (v_d_c3_5, ''ASP002'', ''Mendengarkan cerita adik dengan penuh perhatian.''),
    (v_d_c3_5, ''ASP003'', ''Belajar menerima hal-hal yang berada di luar kendali diri.''),
    (v_d_c3_5, ''ASP004'', ''Berjalan santai sore hari di sekitar taman.''),
    (v_d_c3_5, ''ASP005'', ''Meninjau ulang rencana karir enam bulan ke depan.''),
    (v_d_c3_6, ''ASP001'', ''Memulai kebiasaan doa dan syukur tertulis.''),
    (v_d_c3_6, ''ASP002'', ''Menghubungi orang tua untuk menanyakan kabar.''),
    (v_d_c3_6, ''ASP003'', ''Mencatat kecemasan secara jujur agar pikiran lebih lapang.''),
    (v_d_c3_6, ''ASP004'', ''Mulai menata jadwal tidur lebih teratur.''),
    (v_d_c3_6, ''ASP005'', ''Menentukan tiga tujuan utama untuk bulan berikutnya.'');

  -- ==========================================================================
  -- 6E. SCHEDULE TEMPLATES (7 COUNSELOR)
  -- ==========================================================================
  INSERT INTO public.schedule_templates (user_data_id, name, slots_json, deleted_at)
  VALUES (
    v_counselor1_id,
    ''Preset Reguler Harian'',
    ''[{"start":"09:00","end":"10:00"},{"start":"13:00","end":"14:00"},{"start":"16:00","end":"17:00"}]''::jsonb,
    NULL
  ) RETURNING id INTO v_tpl_c1_active;

  INSERT INTO public.schedule_templates (user_data_id, name, slots_json, deleted_at)
  VALUES (
    v_counselor1_id,
    ''Preset Akhir Pekan Lama'',
    ''[{"start":"10:00","end":"11:00"}]''::jsonb,
    NOW() - INTERVAL ''2 days''
  ) RETURNING id INTO v_tpl_c1_deleted;

  INSERT INTO public.schedule_templates (user_data_id, name, slots_json, deleted_at)
  VALUES (
    v_counselor2_id,
    ''Preset Karir & Relasi'',
    ''[{"start":"10:00","end":"11:00"},{"start":"14:00","end":"15:00"},{"start":"16:00","end":"17:00"}]''::jsonb,
    NULL
  ) RETURNING id INTO v_tpl_c2_active;

  INSERT INTO public.schedule_templates (user_data_id, name, slots_json, deleted_at)
  VALUES (
    v_counselor3_id,
    ''Preset Mindfulness & Keluarga'',
    ''[{"start":"10:00","end":"11:00"},{"start":"15:00","end":"16:00"}]''::jsonb,
    NULL
  ) RETURNING id INTO v_tpl_c3_active;

  INSERT INTO public.schedule_templates (user_data_id, name, slots_json, deleted_at)
  VALUES (
    v_counselor4_id,
    ''Preset Reguler Kecemasan Sosial'',
    ''[{"start":"09:00","end":"10:00"},{"start":"14:00","end":"15:00"}]''::jsonb,
    NULL
  ) RETURNING id INTO v_tpl_c4_active;

  INSERT INTO public.schedule_templates (user_data_id, name, slots_json, deleted_at)
  VALUES (
    v_counselor5_id,
    ''Preset Konseling Keluarga'',
    ''[{"start":"11:00","end":"12:00"},{"start":"16:00","end":"17:00"}]''::jsonb,
    NULL
  ) RETURNING id INTO v_tpl_c5_active;

  INSERT INTO public.schedule_templates (user_data_id, name, slots_json, deleted_at)
  VALUES (
    v_counselor6_id,
    ''Preset Akademik Sore'',
    ''[{"start":"15:00","end":"16:00"}]''::jsonb,
    NULL
  ) RETURNING id INTO v_tpl_c6_active;

  INSERT INTO public.schedule_templates (user_data_id, name, slots_json, deleted_at)
  VALUES (
    v_counselor7_id,
    ''Preset Keseimbangan Hidup'',
    ''[{"start":"10:00","end":"11:00"}]''::jsonb,
    NULL
  ) RETURNING id INTO v_tpl_c7_active;

  -- ==========================================================================
  -- 6F. COUNSELING SCHEDULES (Sesi Lampau, Terjadwal, & Slot Available H+2..H+4)
  -- ==========================================================================

  INSERT INTO public.counseling_schedules (schedule_template_id, user_data_id, schedule_date, start_time, end_time, fee, status)
  VALUES (v_tpl_c1_deleted, v_counselor1_id, v_today_wib - 5, ''10:00'', ''11:00'', 150000, ''booked'')
  RETURNING id INTO v_sch_c1_comp_cl1;

  INSERT INTO public.counseling_schedules (schedule_template_id, user_data_id, schedule_date, start_time, end_time, fee, status)
  VALUES (v_tpl_c1_active, v_counselor1_id, v_today_wib - 3, ''13:00'', ''14:00'', 150000, ''booked'')
  RETURNING id INTO v_sch_c1_comp_cl3;

  INSERT INTO public.counseling_schedules (schedule_template_id, user_data_id, schedule_date, start_time, end_time, fee, status)
  VALUES (v_tpl_c1_active, v_counselor1_id, v_today_wib + 2, ''09:00'', ''10:00'', 150000, ''booked'')
  RETURNING id INTO v_sch_c1_sch_cl1;

  INSERT INTO public.counseling_schedules (schedule_template_id, user_data_id, schedule_date, start_time, end_time, fee, status) VALUES
    (v_tpl_c1_active, v_counselor1_id, v_today_wib + 2, ''13:00'', ''14:00'', 150000, ''available''),
    (v_tpl_c1_active, v_counselor1_id, v_today_wib + 2, ''16:00'', ''17:00'', 150000, ''available''),
    (v_tpl_c1_active, v_counselor1_id, v_today_wib + 3, ''09:00'', ''10:00'', 150000, ''available''),
    (v_tpl_c1_active, v_counselor1_id, v_today_wib + 3, ''13:00'', ''14:00'', 150000, ''available''),
    (v_tpl_c1_active, v_counselor1_id, v_today_wib + 3, ''16:00'', ''17:00'', 150000, ''available''),
    (v_tpl_c1_active, v_counselor1_id, v_today_wib + 4, ''09:00'', ''10:00'', 150000, ''available''),
    (v_tpl_c1_active, v_counselor1_id, v_today_wib + 4, ''13:00'', ''14:00'', 150000, ''available''),
    (v_tpl_c1_active, v_counselor1_id, v_today_wib + 4, ''16:00'', ''17:00'', 150000, ''closed'');

  INSERT INTO public.counseling_schedules (schedule_template_id, user_data_id, schedule_date, start_time, end_time, fee, status)
  VALUES (v_tpl_c2_active, v_counselor2_id, v_today_wib - 2, ''10:00'', ''11:00'', 120000, ''booked'')
  RETURNING id INTO v_sch_c2_comp_cl2;

  INSERT INTO public.counseling_schedules (schedule_template_id, user_data_id, schedule_date, start_time, end_time, fee, status)
  VALUES (v_tpl_c2_active, v_counselor2_id, v_today_wib + 2, ''14:00'', ''15:00'', 120000, ''booked'')
  RETURNING id INTO v_sch_c2_sch_cl3;

  INSERT INTO public.counseling_schedules (schedule_template_id, user_data_id, schedule_date, start_time, end_time, fee, status) VALUES
    (v_tpl_c2_active, v_counselor2_id, v_today_wib + 2, ''10:00'', ''11:00'', 120000, ''available''),
    (v_tpl_c2_active, v_counselor2_id, v_today_wib + 2, ''16:00'', ''17:00'', 120000, ''available''),
    (v_tpl_c2_active, v_counselor2_id, v_today_wib + 3, ''10:00'', ''11:00'', 120000, ''available''),
    (v_tpl_c2_active, v_counselor2_id, v_today_wib + 3, ''14:00'', ''15:00'', 120000, ''available''),
    (v_tpl_c2_active, v_counselor2_id, v_today_wib + 4, ''10:00'', ''11:00'', 120000, ''available''),
    (v_tpl_c2_active, v_counselor2_id, v_today_wib + 4, ''14:00'', ''15:00'', 120000, ''available'');

  INSERT INTO public.counseling_schedules (schedule_template_id, user_data_id, schedule_date, start_time, end_time, fee, status)
  VALUES (v_tpl_c3_active, v_counselor3_id, v_today_wib + 2, ''10:00'', ''11:00'', 180000, ''available'')
  RETURNING id INTO v_sch_c3_avail_1;

  INSERT INTO public.counseling_schedules (schedule_template_id, user_data_id, schedule_date, start_time, end_time, fee, status) VALUES
    (v_tpl_c3_active, v_counselor3_id, v_today_wib + 2, ''15:00'', ''16:00'', 180000, ''available''),
    (v_tpl_c3_active, v_counselor3_id, v_today_wib + 3, ''10:00'', ''11:00'', 180000, ''available''),
    (v_tpl_c3_active, v_counselor3_id, v_today_wib + 3, ''15:00'', ''16:00'', 180000, ''available''),
    (v_tpl_c3_active, v_counselor3_id, v_today_wib + 4, ''10:00'', ''11:00'', 180000, ''available'');

  INSERT INTO public.counseling_schedules (schedule_template_id, user_data_id, schedule_date, start_time, end_time, fee, status) VALUES
    (v_tpl_c4_active, v_counselor4_id, v_today_wib + 2, ''09:00'', ''10:00'', 165000, ''available''),
    (v_tpl_c4_active, v_counselor4_id, v_today_wib + 2, ''14:00'', ''15:00'', 165000, ''available''),
    (v_tpl_c4_active, v_counselor4_id, v_today_wib + 3, ''09:00'', ''10:00'', 165000, ''available''),
    (v_tpl_c5_active, v_counselor5_id, v_today_wib + 2, ''11:00'', ''12:00'', 175000, ''available''),
    (v_tpl_c5_active, v_counselor5_id, v_today_wib + 3, ''16:00'', ''17:00'', 175000, ''available''),
    (v_tpl_c6_active, v_counselor6_id, v_today_wib + 2, ''15:00'', ''16:00'', 110000, ''available''),
    (v_tpl_c6_active, v_counselor6_id, v_today_wib + 3, ''15:00'', ''16:00'', 110000, ''available''),
    (v_tpl_c7_active, v_counselor7_id, v_today_wib + 2, ''10:00'', ''11:00'', 125000, ''available''),
    (v_tpl_c7_active, v_counselor7_id, v_today_wib + 3, ''10:00'', ''11:00'', 125000, ''available'');

  -- ==========================================================================
  -- 6G. COUNSELING SESSIONS (Completed, Scheduled & Cancelled — Tanpa Pending)
  -- ==========================================================================

  INSERT INTO public.counseling_sessions (counseling_schedule_id, client_user_data_id, counselor_user_data_id, client_notes, meet_link, status, user_rating, user_review)
  VALUES (
    v_sch_c1_comp_cl1, v_client1_id, v_counselor1_id,
    ''Ingin membahas cara mengelola stres akibat deadline dan pola tidur.'',
    ''https://meet.google.com/teduh-sesi-001'',
    ''completed'', 5, ''Sesi sangat menenangkan, dr. Sarah membantu saya memetakan pemicu stres dengan jelas.''
  ) RETURNING id INTO v_ses_cl1_comp;

  INSERT INTO public.counseling_sessions (counseling_schedule_id, client_user_data_id, counselor_user_data_id, client_notes, meet_link, status)
  VALUES (
    v_sch_c1_sch_cl1, v_client1_id, v_counselor1_id,
    ''Membahas batasan sehat di lingkungan kerja.'',
    ''https://meet.google.com/teduh-sesi-002'',
    ''scheduled''
  ) RETURNING id INTO v_ses_cl1_sched;

  INSERT INTO public.counseling_sessions (counseling_schedule_id, client_user_data_id, counselor_user_data_id, client_notes, meet_link, status, user_rating, user_review)
  VALUES (
    v_sch_c2_comp_cl2, v_client2_id, v_counselor2_id,
    ''Konsultasi perencanaan karir dan mengatasi kecemasan menjelang lulus.'',
    ''https://meet.google.com/teduh-sesi-003'',
    ''completed'', NULL, NULL
  ) RETURNING id INTO v_ses_cl2_comp;

  INSERT INTO public.counseling_sessions (counseling_schedule_id, client_user_data_id, counselor_user_data_id, client_notes, meet_link, status)
  VALUES (
    v_sch_c3_avail_1, v_client2_id, v_counselor3_id,
    ''Jadwal bentrok dengan bimbingan, terpaksa dibatalkan.'',
    NULL,
    ''cancelled''
  ) RETURNING id INTO v_ses_cl2_cancel;

  INSERT INTO public.counseling_sessions (counseling_schedule_id, client_user_data_id, counselor_user_data_id, client_notes, meet_link, status, user_rating, user_review)
  VALUES (
    v_sch_c1_comp_cl3, v_client3_id, v_counselor1_id,
    ''Evaluasi kebiasaan manajemen stres kerja.'',
    ''https://meet.google.com/teduh-sesi-004'',
    ''completed'', 4, ''Penjelasan sangat terstruktur dan mudah diterapkan di keseharian.''
  ) RETURNING id INTO v_ses_cl3_comp;

  INSERT INTO public.counseling_sessions (counseling_schedule_id, client_user_data_id, counselor_user_data_id, client_notes, meet_link, status)
  VALUES (
    v_sch_c2_sch_cl3, v_client3_id, v_counselor2_id,
    ''Diskusi transisi posisi kepemimpinan di kantor.'',
    NULL,
    ''scheduled''
  ) RETURNING id INTO v_ses_cl3_sched;

  -- ==========================================================================
  -- 6H. USER ACHIEVEMENTS & USER VOUCHERS
  -- ==========================================================================
  INSERT INTO public.user_achievements (user_data_id, achievement_id, acquired_at) VALUES
    (v_client1_id, ''ACH001'', NOW() - INTERVAL ''1 day''),
    (v_client3_id, ''ACH001'', NOW() - INTERVAL ''8 days''),
    (v_client3_id, ''ACH002'', NOW() - INTERVAL ''1 day'');

  INSERT INTO public.user_vouchers (user_data_id, voucher_id, is_used, acquired_at)
  VALUES (v_client1_id, ''VCH001'', TRUE, NOW() - INTERVAL ''10 days'') RETURNING id INTO v_uvc_cl1_1;

  INSERT INTO public.user_vouchers (user_data_id, voucher_id, is_used, acquired_at)
  VALUES (v_client1_id, ''VCH002'', FALSE, NOW() - INTERVAL ''4 days'') RETURNING id INTO v_uvc_cl1_2;

  INSERT INTO public.user_vouchers (user_data_id, voucher_id, is_used, acquired_at)
  VALUES (v_client1_id, ''VCH003'', FALSE, NOW() - INTERVAL ''1 day'') RETURNING id INTO v_uvc_cl1_3;

  INSERT INTO public.user_vouchers (user_data_id, voucher_id, is_used, acquired_at, expires_at)
  VALUES (v_client1_id, ''VCH004'', FALSE, NOW() - INTERVAL ''20 days'', NOW() - INTERVAL ''13 days'') RETURNING id INTO v_uvc_cl1_4;

  INSERT INTO public.user_vouchers (user_data_id, voucher_id, is_used, acquired_at)
  VALUES (v_client2_id, ''VCH001'', FALSE, NOW() - INTERVAL ''2 days'') RETURNING id INTO v_uvc_cl2_1;

  INSERT INTO public.user_vouchers (user_data_id, voucher_id, is_used, acquired_at)
  VALUES (v_client3_id, ''VCH001'', TRUE, NOW() - INTERVAL ''15 days'') RETURNING id INTO v_uvc_cl3_1;

  INSERT INTO public.user_vouchers (user_data_id, voucher_id, is_used, acquired_at)
  VALUES (v_client3_id, ''VCH002'', FALSE, NOW() - INTERVAL ''5 days'') RETURNING id INTO v_uvc_cl3_2;

  INSERT INTO public.user_vouchers (user_data_id, voucher_id, is_used, acquired_at)
  VALUES (v_client3_id, ''VCH003'', FALSE, NOW() - INTERVAL ''2 days'') RETURNING id INTO v_uvc_cl3_3;

  -- ==========================================================================
  -- 6I. TRANSACTIONS, TRANSACTION DETAILS & USED VOUCHERS (Tanpa Pending)
  -- ==========================================================================

  INSERT INTO public.transactions (user_data_id, payment_method, discount_amount, total_payment, payment_status, paid_at)
  VALUES (v_client1_id, ''qris'', 25000, 125000, ''paid'', NOW() - INTERVAL ''6 days'')
  RETURNING id INTO v_trx_cl1_paid1;

  INSERT INTO public.transaction_details (transaction_id, counseling_session_id, subtotal_price)
  VALUES (v_trx_cl1_paid1, v_ses_cl1_comp, 150000);

  INSERT INTO public.used_vouchers (transaction_id, user_voucher_id, used_at)
  VALUES (v_trx_cl1_paid1, v_uvc_cl1_1, NOW() - INTERVAL ''6 days'');

  INSERT INTO public.transactions (user_data_id, payment_method, discount_amount, total_payment, payment_status, paid_at)
  VALUES (v_client1_id, ''bca_va'', 0, 150000, ''paid'', NOW() - INTERVAL ''1 day'')
  RETURNING id INTO v_trx_cl1_paid2;

  INSERT INTO public.transaction_details (transaction_id, counseling_session_id, subtotal_price)
  VALUES (v_trx_cl1_paid2, v_ses_cl1_sched, 150000);

  INSERT INTO public.transactions (user_data_id, payment_method, discount_amount, total_payment, payment_status, paid_at)
  VALUES (v_client2_id, ''qris'', 0, 120000, ''paid'', NOW() - INTERVAL ''3 days'')
  RETURNING id INTO v_trx_cl2_paid;

  INSERT INTO public.transaction_details (transaction_id, counseling_session_id, subtotal_price)
  VALUES (v_trx_cl2_paid, v_ses_cl2_comp, 120000);

  INSERT INTO public.transactions (user_data_id, payment_method, discount_amount, total_payment, payment_status, paid_at)
  VALUES (v_client2_id, ''qris'', 0, 180000, ''cancelled'', NULL)
  RETURNING id INTO v_trx_cl2_cancel;

  INSERT INTO public.transaction_details (transaction_id, counseling_session_id, subtotal_price)
  VALUES (v_trx_cl2_cancel, v_ses_cl2_cancel, 180000);

  INSERT INTO public.transactions (user_data_id, payment_method, discount_amount, total_payment, payment_status, paid_at)
  VALUES (v_client3_id, ''bca_va'', 25000, 245000, ''paid'', NOW() - INTERVAL ''4 days'')
  RETURNING id INTO v_trx_cl3_paid;

  INSERT INTO public.transaction_details (transaction_id, counseling_session_id, subtotal_price) VALUES
    (v_trx_cl3_paid, v_ses_cl3_comp, 150000),
    (v_trx_cl3_paid, v_ses_cl3_sched, 120000);

  INSERT INTO public.used_vouchers (transaction_id, user_voucher_id, used_at)
  VALUES (v_trx_cl3_paid, v_uvc_cl3_1, NOW() - INTERVAL ''4 days'');

  -- ==========================================================================
  -- 6J. COUNSELING NOTES
  -- ==========================================================================
  INSERT INTO public.counseling_notes (counseling_session_id, content) VALUES
    (v_ses_cl1_comp, ''Klien menunjukkan respons sangat baik terhadap teknik grounding 5-4-3-2-1. Direkomendasikan konsisten mengisi diary setiap malam sebelum pukul 22.00.''),
    (v_ses_cl2_comp, ''Klien mampu memetakan prioritas persiapan pascakampus secara realistis. Disarankan memecah target mingguan menjadi tugas harian kecil.''),
    (v_ses_cl3_comp, ''Pemahaman emosi sangat matang dan terstruktur. Pola tidur meningkat menjadi 7 jam per malam.''),
    (v_ses_cl3_comp, ''Disarankan mempertahankan rutinitas olahraga pagi dan latihan delegasi pekerjaan di sesi berikutnya.'');

  -- ==========================================================================
  -- 6K. MAIL MESSAGES & MAIL ATTACHMENTS
  -- ==========================================================================
  INSERT INTO public.mail_messages (mail_room_counseling_session_id, sender_user_data_id, content, is_read, created_at)
  VALUES (
    v_ses_cl1_comp, v_client1_id,
    ''Halo Dok, terima kasih untuk sesi kemarin. Saya boleh minta salinan lembar latihan pernapasan yang tadi sempat dibahas?'',
    TRUE, NOW() - INTERVAL ''4 days''
  );

  INSERT INTO public.mail_messages (mail_room_counseling_session_id, sender_user_data_id, content, is_read, created_at)
  VALUES (
    v_ses_cl1_comp, v_counselor1_id,
    ''Halo Nadia, tentu saja. Berikut saya lampirkan panduan latihan pernapasan 4-7-8 dalam format PDF. Silakan dicoba setiap malam ya.'',
    TRUE, NOW() - INTERVAL ''3 days 20 hours''
  ) RETURNING id INTO v_msg_pdf;

  INSERT INTO public.mail_attachments (mail_message_id, file_url, file_name, file_type)
  VALUES (
    v_msg_pdf,
    ''mail-attachments/panduan_pernapasan_478.pdf'',
    ''panduan_pernapasan_478.pdf'',
    ''application/pdf''
  );

  INSERT INTO public.mail_messages (mail_room_counseling_session_id, sender_user_data_id, content, is_read, created_at)
  VALUES (
    v_ses_cl1_sched, v_counselor1_id,
    ''Halo Nadia, sampai bertemu di sesi lanjutan kita. Jika ada topik khusus yang ingin dibahas, boleh kabari lewat Mail ini ya.'',
    FALSE, NOW() - INTERVAL ''18 hours''
  );

  INSERT INTO public.mail_messages (mail_room_counseling_session_id, sender_user_data_id, content, is_read, created_at)
  VALUES (
    v_ses_cl3_sched, v_counselor2_id,
    ''Halo Dimas, terima kasih sudah menjadwalkan sesi. Tautan ruang pertemuan akan saya kirimkan H-1 sebelum sesi dimulai.'',
    FALSE, NOW() - INTERVAL ''12 hours''
  );

  -- ==========================================================================
  -- 6L. NOTIFICATIONS
  -- ==========================================================================
  INSERT INTO public.notifications (user_data_id, title, body, type, reference_id, is_read, deleted_at) VALUES
    (v_client1_id, ''Streak 7 Hari Tercapai!'', ''Keren! Pohon Kehidupanmu sudah konsisten dirawat selama 7 hari berturut-turut.'', ''achievement'', ''ACH002'', FALSE, NULL),
    (v_client1_id, ''Pesan Baru dari Dr. Sarah Wijaya'', ''Halo Nadia, sampai bertemu di sesi lanjutan kita...'', ''mail_message'', v_ses_cl1_sched, FALSE, NULL),
    (v_client1_id, ''Voucher Gratis Sesi Tersedia'', ''Gunakan kode FREESESI untuk mendapatkan gratis 1 sesi konseling.'', ''voucher'', v_uvc_cl1_3, FALSE, NULL),
    (v_client1_id, ''Pembayaran Berhasil'', ''Pembayaran sesi konseling terjadwal telah dikonfirmasi.'', ''transaction'', v_trx_cl1_paid2, TRUE, NULL),
    (v_client1_id, ''Notifikasi Lama (Terhapus)'', ''Contoh notifikasi yang sudah dihapus oleh pengguna.'', ''system'', NULL, TRUE, NOW() - INTERVAL ''2 days''),
    (v_client2_id, ''Pencapaian Baru: Tunas Ketenangan!'', ''Selamat! Streak Pohon Kehidupanmu mencapai 3 hari berturut-turut.'', ''achievement'', ''ACH002'', FALSE, NULL),
    (v_client2_id, ''Beri Ulasan Sesimu'', ''Sesi bersama Bima Santoso, M.Psi. telah selesai. Bagikan pengalamanmu!'', ''session'', v_ses_cl2_comp, FALSE, NULL),
    (v_client3_id, ''Streak 14 Hari: Pohon Rindang!'', ''Luar biasa! Pohon Kehidupanmu kini memasuki Tahap 3: Pohon Rindang.'', ''achievement'', ''ACH002'', FALSE, NULL),
    (v_client3_id, ''Pesan Baru dari Bima Santoso, M.Psi.'', ''Halo Dimas, terima kasih sudah menjadwalkan sesi...'', ''mail_message'', v_ses_cl3_sched, FALSE, NULL),
    (v_counselor1_id, ''Booking Sesi Baru'', ''Nadia Pratama telah menjadwalkan sesi konseling bersama Anda.'', ''session'', v_ses_cl1_sched, FALSE, NULL),
    (v_counselor2_id, ''Booking Sesi Baru'', ''Dimas Kurniawan telah menjadwalkan sesi konseling bersama Anda.'', ''session'', v_ses_cl3_sched, FALSE, NULL),
    (v_counselor6_id, ''Verifikasi Perlu Diperbaiki'', ''Dokumen SIPP kurang terbaca, mohon unggah ulang berkas yang lebih jelas.'', ''verification'', v_req_c6, FALSE, NULL);

  -- ==========================================================================
  -- 6M. USER ACTIVITY LOGS
  -- ==========================================================================
  INSERT INTO public.user_activity_logs (user_data_id, action, description) VALUES
    (v_client1_id, ''CHECKIN_MOOD'', ''Mengisi Pohon Kehidupan harian (Streak ke-7).''),
    (v_client2_id, ''CHECKIN_MOOD'', ''Mengisi Pohon Kehidupan harian (Streak ke-3).''),
    (v_client3_id, ''CHECKIN_MOOD'', ''Mengisi Pohon Kehidupan harian (Streak ke-14).''),
    (v_admin_id, ''VERIFY_COUNSELOR'', ''Memverifikasi akun konselor Dr. Sarah Wijaya, M.Psi. dan Bima Santoso, M.Psi.''),
    (v_admin_id, ''REJECT_COUNSELOR'', ''Menolak verifikasi Andi Nugroho, S.Psi. karena dokumen SIPP kurang terbaca.'');
END;
';