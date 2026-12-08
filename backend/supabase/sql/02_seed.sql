-- ============================================================================
-- 02_SEED.SQL — GAYA HIDUP TEDUH
-- Jalankan setelah 01_schema.sql berhasil dieksekusi
-- ============================================================================

-- 1. Master Roles
INSERT INTO public.user_roles (id, role_name, description) VALUES
  ('ROL001', 'client', 'Pengguna umum yang menggunakan diary, mood tracker, dan layanan konseling.'),
  ('ROL002', 'counselor', 'Psikolog atau konselor terverifikasi yang membuka jadwal dan menangani sesi.'),
  ('ROL003', 'admin', 'Administrator sistem pengelola master data, verifikasi konselor, dan laporan.');

-- 2. Master Diary Aspects
INSERT INTO public.diary_aspects (id, aspect_category, question, description, is_active) VALUES
  ('ASP001', 'Emosi & Pikiran', 'Apa perasaan paling dominan yang kamu rasakan hari ini, dan apa pemicunya?', 'Membantu mengenali pola emosi harian tanpa menghakimi.', TRUE),
  ('ASP002', 'Relasi & Sosial', 'Bagaimana interaksimu dengan orang-orang di sekitarmu hari ini?', 'Mencatat dinamika hubungan dengan keluarga, teman, atau rekan kerja.', TRUE),
  ('ASP003', 'Aktivitas & Energi', 'Hal apa yang paling menguras atau justru mengisi ulang energimu hari ini?', 'Mengidentifikasi aktivitas yang berdampak pada keseimbangan diri.', TRUE),
  ('ASP004', 'Rasa Syukur', 'Sebutkan minimal satu hal kecil yang patut kamu syukuri hari ini.', 'Melatih sudut pandang positif dan kesadaran penuh.', TRUE);

-- 3. Master Mood Dimensions
INSERT INTO public.mood_dimensions (id, dimension, question, is_negative, is_active) VALUES
  ('DIM001', 'Kebahagiaan', 'Seberapa bahagia dan puas kamu menjalani hari ini?', FALSE, TRUE),
  ('DIM002', 'Ketenangan', 'Seberapa tenang dan damai pikiranmu sepanjang hari ini?', FALSE, TRUE),
  ('DIM003', 'Energi', 'Seberapa berenergi tubuh dan mentalmu hari ini?', FALSE, TRUE),
  ('DIM004', 'Kecemasan', 'Seberapa besar rasa cemas atau khawatir yang kamu alami hari ini?', TRUE, TRUE),
  ('DIM005', 'Stres', 'Seberapa tertekan kamu menghadapi tuntutan hari ini?', TRUE, TRUE);

-- 4. Master Vouchers (fixed_amount, percentage + max cap, free_session, inactive/expired)
INSERT INTO public.vouchers (id, code, title, description, discount_type, discount_value, max_discount_amount, is_active, valid_until) VALUES
  ('VCH001', 'TEDUH25K', 'Potongan Rp25.000', 'Potongan langsung Rp25.000 untuk sesi konseling.', 'fixed_amount', 25000, NULL, TRUE, NOW() + INTERVAL '90 days'),
  ('VCH002', 'DISKON20', 'Diskon 20% (Maks. Rp50.000)', 'Potongan 20% dengan batas maksimal Rp50.000 untuk checkout sesi.', 'percentage', 20, 50000, TRUE, NOW() + INTERVAL '90 days'),
  ('VCH003', 'FREESESI', 'Gratis 1 Sesi Konseling', 'Gratis biaya 1 sesi konseling sebagai hadiah pencapaian gamifikasi.', 'free_session', 1, NULL, TRUE, NOW() + INTERVAL '180 days'),
  ('VCH004', 'EXPIRED10', 'Promo Lama Rp10.000', 'Contoh voucher tidak aktif / kadaluarsa untuk pengujian validasi.', 'fixed_amount', 10000, NULL, FALSE, NOW() - INTERVAL '10 days');

-- 5. Master Achievements
INSERT INTO public.achievements (id, name, description, rule_type, rule_value, reward_voucher_id) VALUES
  ('ACH001', 'Langkah Pertama', 'Menulis halaman Me & My Everyday Story pertamamu.', 'diary_count', 1, 'VCH001'),
  ('ACH002', 'Tunas Ketenangan', 'Menjaga konsistensi Pohon Kehidupan selama 3 hari berturut-turut.', 'mood_streak', 3, 'VCH002'),
  ('ACH003', 'Pohon Kehidupan Rimbun', 'Menjaga streak check-in mood harian selama 30 hari berturut-turut.', 'mood_streak', 30, 'VCH003');

-- 6. Dummy Users & Semua Case Transaksional
DO $$
DECLARE
  v_client_id      UUID := '11111111-1111-4111-8111-111111111111';
  v_counselor_id   UUID := '22222222-2222-4222-8222-222222222222';
  v_admin_id       UUID := '33333333-3333-4333-8333-333333333333';
  v_client2_id     UUID := '44444444-4444-4444-8444-444444444444';
  v_counselor2_id  UUID := '55555555-5555-4555-8555-555555555555';
  v_pw_hash        TEXT := extensions.crypt('123456', extensions.gen_salt('bf'));

  v_diary_today    TIMESTAMPTZ := NOW() - INTERVAL '2 hours';
  v_diary_old      TIMESTAMPTZ := NOW() - INTERVAL '2 days';
  v_diary_deleted  TIMESTAMPTZ := NOW() - INTERVAL '4 days';

  v_mood_d1        TIMESTAMPTZ := NOW() - INTERVAL '2 days';
  v_mood_d2        TIMESTAMPTZ := NOW() - INTERVAL '1 day';
  v_mood_d3        TIMESTAMPTZ := NOW() - INTERVAL '1 hour';

  v_tpl_active     VARCHAR(15);
  v_tpl_deleted    VARCHAR(15);

  v_sch_completed  VARCHAR(15);
  v_sch_ongoing    VARCHAR(15);
  v_sch_scheduled  VARCHAR(15);
  v_sch_reserved   VARCHAR(15);
  v_sch_available  VARCHAR(15);
  v_sch_closed     VARCHAR(15);

  v_trx_paid_1     VARCHAR(15);
  v_trx_paid_multi VARCHAR(15);
  v_trx_pending    VARCHAR(15);
  v_trx_cancelled  VARCHAR(15);

  v_ses_completed  VARCHAR(15);
  v_ses_ongoing    VARCHAR(15);
  v_ses_scheduled  VARCHAR(15);
  v_ses_pending    VARCHAR(15);
  v_ses_cancelled  VARCHAR(15);

  v_msg_1          VARCHAR(15);
  v_msg_2          VARCHAR(15);
  v_msg_3          VARCHAR(15);
BEGIN
  -- 6A. Users (auth.users + auth.identities)
  INSERT INTO auth.users (
    instance_id, id, aud, role, email, encrypted_password,
    email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
    created_at, updated_at, confirmation_token, email_change,
    email_change_token_new, recovery_token
  ) VALUES
  (
    '00000000-0000-0000-0000-000000000000', v_client_id, 'authenticated', 'authenticated',
    'client@teduh.app', v_pw_hash, NOW(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"role_id":"ROL001","username":"client","full_name":"Nadia Pratama","gender":"female","phone":"081234567801","bio":"Belajar hidup lebih tenang satu hari pada satu waktu.","avatar_asset":"assets/images/profilepicture/female_1.jpg"}'::jsonb,
    NOW(), NOW(), '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000', v_counselor_id, 'authenticated', 'authenticated',
    'counselor@teduh.app', v_pw_hash, NOW(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"role_id":"ROL002","username":"counselor","full_name":"Dr. Sarah Wijaya, M.Psi.","gender":"female","phone":"081234567802","bio":"Psikolog klinis dewasa fokus pada stres kerja, kecemasan, dan regulasi emosi.","avatar_asset":"assets/images/profilepicture/female_1.jpg"}'::jsonb,
    NOW(), NOW(), '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000', v_admin_id, 'authenticated', 'authenticated',
    'admin@teduh.app', v_pw_hash, NOW(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"role_id":"ROL003","username":"admin","full_name":"Admin Gaya Hidup Teduh","gender":"male","phone":"081234567803","bio":"Pengelola operasional platform Gaya Hidup Teduh.","avatar_asset":"assets/images/profilepicture/male_1.jpg"}'::jsonb,
    NOW(), NOW(), '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000', v_client2_id, 'authenticated', 'authenticated',
    'client2@teduh.app', v_pw_hash, NOW(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"role_id":"ROL001","username":"client2","full_name":"Raka Mahendra","gender":"male","phone":"081234567804","bio":"Mahasiswa tingkat akhir mencari keseimbangan hidup.","avatar_asset":"assets/images/profilepicture/male_1.jpg"}'::jsonb,
    NOW(), NOW(), '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000', v_counselor2_id, 'authenticated', 'authenticated',
    'counselor2@teduh.app', v_pw_hash, NOW(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"role_id":"ROL002","username":"counselor2","full_name":"Bima Santoso, M.Psi.","gender":"male","phone":"081234567805","bio":"Konselor karir dan relasi interpersonal.","avatar_asset":"assets/images/profilepicture/male_1.jpg"}'::jsonb,
    NOW(), NOW(), '', '', '', ''
  );

  INSERT INTO auth.identities (
    id, user_id, identity_data, provider, provider_id, last_sign_in_at, created_at, updated_at
  ) VALUES
    (gen_random_uuid(), v_client_id, jsonb_build_object('sub', v_client_id::text, 'email', 'client@teduh.app'), 'email', v_client_id::text, NOW(), NOW(), NOW()),
    (gen_random_uuid(), v_counselor_id, jsonb_build_object('sub', v_counselor_id::text, 'email', 'counselor@teduh.app'), 'email', v_counselor_id::text, NOW(), NOW(), NOW()),
    (gen_random_uuid(), v_admin_id, jsonb_build_object('sub', v_admin_id::text, 'email', 'admin@teduh.app'), 'email', v_admin_id::text, NOW(), NOW(), NOW()),
    (gen_random_uuid(), v_client2_id, jsonb_build_object('sub', v_client2_id::text, 'email', 'client2@teduh.app'), 'email', v_client2_id::text, NOW(), NOW(), NOW()),
    (gen_random_uuid(), v_counselor2_id, jsonb_build_object('sub', v_counselor2_id::text, 'email', 'counselor2@teduh.app'), 'email', v_counselor2_id::text, NOW(), NOW(), NOW());

  -- 6B. Counselor Details
  INSERT INTO public.counselor_details (counselor_id, profession_title, default_fee, is_verified) VALUES
    (v_counselor_id, 'Psikolog Klinis Dewasa', 150000, TRUE),
    (v_counselor2_id, 'Konselor Karir & Relasi', 120000, FALSE);

  -- 6C. Diaries & Diary Details
  INSERT INTO public.diaries (created_at, user_id, title, ai_summary, deleted_at) VALUES
    (v_diary_today, v_client_id, 'Pagi yang Lebih Tenang', NULL, NULL),
    (v_diary_old, v_client_id, 'Tekanan Deadline Minggu Ini', 'Pengguna merasakan kelelahan akibat beban tugas, namun mulai menemukan kelegaan setelah berbagi cerita dengan teman dekat.', NULL),
    (v_diary_deleted, v_client_id, 'Catatan Draft Lama (Terhapus)', NULL, NOW() - INTERVAL '3 days');

  INSERT INTO public.diary_details (diary_created_at, aspect_id, content) VALUES
    (v_diary_today, 'ASP001', 'Hari ini bangun lebih awal tanpa rasa terburu-buru. Pikiran terasa jauh lebih jernih.'),
    (v_diary_today, 'ASP004', 'Bersyukur bisa menikmati sarapan hangat dan berjalan pagi 15 menit.'),
    (v_diary_old, 'ASP001', 'Cukup cemas karena revisi menumpuk sejak awal minggu.'),
    (v_diary_old, 'ASP002', 'Sempat menelepon sahabat di malam hari dan merasa sangat didengarkan.'),
    (v_diary_old, 'ASP003', 'Kerja maraton tanpa jeda bikin energi cepat habis di sore hari.'),
    (v_diary_deleted, 'ASP001', 'Ini adalah isi catatan yang sudah dihapus pengguna.');

  -- 6D. Mood Records & Mood Details (Streak 3 Hari)
  INSERT INTO public.mood_records (created_at, user_id, recorded_date, ai_summary) VALUES
    (v_mood_d1, v_client_id, CURRENT_DATE - 2, 'Tingkat stres dan kecemasan cukup tinggi, disarankan mengambil jeda istirahat.'),
    (v_mood_d2, v_client_id, CURRENT_DATE - 1, 'Kondisi emosi mulai stabil dengan penurunan kecemasan yang signifikan.'),
    (v_mood_d3, v_client_id, CURRENT_DATE, 'Keseimbangan emosi sangat baik; ketenangan dan energi berada di level optimal.');

  INSERT INTO public.mood_details (record_created_at, dimension_id, score) VALUES
    (v_mood_d1, 'DIM001', 5), (v_mood_d1, 'DIM002', 4), (v_mood_d1, 'DIM003', 4), (v_mood_d1, 'DIM004', 8), (v_mood_d1, 'DIM005', 8),
    (v_mood_d2, 'DIM001', 7), (v_mood_d2, 'DIM002', 6), (v_mood_d2, 'DIM003', 6), (v_mood_d2, 'DIM004', 5), (v_mood_d2, 'DIM005', 5),
    (v_mood_d3, 'DIM001', 8), (v_mood_d3, 'DIM002', 9), (v_mood_d3, 'DIM003', 8), (v_mood_d3, 'DIM004', 3), (v_mood_d3, 'DIM005', 3);

  -- 6E. Schedule Templates
  INSERT INTO public.schedule_templates (counselor_id, name, slots_json, deleted_at)
  VALUES (
    v_counselor_id,
    'Preset Reguler Harian',
    '[{"start":"09:00","end":"10:00"},{"start":"13:00","end":"14:00"},{"start":"16:00","end":"17:00"}]'::jsonb,
    NULL
  ) RETURNING id INTO v_tpl_active;

  INSERT INTO public.schedule_templates (counselor_id, name, slots_json, deleted_at)
  VALUES (
    v_counselor_id,
    'Preset Akhir Pekan Lama',
    '[{"start":"10:00","end":"11:00"}]'::jsonb,
    NOW() - INTERVAL '1 day'
  ) RETURNING id INTO v_tpl_deleted;

  -- 6F. Counseling Schedules
  INSERT INTO public.counseling_schedules (template_id, counselor_id, schedule_date, start_time, end_time, fee, status)
  VALUES (v_tpl_deleted, v_counselor_id, CURRENT_DATE - 3, '10:00', '11:00', 150000, 'booked')
  RETURNING id INTO v_sch_completed;

  INSERT INTO public.counseling_schedules (template_id, counselor_id, schedule_date, start_time, end_time, fee, status)
  VALUES (v_tpl_active, v_counselor_id, CURRENT_DATE, '13:00', '14:00', 150000, 'booked')
  RETURNING id INTO v_sch_ongoing;

  INSERT INTO public.counseling_schedules (template_id, counselor_id, schedule_date, start_time, end_time, fee, status)
  VALUES (v_tpl_active, v_counselor_id, CURRENT_DATE + 1, '09:00', '10:00', 150000, 'booked')
  RETURNING id INTO v_sch_scheduled;

  INSERT INTO public.counseling_schedules (template_id, counselor_id, schedule_date, start_time, end_time, fee, status)
  VALUES (v_tpl_active, v_counselor_id, CURRENT_DATE + 2, '16:00', '17:00', 150000, 'reserved')
  RETURNING id INTO v_sch_reserved;

  INSERT INTO public.counseling_schedules (template_id, counselor_id, schedule_date, start_time, end_time, fee, status)
  VALUES (v_tpl_active, v_counselor_id, CURRENT_DATE + 3, '09:00', '10:00', 150000, 'available')
  RETURNING id INTO v_sch_available;

  INSERT INTO public.counseling_schedules (template_id, counselor_id, schedule_date, start_time, end_time, fee, status)
  VALUES (v_tpl_active, v_counselor_id, CURRENT_DATE + 3, '13:00', '14:00', 150000, 'closed')
  RETURNING id INTO v_sch_closed;

  -- 6G. Transactions & Transaction Details
  INSERT INTO public.transactions (client_id, voucher_id, payment_method, discount_amount, total_payment, payment_status, paid_at)
  VALUES (v_client_id, 'VCH001', 'qris', 25000, 125000, 'paid', NOW() - INTERVAL '4 days')
  RETURNING id INTO v_trx_paid_1;

  INSERT INTO public.transaction_details (transaction_id, schedule_id, subtotal_price)
  VALUES (v_trx_paid_1, v_sch_completed, 150000);

  INSERT INTO public.transactions (client_id, voucher_id, payment_method, discount_amount, total_payment, payment_status, paid_at)
  VALUES (v_client_id, 'VCH002', 'bca_va', 50000, 250000, 'paid', NOW() - INTERVAL '1 day')
  RETURNING id INTO v_trx_paid_multi;

  INSERT INTO public.transaction_details (transaction_id, schedule_id, subtotal_price) VALUES
    (v_trx_paid_multi, v_sch_ongoing, 150000),
    (v_trx_paid_multi, v_sch_scheduled, 150000);

  INSERT INTO public.transactions (client_id, voucher_id, payment_method, discount_amount, total_payment, payment_status, paid_at)
  VALUES (v_client_id, 'VCH003', 'voucher_full', 150000, 0, 'pending', NULL)
  RETURNING id INTO v_trx_pending;

  INSERT INTO public.transaction_details (transaction_id, schedule_id, subtotal_price)
  VALUES (v_trx_pending, v_sch_reserved, 150000);

  INSERT INTO public.transactions (client_id, voucher_id, payment_method, discount_amount, total_payment, payment_status, paid_at)
  VALUES (v_client2_id, NULL, 'gopay', 0, 150000, 'cancelled', NULL)
  RETURNING id INTO v_trx_cancelled;

  INSERT INTO public.transaction_details (transaction_id, schedule_id, subtotal_price)
  VALUES (v_trx_cancelled, v_sch_scheduled, 150000);

  -- 6H. Counseling Sessions (Trigger otomatis buat mail_rooms)
  INSERT INTO public.counseling_sessions (schedule_id, client_id, counselor_id, transaction_id, client_notes, meet_link, status, user_rating, user_review)
  VALUES (
    v_sch_completed, v_client_id, v_counselor_id, v_trx_paid_1,
    'Ingin membahas cara mengelola stres akibat deadline dan pola tidur yang berantakan.',
    'https://meet.google.com/teduh-sesi-001',
    'completed', 5, 'Sesi sangat menenangkan, dr. Sarah membantu saya memetakan pemicu stres dengan jelas.'
  ) RETURNING id INTO v_ses_completed;

  INSERT INTO public.counseling_sessions (schedule_id, client_id, counselor_id, transaction_id, client_notes, meet_link, status)
  VALUES (
    v_sch_ongoing, v_client_id, v_counselor_id, v_trx_paid_multi,
    'Sesi lanjutan evaluasi latihan pernapasan dan journaling mingguan.',
    'https://meet.google.com/teduh-sesi-002',
    'ongoing'
  ) RETURNING id INTO v_ses_ongoing;

  INSERT INTO public.counseling_sessions (schedule_id, client_id, counselor_id, transaction_id, client_notes, meet_link, status)
  VALUES (
    v_sch_scheduled, v_client_id, v_counselor_id, v_trx_paid_multi,
    'Membahas batasan sehat (boundaries) di lingkungan kerja.',
    'https://meet.google.com/teduh-sesi-003',
    'scheduled'
  ) RETURNING id INTO v_ses_scheduled;

  INSERT INTO public.counseling_sessions (schedule_id, client_id, counselor_id, transaction_id, client_notes, meet_link, status)
  VALUES (
    v_sch_reserved, v_client_id, v_counselor_id, v_trx_pending,
    'Persiapan menghadapi presentasi besar bulan depan.',
    NULL,
    'pending_payment'
  ) RETURNING id INTO v_ses_pending;

  INSERT INTO public.counseling_sessions (schedule_id, client_id, counselor_id, transaction_id, client_notes, meet_link, status)
  VALUES (
    v_sch_scheduled, v_client2_id, v_counselor_id, v_trx_cancelled,
    'Jadwal bentrok, terpaksa membatalkan pesanan.',
    NULL,
    'cancelled'
  ) RETURNING id INTO v_ses_cancelled;

  -- 6I. Counseling Notes
  INSERT INTO public.counseling_notes (session_id, content) VALUES
    (v_ses_completed, 'Klien menunjukkan respons sangat baik terhadap teknik grounding 5-4-3-2-1. Direkomendasikan konsisten mengisi diary setiap malam sebelum pukul 22.00.'),
    (v_ses_ongoing, 'Perkembangan positif dibanding sesi pertama. Pola tidur membaik dari 4 jam menjadi 6,5 jam per malam.');

  -- 6J. Mail Messages & Attachments
  INSERT INTO public.mail_messages (room_id, sender_id, parent_message_id, content, is_read, created_at)
  VALUES (
    v_ses_completed, v_client_id, NULL,
    'Halo Dok, terima kasih untuk sesi kemarin. Saya boleh minta salinan lembar latihan pernapasan yang tadi sempat dibahas?',
    TRUE, NOW() - INTERVAL '2 days'
  ) RETURNING id INTO v_msg_1;

  INSERT INTO public.mail_messages (room_id, sender_id, parent_message_id, content, is_read, created_at)
  VALUES (
    v_ses_completed, v_counselor_id, v_msg_1,
    'Halo Nadia, tentu saja. Berikut saya lampirkan panduan latihan pernapasan 4-7-8 dalam format PDF. Silakan dicoba setiap malam ya.',
    TRUE, NOW() - INTERVAL '1 day 20 hours'
  ) RETURNING id INTO v_msg_2;

  INSERT INTO public.mail_attachments (message_id, file_url, file_name, file_type)
  VALUES (
    v_msg_2,
    'mail-attachments/panduan_pernapasan_478.pdf',
    'panduan_pernapasan_478.pdf',
    'application/pdf'
  );

  INSERT INTO public.mail_messages (room_id, sender_id, parent_message_id, content, is_read, created_at)
  VALUES (
    v_ses_completed, v_client_id, v_msg_2,
    'Sudah saya unduh, Dok. Terima kasih banyak atas panduannya!',
    FALSE, NOW() - INTERVAL '1 day 18 hours'
  ) RETURNING id INTO v_msg_3;

  INSERT INTO public.mail_messages (room_id, sender_id, parent_message_id, content, is_read)
  VALUES (
    v_ses_scheduled, v_counselor_id, NULL,
    'Halo Nadia, sampai bertemu besok pukul 09.00 WIB. Jika ada topik tambahan yang ingin disiapkan, boleh kabari lewat ruang pesan ini ya.',
    FALSE
  );

  -- 6K. User Achievements & User Vouchers
  INSERT INTO public.user_achievements (client_id, achievement_id, acquired_at) VALUES
    (v_client_id, 'ACH001', NOW() - INTERVAL '4 days'),
    (v_client_id, 'ACH002', NOW() - INTERVAL '1 hour');

  INSERT INTO public.user_vouchers (client_id, voucher_id, is_used, used_in_transaction_id, acquired_at) VALUES
    (v_client_id, 'VCH001', TRUE, v_trx_paid_1, NOW() - INTERVAL '4 days'),
    (v_client_id, 'VCH002', TRUE, v_trx_paid_multi, NOW() - INTERVAL '2 days'),
    (v_client_id, 'VCH003', FALSE, NULL, NOW() - INTERVAL '1 hour');

  -- 6L. Notifications
  INSERT INTO public.notifications (user_id, title, body, type, reference_id, is_read, deleted_at) VALUES
    (v_client_id, 'Pencapaian Baru: Tunas Ketenangan!', 'Selamat! Streak Pohon Kehidupanmu mencapai 3 hari berturut-turut.', 'achievement', 'ACH002', FALSE, NULL),
    (v_client_id, 'Pesan Baru dari Dr. Sarah Wijaya', 'Halo Nadia, sampai bertemu besok pukul 09.00 WIB...', 'mail_message', v_ses_scheduled, FALSE, NULL),
    (v_client_id, 'Pembayaran Berhasil', 'Pembayaran transaksi sesi konseling telah dikonfirmasi.', 'transaction', v_trx_paid_multi, TRUE, NULL),
    (v_client_id, 'Notifikasi Lama (Terhapus)', 'Contoh notifikasi yang sudah dihapus oleh pengguna.', 'system', NULL, TRUE, NOW() - INTERVAL '1 day'),
    (v_counselor_id, 'Booking Sesi Baru', 'Nadia Pratama telah menjadwalkan sesi konseling untuk besok pukul 09.00 WIB.', 'session', v_ses_scheduled, FALSE, NULL);

  -- 6M. User Activity Logs
  INSERT INTO public.user_activity_logs (user_id, action, description) VALUES
    (v_client_id, 'CREATE_DIARY', 'Menulis halaman diary baru: Pagi yang Lebih Tenang.'),
    (v_client_id, 'CHECKIN_MOOD', 'Mengisi Pohon Kehidupan harian (Streak ke-3).'),
    (v_client_id, 'BOOK_SESSION', 'Melakukan checkout 2 sesi konseling dengan kode voucher DISKON20.'),
    (v_admin_id, 'VERIFY_COUNSELOR', 'Memverifikasi akun konselor Dr. Sarah Wijaya, M.Psi.');
END $$;