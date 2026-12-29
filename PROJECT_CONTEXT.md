# Konteks Proyek: Gaya Hidup Teduh (Flutter + Supabase)

## 1. Arsitektur, Stack & Konvensi Kode

- **Frontend:** Flutter (`supabase_flutter ^2.18.3`, `shared_preferences`, `image_picker ^1.1.2`, `file_picker`), desain minimalis bersih (Warm Ivory `#F4F1EA`, Deep Forest Green `#2C473E`, Sage Green `#9AB08A`, font Poppins).
  - **Scroll Web Desktop:** `TeduhScrollBehavior` di `main.dart` mengaktifkan _drag-to-scroll_ untuk mouse/touch/trackpad dan menonaktifkan efek _stretch overscroll_ secara global (`buildOverscrollIndicator`), tanpa `ScrollConfiguration` lokal yang menimpa perilaku scroll per halaman.
  - **Stabilisasi Web Mobile & Autofill:** `web/index.html` mengunci skala viewport (`maximum-scale=1.0, user-scalable=no, interactive-widget=resizes-content`) serta memaksa `font-size: 16px !important` pada `input, textarea, .flt-text-editing` untuk mencegah _auto-zoom stuck_ di browser mobile (Safari iOS / Chrome Mobile). Form autentikasi (`LoginScreen`, `RegisterScreen`) dibungkus `AutofillGroup` dengan `autofillHints` lengkap lewat `TeduhTextField` dan memanggil `TextInput.finishAutofillContext(shouldSave: true)` saat sukses.
- **Backend:** 100% Supabase-native (Auth, PostgreSQL, Storage, Realtime, dan Edge Functions — tanpa Laravel).
  - Operasi administratif/terintegrasi (`admin_create_user`, `admin_soft_delete_user`, `claim_eligible_monthly_vouchers`, `expire_overdue_pending_transactions`, `send_mail_message_with_attachments`) menggunakan PostgreSQL RPC.
  - Integrasi pihak ketiga yang memerlukan _secret key_ dijalankan lewat **Supabase Edge Functions (Deno/TypeScript)**: `midtrans-payment`, `midtrans-webhook`, dan `ai-summary`.
  - Mobile (APK Android) tidak memerlukan hosting terpisah; versi Flutter Web dideploy ke hosting statis (Vercel/Netlify).
- **Validasi Lapis Ganda:** `FormValidator` di sisi Flutter + constraint/RLS/trigger/RPC di PostgreSQL.
- **Istilah Fitur:** Fitur tulisan harian bernama _Me & My Everyday Story_ dan selalu disebut **diary** (bukan _journal_). Fitur mood tracker bernama _Pohon Kehidupan_.
- **Penamaan File Baru:** Jangan gunakan kata `teduh` pada nama file baru (gunakan nama fungsional/modul langsung atau prefiks generik seperti `app_`, misalnya `app_date_formatter.dart`, `app_clock.dart`, `diary_draft_storage.dart`, `diary_aspect_info_sheet.dart`, `storage_path_helper.dart`, `diary_service.dart`, `ai_summary_service.dart`, `booking_service.dart`, `payment_service.dart`). File lama yang sudah memakai `teduh_` dipertahankan kecuali diminta refactor.
- **Keamanan & Nama File Storage (`StoragePathHelper`):** Seluruh unggahan foto/dokumen ke 4 bucket Supabase Storage (`avatars`, `verification-documents`, `mail-attachments`, `master-assets`) memakai nama file acak kriptografis (`<timestamp_utc_base36>_<32_char_random_hex>.<ext>` dari `Random.secure()`) dengan tetap mempertahankan prefix folder wajib RLS (`<user_id>/`, `<session_id>/`, `mood-dimensions/`, `achievements/`). Nama file asli tetap disimpan di kolom `file_name` database untuk tampilan UI, sehingga bebas bentrok path dan tidak mengekspos nama file asli di URL.
- **Lokalisasi Konten Dinamis:** Label UI statis memakai `AppDictionary`. Data master bawaan (`diary_aspects`, `mood_dimensions`, `achievements`) menggunakan _lookup_ `AppDictionary` dengan _fallback_ otomatis ke teks database agar penambahan data baru via SQL/UI Admin tidak mewajibkan perubahan kode Flutter; `vouchers` langsung membaca teks dari database. Khusus output **AI Summary** (`diaries.ai_summary` & `mood_records.ai_summary`) selalu dibuat dalam **Bahasa Indonesia**.
- **Aset Master Hybrid:** Gambar master bawaan seeder (`mood_dimensions.image_url` & `achievements.icon_url`) tetap memakai aset lokal (`assets/...`) agar instan dan tidak perlu upload ulang saat reset DB, sedangkan gambar baru/editan dari POV Admin otomatis di-crop 1:1 ke PNG `272×272 px` lalu diunggah ke bucket publik `master-assets` (dirender seragam via `MasterAssetImage`).
- **Fitur Blokir Akun:** Ditiadakan secara permanen (tidak ada kolom `is_blocked`, `blocked_at`, `blocked_reason` di database, model, maupun UI); penonaktifan akun oleh Admin menggunakan _soft-delete_ (`user_data.deleted_at` + `auth.users.banned_until`).
- **Integrasi Midtrans (Aktif — Sandbox Core API):** Mendukung **BCA Virtual Account** dan **QRIS v2** dengan batas waktu pembayaran **15 menit** (`transactions.expires_at`), pembaruan status otomatis via `midtrans-webhook` + Realtime `public.transactions`, serta auto-cancel transaksi kedaluwarsa via RPC `expire_overdue_pending_transactions()`. Pengujian sandbox dilakukan via simulator Midtrans (`.../bca/va/index` & `.../v2/qris/index`).
- **Integrasi AI Summary (Aktif — Gemini via Google AI Studio):** Dijalankan non-blocking di _background_ (`ai_summary = 'pending'`) lewat Edge Function `ai-summary` dengan _broadcast stream_ (`AiSummaryService.onSummaryUpdated`) agar UI otomatis ter-update saat selesai. Menggunakan strategi **timeout 5 detik** pada model utama (`GEMINI_MODEL=gemini-4-hydrogen`, `thinkingLevel: "low"`) yang otomatis berpindah ke model lebih ringan (`GEMINI_FALLBACK_MODELS=gemini-3.5-flash-lite`, `thinkingLevel: "minimal"` → `budget0` → `none`) bila lambat atau _high demand_.
- **Modul Testing & Demo Tanggal (`AppClock` + `DemoClockOverlay`):** Pengontrol _offset_ waktu (`ChangeNotifier`) khusus untuk simulasi **Diary & Mood (perkembangan Pohon Kehidupan)** dengan 1 saklar tunggal `AppClock.isActive` di `lib/core/utils/app_clock.dart` (ubah ke `false` saat rilis agar tombol _floating_ hilang dan seluruh panggilan otomatis kembali ke `DateTime.now()` nyata). Dipasang sekali di `main.dart` dalam `_PhoneFrame` sebagai tombol _floating draggable_ di pojok kanan bawah di atas navigation bar, dilengkapi sinkronisasi server opsional lewat schema terpisah `demo` (`07_demo_clock.sql`). Waktu pembayaran Midtrans (15 menit), token Auth, dan batas timeout `'pending'` AI Summary tetap menggunakan waktu nyata.

## 2. Struktur Folder (`frontend/` & `backend/supabase/`)

```text
backend/supabase/
├── functions/
│   ├── ai-summary/          # index.ts (Gemini AI Summary untuk Diary & Mood, RAG-ready)
│   ├── midtrans-payment/    # index.ts (Core API charge BCA VA & QRIS v2, cek status, cancel)
│   └── midtrans-webhook/    # index.ts (Verifikasi signature Midtrans & update status DB)
└── sql/                     # 00_reset_data.sql .. 06_gamification_triggers.sql, 07_demo_clock.sql

frontend/
├── web/
│   └── index.html           # Viewport anti auto-zoom & CSS input 16px untuk Flutter Web
└── lib/
    ├── main.dart
    ├── core/
    │   ├── config/          # supabase_config
    │   ├── l10n/            # app_date_formatter, app_dictionary, app_i18n, locale_controller
    │   ├── navigation/      # app_navigator
    │   ├── theme/           # app_colors, app_text_theme, app_theme
    │   └── utils/           # app_clock, diary_draft_storage, diary_icon_registry,
    │                        # form_validator, storage_path_helper
    ├── models/
    │   ├── admin/           # admin_models
    │   ├── common/          # app_notification, app_settings, payment_instruction, payment_method_type
    │   ├── counseling/      # booking_slot_item, counseling_booking, counseling_schedule,
    │   │                    # counseling_session_status, counselor_detail, counselor_note,
    │   │                    # counselor_review, counselor_schedule_template, verification_doc
    │   ├── diary/           # diary, diary_aspect, diary_detail
    │   ├── mail/            # mail_message
    │   ├── mood/            # mood_detail, mood_dimension, mood_level, mood_record
    │   └── user/            # achievement, role_model, user_gender, user_model, user_profile, voucher
    ├── screens/
    │   ├── admin/           # admin_master_account_screen, admin_master_data_screen,
    │   │   │                # admin_transactions_screen, admin_user_detail_screen,
    │   │   │                # admin_user_form_screen, admin_users_screen
    │   │   └── widgets/     # admin_shared_widgets
    │   ├── auth/            # auth_gate_screen, login_screen, register_screen
    │   ├── booking/         # counselor_list_screen, counselor_profile_screen
    │   │   └── widgets/     # booking_calendar_card, counselor_card
    │   ├── counseling/
    │   │   ├── client/      # counseling_screen, counselor_notes_screen, session_detail_screen
    │   │   │   └── widgets/ # counseling_session_card, counseling_status_pill, pending_cart_card
    │   │   ├── counselor/   # counselor_client_detail_screen, counselor_sessions_screen
    │   │   │   └── widgets/ # client_diary_preview_card, client_mood_detail_sheet,
    │   │   │                # client_mood_preview_card, client_mood_section, client_notes_tab,
    │   │   │                # client_session_summary_card, counselor_session_card
    │   │   └── widgets/
    │   ├── diary/           # diary_detail_screen
    │   │   ├── client/      # diary_archive_screen, diary_screen
    │   │   └── widgets/     # diary_aspect_info_sheet, diary_aspect_section, diary_item_section
    │   ├── home/
    │   │   ├── admin/       # admin_dashboard_screen
    │   │   ├── client/      # home_screen, notification_screen
    │   │   │   └── widgets/ # animated_life_tree, diary_ai_summary_section,
    │   │   │                # home_counseling_strip, home_diary_form_section,
    │   │   │                # home_hero_section, home_mood_checkin_section, notification_card
    │   │   ├── counselor/   # counselor_dashboard_screen
    │   │   └── widgets/
    │   ├── mailbox/         # mail_screen
    │   │   └── widgets/     # counselor_session_header, mail_composer_bar, receiver_bubble, sender_bubble
    │   ├── mood/
    │   │   ├── client/      # mood_history_screen
    │   │   │   └── widgets/ # mood_analysis_card, mood_emotion_breakdown_card,
    │   │   │                # mood_level_indicator, mood_score_slider, mood_streak_card
    │   │   └── widgets/
    │   ├── payment/
    │   │   └── client/      # checkout_screen, payment_gateway_screen
    │   │       └── widgets/ # checkout_counselor_card, checkout_empty_state, checkout_message_dialog,
    │   │                    # checkout_payment_details_card, checkout_payment_method_card,
    │   │                    # checkout_voucher_section
    │   ├── profile/         # about_teduh_screen, change_password_screen, edit_profile_screen
    │   │   ├── client/      # profile_screen, settings_screen, voucher_list_screen
    │   │   │   └── widgets/ # profile_header_card, voucher_ticket_card, wellness_journey_card
    │   │   ├── counselor/   # counselor_account_screen, counselor_settings_screen
    │   │   │   └── widgets/ # counselor_account_hero_backdrop, counselor_identity_section,
    │   │   │                # counselor_reviews_sheet
    │   │   └── widgets/     # avatar_preset_selector, profile_menu_card, verification_docs_picker_section
    │   └── schedule/
    │       └── counselor/   # counselor_schedule_screen, create_schedule_preset_screen
    │           └── widgets/ # saved_preset_picker_card, saved_presets_sheet,
    │                        # schedule_overlap_dialog, schedule_slot_detail_sheet,
    │                        # schedule_week_grid, weekly_availability_card
    ├── services/
    │   ├── achievement_service.dart
    │   ├── admin_service.dart
    │   ├── ai_summary_service.dart
    │   ├── auth_service.dart
    │   ├── booking_service.dart
    │   ├── counseling_service.dart
    │   ├── diary_analysis_service.dart
    │   ├── diary_service.dart
    │   ├── mailbox_service.dart
    │   ├── mood_analysis_service.dart
    │   ├── mood_service.dart
    │   ├── notification_service.dart
    │   ├── payment_service.dart
    │   ├── profile_service.dart
    │   └── voucher_service.dart
    └── widgets/
        ├── cards/           # action_card, allow_image, card_tile, default_card
        ├── common/
        ├── dialogs/         # demo_clock_overlay, loading_screen, square_image_crop_dialog,
        │                    # teduh_confirm_dialog, teduh_input_dialog, teduh_loading_overlay
        ├── display/         # editorial_highlight, master_asset_image, pill, profile_avatar,
        │                    # teduh_logo, week_calendar_strip
        ├── inputs/          # gender_radio_group, language_switcher_chip, password_strength_checklist,
        │                    # search_filter_bar, star_rating_selector, teduh_phone_field,
        │                    # teduh_review_text_field, teduh_text_field
        ├── layout/          # teduh_bottom_action_bar, teduh_page_header, teduh_scaffold, teduh_scroll_header
        ├── navigation/      # admin_bottom_nav, bottom_navigation_bar, counselor_bottom_nav
        └── sections/        # default_hero_section, default_section, default_surface_sheet
```

## 3. Konvensi Database, Storage, Edge Functions & Realtime (30 Tabel Public + `auth.users` = 31 Tabel)

- **Urutan Eksekusi SQL Reset:** `00_reset_data.sql` -> `01_schema.sql` -> `02_seed.sql` -> `03_rls_policies.sql` -> `04_storage_buckets.sql` -> `05_notification_triggers.sql` -> `06_gamification_triggers.sql` -> `07_demo_clock.sql` _(opsional untuk mode demo tanggal)_. (`00_reset_data.sql` membersihkan seluruh policy `storage.objects`, `counselor_ratings_view`, `counselor_verification_status_view`, serta seluruh tabel/trigger/function termasuk `verification_requests`, `verification_reviews`, `prevent_duplicate_pending_verification_request()`, dan `send_mail_message_with_attachments` terlebih dahulu agar bebas error dependensi `2BP01`.)
- **Zero Nullable FK:** Tidak boleh ada kolom Foreign Key yang `NULL`. Relasi opsional atau M:N wajib dipisah ke tabel perantara (`achievement_rewards`, `used_vouchers`, `transaction_details`, `verification_reviews`), sedangkan relasi 1:N (`verification_requests`, `verification_docs`) memakai _surrogate primary key_ sendiri (`REQ...`, `DOC...`).
- **Tabel Pengguna & Penamaan FK:** Tabel profil pengguna bernama `public.user_data` (tanpa kolom blokir). Konvensi FK `<nama_tabel_tunggal>_<PK>` menggunakan `user_data_id` (contoh: `user_role_id`, `user_data_id`, `diary_aspect_id`, `counseling_session_id`, `mail_room_counseling_session_id`, `verification_request_id`). Jika FK menunjuk `user_data` dengan peran spesifik, beri prefiks peran (`client_user_data_id`, `counselor_user_data_id`, `sender_user_data_id`, `admin_user_data_id`).
- **Tipe Data & Kolom Khusus:**
  - `user_data.avatar_asset` = `VARCHAR(255)`; `user_data.bio` = `VARCHAR(255)`; `diary_aspects.description`, `diary_details.content`, `counseling_notes.content`, `mail_messages.content` = `VARCHAR(1000)`; `TEXT` hanya untuk `ai_summary` (menerima `NULL`, `'pending'`, atau teks ringkasan AI).
  - `diary_aspects.icon_name` (`VARCHAR(50) NOT NULL DEFAULT 'edit_note'`) dipetakan lewat `DiaryIconRegistry` agar aman untuk _icon tree-shaking_.
  - `mood_dimensions.image_url` (`VARCHAR(255)`) dan `achievements.icon_url` (`VARCHAR(255)`) mendukung path lokal (`assets/...`) maupun URL publik dari bucket `master-assets`.
  - `vouchers` menggunakan `validity_days INT NULL` dan `distribution_rules JSONB NOT NULL DEFAULT '{"type": "manual"}'::jsonb` (`manual`, `new_client`, `monthly_all`, `monthly_streak`).
  - `user_vouchers` memiliki `expires_at TIMESTAMPTZ NULL` yang otomatis dihitung oleh trigger `trg_user_vouchers_set_expiry` (`acquired_at + validity_days`).
  - `transactions` dilengkapi kolom `expires_at TIMESTAMPTZ NULL` (batas 15 menit pembayaran) dan `payment_metadata JSONB NULL` (menyimpan nomor VA, URL QRIS v2, dan respon Midtrans).
- **Normalisasi Verifikasi Konselor (Opsi A — 4 Tabel + 2 View):**
  - `counselor_details`: murni menyimpan detail konselor (`user_data_id`, `profession_title`, `specialty`, `default_fee`, `created_at`, `updated_at`) tanpa kolom status/grace/note.
  - `verification_requests`: (`id` `VARCHAR(15)` PK prefix `REQ`, `counselor_detail_user_data_id` FK `NOT NULL`, `created_at`, `updated_at`). Trigger `trg_prevent_duplicate_pending_verification` menjamin maksimal 1 pengajuan _pending_ (belum direview) per konselor pada satu waktu; selama belum ada baris di `verification_reviews`, konselor tetap memakai request yang sama saat mengedit profesi/spesialisasi atau menambah/menghapus dokumen.
  - `verification_reviews`: _weak entity_ `1:0..1` dari `verification_requests` (`verification_request_id` PK+FK `NOT NULL`, `admin_user_data_id` FK `NOT NULL` ke `user_data`, `decision` CHECK `'approved'`/`'rejected'`, `note` `VARCHAR(255)` `NULL`, `reviewed_at`). Baru dibuat saat Admin memberi keputusan sehingga `admin_user_data_id` selalu `NOT NULL` dan audit trail peninjau tercatat permanen.
  - `verification_docs`: `1:N` dari `verification_requests` (`id` `VARCHAR(15)` PK prefix `DOC`, `verification_request_id` `VARCHAR(15)` FK `NOT NULL`, `file_url`, `file_name`, `file_type`, `created_at`).
  - **Perhitungan Otomatis di Server (`counselor_verification_status_view` & `counselor_ratings_view`):**
    - `verification_status`: `'unverified'`, `'pending'`, `'verified'`, atau `'rejected'`.
    - `verified_grace_until`: akhir bulan WIB (`23:59:59 WIB`) dari `verification_requests.created_at` bila request terbaru masih `pending` **dan** review sebelumnya `'approved'`. Begitu masuk bulan baru tanpa approval, `is_verified` otomatis `FALSE`; bila di-approve di tengah bulan, `is_verified` langsung `TRUE`.
    - `counselor_verification_status_view` (`security_invoker = true`) untuk `ProfileService` & `AdminService`; `counselor_ratings_view` untuk publik (`BookingService` & `CounselingService`).
- **Schema Demo Terisolasi (`07_demo_clock.sql`):**
  - Menambah tabel 1 baris `demo.runtime_clock` di schema `demo` (tidak menambah tabel `public` sehingga ERD 30 tabel tetap utuh), fungsi `public.app_now()`, serta RPC `get_app_clock_offset()` & `set_app_clock_offset(BIGINT)`.
  - Menyinkronkan 3 titik server ke `public.app_now()`: `counselor_verification_status_view`, `counselor_ratings_view`, dan `claim_eligible_monthly_vouchers()`.
- **Master Data & Seeder (`02_seed.sql`):**
  - 5 aspek diary (`ASP001`–`ASP005`, dilengkapi `icon_name`), 7 dimensi mood (`DIM001`–`DIM007`, skala Likert `1–5`, dilengkapi `image_url`), 6 lencana (`ACH001`–`ACH006`), dan 5 voucher (`VCH001`–`VCH005`, termasuk `DISKON20` bertipe `monthly_streak` dan `WELCOME15` bertipe `new_client`).
  - 3 Client (`client` streak 7 hari, `client2` streak 3 hari, `client3` streak 14 hari), 7 Counselor mencakup semua fase verifikasi via `verification_requests` & `verification_reviews` (`counselor` & `counselor2` = `approved`; `counselor3` & `counselor4` = `pending` tanpa grace; `counselor5` = `approved` bulan lalu + `pending` bulan ini sehingga grace aktif; `counselor6` = `rejected` dengan catatan; `counselor7` = `unverified` — seluruhnya memiliki slot `available` H+2..H+4), serta 1 Admin (`admin`), seluruh password `123456`.
  - Seluruh data mood & diary paling baru adalah **kemarin (WIB)** tanpa data hari ini.
  - **Tanpa seeder `pending_payment` / transaksi `pending`:** Semua slot yang sebelumnya `reserved` kini `available` agar pengujian pembayaran tertunda selalu terhubung langsung ke Midtrans Sandbox saat booking baru.
- **Role Security, Distribusi Voucher, Transaksi, Mailbox & Pengaman Akun (`01_schema.sql`, `03_rls_policies.sql`, `auth_service.dart`):**
  - `user_role_id` pada trigger `handle_new_auth_user()` hanya dibaca dari `raw_app_meta_data` (registrasi publik otomatis `ROL001`) dan otomatis membagikan seluruh voucher aktif bertipe `new_client` ke Client baru.
  - RPC `claim_eligible_monthly_vouchers()` menghitung streak aktif WIB dan membagikan voucher bulanan (`monthly_all` / `monthly_streak`) maksimal 1x/bulan per voucher.
  - RPC `expire_overdue_pending_transactions()` otomatis membatalkan transaksi `pending` yang melewati `expires_at` (15 menit), mengembalikan slot `reserved` → `available`, mengubah sesi `pending_payment` → `cancelled`, dan mengembalikan voucher terpakai (`is_used = FALSE`).
  - RPC `send_mail_message_with_attachments(p_session_id, p_content, p_attachments)` (`SECURITY INVOKER`, mengikuti RLS) menyisipkan `mail_rooms`, `mail_messages`, dan `mail_attachments` dalam **1 transaksi atomik** agar event Realtime tidak mendahului insert lampiran.
  - Trigger `trg_protect_user_data_cols` mencegah user non-admin mengubah `user_role_id`, `user_code`, atau `deleted_at` miliknya sendiri.
  - RPC `admin_create_user(...)` & `admin_soft_delete_user(UUID)` terproteksi `public.is_admin()`.
- **RLS Aktif (`03_rls_policies.sql` — 30 dari 30 tabel public):**
  - Termasuk helper `public.is_admin()`, policy `verification_requests`, `verification_reviews`, `verification_docs`, `schedule_templates` + RPC `insert_counseling_schedules_batch`, `used_vouchers_delete_own`, serta policy Admin (`ROL003`): manajemen user, transaksi _read-only_, activity logs, `diary_aspects` & `mood_dimensions` full CRUD, dan `vouchers` khusus `UPDATE` (toggle `is_active`); `achievements` & `achievement_rewards` dikelola langsung dari backend/developer. Admin tetap tidak memiliki akses ke konten privat diary & pesan mail.
- **Supabase Edge Functions & Secrets:**
  - `midtrans-payment` & `midtrans-webhook`: Menggunakan `MIDTRANS_SERVER_KEY` (Sandbox).
  - `ai-summary`: Menggunakan `GEMINI_API_KEY`, `GEMINI_MODEL` (`gemini-4-hydrogen`), `GEMINI_FALLBACK_MODELS` (`gemini-3.5-flash-lite`), dan opsional `GEMINI_PRIMARY_TIMEOUT_MS` (default `5000`). Menulis hasil via _service role_ setelah memverifikasi JWT `userClient.auth.getUser()`, serta membersihkan `'pending'` ke `null` jika seluruh model gagal.
- **Supabase Storage (`04_storage_buckets.sql`, idempotent):**
  - Bucket `avatars` (publik, maks 2 MB), `mail-attachments` (privat, maks 5 MB), `verification-documents` (privat, maks 5 MB), dan `master-assets` (publik, maks 2 MB).
- **Realtime & Trigger Notifikasi & Gamifikasi (`01_schema.sql`, `05_notification_triggers.sql`, `06_gamification_triggers.sql`):**
  - Publikasi `supabase_realtime` aktif di `public.mail_messages`, `public.notifications`, dan `public.transactions` (`REPLICA IDENTITY FULL`).
  - 7 trigger notifikasi (`05` — termasuk Trigger #7 `trg_notify_counselor_verification` pada `AFTER INSERT ON public.verification_reviews`) dan 3 trigger gamifikasi/log aktivitas (`06`) berjalan otomatis di PostgreSQL.
- **SQL Script:** Hindari delimiter `$$` (pakai single-quote escaping agar aman di semua SQL Editor).

## 4. Aturan Lokalisasi (ID & EN)

- Default: `AppLanguageMode.system` (`en` jika bahasa HP Inggris, selain itu fallback ke `id`). Disimpan lokal via `SharedPreferences` & sinkron ke `user_settings.settings['language']`.
- Menggunakan `lib/core/l10n/` (`AppDictionary` dengan key pendek Bahasa Indonesia `<modul>_<label>`, `AppI18n.t`, `context.tr`, `LocaleController`, dan `AppDateFormatter`).
- Nama hari & bulan terpusat di `AppDateFormatter` (tidak diduplikasi di `AppDictionary`).
- Data master: kategori `diary_aspects` tetap Bahasa Inggris, nama `mood_dimensions` tetap Bahasa Indonesia; `question` & `description` sudah terjemahan lengkap di `AppDictionary` dengan fallback otomatis ke teks database.

## 5. Arsitektur UX Sisi Client (Final)

- **Autentikasi (`LoginScreen`, `RegisterScreen`, `TeduhTextField`):** Form dibungkus `AutofillGroup` dengan `autofillHints` (`username`/`email` + `password` / `newUsername` + `newPassword`), `FocusNode` stabil, `TextInputAction` berurutan (`next` → `done`), `TextInput.finishAutofillContext(shouldSave: true)` saat sukses, dan counter karakter di `RegisterScreen` memakai `ValueListenableBuilder` (bebas rebuild global per ketikan).
- **Home Screen:** Query paralel (`.wait`), _skeleton placeholder_ Zona 2, cache avatar di `AppNavigator`, inline mood check-in (ilustrasi via `MasterAssetImage`, tombol Sebelumnya & Lanjut/Simpan seimbang 50:50 radius 18) sebelum check-in hari ini. Pasca check-in, `HomeHeroSection` menampilkan judul tahap pohon, ringkasan singkat suasana hati, ilustrasi Pohon Kehidupan terpusat berukuran lebih besar (`height: 196`, `bottom: -24`) dengan akar tertutup lembar Warm Ivory, serta tombol **"Lihat Detail Mood"** (`home_lihat_detail_mood`) di paling bawah (tanpa strip 7 hari, pill streak, dan progress bar). Dilengkapi `DiaryAiSummarySection` + `HomeDiaryFormSection` (_auto-refresh_ via `AiSummaryService.onSummaryUpdated`), lonceng notifikasi Realtime, serta _auto-refresh_ reaktif terhadap `AppClock`. _(Widget `HomeCounselingStrip` tetap tersedia di folder widget, saat ini dinonaktifkan/dikomentari pada `HomeScreen`.)_
- **AI Summary & Pengisian Inline Diary (`DiaryAiSummarySection`, `HomeDiaryFormSection`, `DiaryAspectInfoSheet`, `DiaryDraftStorage`, `DiaryScreen`, `DiaryDetailScreen`, `SupabaseDiaryService`):**
  - **3 State di Beranda:**
    - _State 1 (belum ada diary hari ini):_ tanpa header _Me & My Everyday Story_; langsung menampilkan judul aspek + ikon info `(i)` + panah kiri/kanan terpusat (`< Aspect >`), teks pertanyaan reflektif, input judul 1 baris, area refleksi (placeholder singkat), dan tombol **Save Story** (tanpa tautan ke tab Diary).
    - _State 2 (sudah ada diary, < 2 aspek terisi):_ tanpa header _Me & My Everyday Story_; langsung menampilkan form _inline_ aspek tersisa (tanpa input judul) beserta catatan singkat minimal 2 aspek.
    - _State 3 (≥ 2 aspek terisi):_ menampilkan header **Me & My Everyday Story** + **Ringkasan AI** (atau status `'pending'`) secara polos dengan warna teks body normal (tanpa `EditorialHighlight` bar). Jika masih ada aspek kosong, tampil kotak peringatan _diary belum lengkap_ + tombol **Lengkapi Diary** menuju tab Diary; jika seluruh aspek sudah lengkap, tidak ada peringatan dan tidak ada tombol.
  - **Panduan Aspek (`DiaryAspectInfoSheet`):** Panduan panjang (_"Bagian ini tentang: ..."_) dipindahkan dari `hintText` ke tombol ikon informasi `(i)` yang membuka _bottom sheet_ panduan lengkap — dipakai bersama pada `HomeDiaryFormSection` (Beranda) dan `DiaryAspectSection` (tab Diary).
  - **Auto-Save Draf Lokal (`DiaryDraftStorage`):** Ketikan di Beranda maupun tab Diary otomatis tersimpan ke `SharedPreferences` (per `userId` & `AppClock.today()`) saat mengetik, berpindah panah aspek, atau berpindah tab, tanpa menulis ke database maupun memicu AI Summary sebelum tombol **Simpan** ditekan. Draf otomatis dibersihkan setelah berhasil disimpan.
  - **Guard Minimal Karakter (`DiaryService.minCharsPerAspect = 20`):** Validasi _live_ (border merah + indikator sisa karakter) dan saat tombol Simpan ditekan pada `HomeDiaryFormSection` maupun `DiaryAspectSection`, mencegah penyimpanan aspek yang terisi kurang dari 20 karakter.
  - **Pemicu AI Summary:** Dijalankan di _background_ saat tombol **Simpan** ditekan **hanya jika ≥ 2 aspek terisi** (`DiaryService.minAspectsForAiSummary = 2`); jika baru 0–1 aspek terisi, `ai_summary` dikosongkan (`null`). Selama `'pending'` (batas aman 3 menit), UI menampilkan indikator **"Ringkasan AI sedang dibuat..."** lalu otomatis berganti ke ringkasan 1 paragraf Bahasa Indonesia begitu selesai.
- **AI Summary Mood Tracker (`MoodAnalysisCard`, `SupabaseMoodService`, `RuleBasedMoodAnalysisService`):**
  - Dipicu di _background_ saat tombol **Simpan** check-in ditekan (`ai_summary = 'pending'`), dengan `MoodAnalysisCard` berlangganan langsung ke `AiSummaryService.onSummaryUpdated`.
  - Prompt menyoroti hasil yang perlu perhatian—baik **dimensi positif yang turun** (skor `1–2`) maupun **dimensi negatif yang tinggi** (skor `4–5`)—dengan struktur **RAG-ready** (`retrieveCounselorContext`). Jika AI gagal/offline, otomatis _fallback_ ke analisis rule-based.
- **Diary (`DiaryScreen`, `DiaryArchiveScreen`, `DiaryDetailScreen`):** Fokus buat/edit seluruh aspek diary hari ini (sinkron draf dengan Beranda via `DiaryDraftStorage`, tombol info `(i)` per aspek via `DiaryAspectInfoSheet`, guard minimal 20 karakter), tombol Arsip & Simpan/Tersimpan _pinned_ di header, _edge-to-edge horizontal scroll_ untuk pill aspek belum terisi, bebas garis pemisah subpixel di Android, reaktif terhadap `AppClock` (`canEdit`, `created_at`, dan `RuleBasedDiaryAnalysisService._isToday` mengikuti tanggal simulasi), dan `DiaryDetailScreen` menampilkan kartu Ringkasan AI / status pending / pesan minimal 2 aspek.
- **Booking, Pembayaran Midtrans & Sesi Konseling:** Pemisahan tanggung jawab layanan menjadi `BookingService`, `PaymentService`, dan `CounselingService` (status verifikasi & rating konselor dibaca dari `counselor_ratings_view`). Hanya menampilkan slot `available` dan menyembunyikan konselor tanpa slot pada tanggal terpilih; label jumlah sesi terpilih berada di luar tombol pesan (rata kiri atas) dengan warna border kartu/slot lebih lembut. `CheckoutScreen` & `PaymentGatewayScreen` terhubung ke Midtrans Core API (BCA VA & QRIS v2, countdown 15 menit, tombol Cek Status, Batalkan, dan perpindahan otomatis via Realtime `transactions`). `CounselingSessionCard` menempatkan pill status di baris baru rata kanan + badge unread Mail (`max 99+`); `SessionDetailScreen` mendukung paket multi-sesi (`PendingCartCard`), catatan konselor, dan ulasan sesi selesai.
- **Mailbox (`MailScreen`):** Bubble bersih tanpa nama/avatar, timestamp dwibahasa, lampiran gambar via `image_picker` (maks. 3 file, 2 MB/file) ke bucket privat dengan nama file acak (`StoragePathHelper`), pengiriman pesan + lampiran dalam 1 RPC atomik (`send_mail_message_with_attachments`), auto mark-as-read saat dibuka/pesan masuk, dan pembaruan Realtime secara **incremental append** (`onNewMessageId` → `getMessageById` + deduplikasi pesan sendiri) tanpa reload ulang seluruh riwayat pesan.
- **Notifikasi (`NotificationScreen`):** Kategori otomatis, _soft-delete_, auto mark-as-read saat membuka halaman terkait, dan _auto-refresh_ Realtime.

## 6. Arsitektur UX Sisi Counselor (Final)

- **Beranda Konselor (`CounselorDashboardScreen`):** 3 blok operasional tenang: banner status jadwal kondisional (muncul jika tidak ada slot terbuka atau tersisa ≤ 3 hari), window pengingat ringkas tanpa judul (`DefaultCard`), dan daftar sesi terjadwal 7 hari ke depan dengan indikator mulai ≤ 2 jam / sedang berlangsung dan badge unread Mail (`max 99+`).
- **Daftar Sesi & Detail Klien (`CounselorSessionsScreen`, `CounselorClientDetailScreen`):** Supabase-native, dwibahasa, badge unread Mail (`max 99+`), pemuatan data klien paralel (profil, diary, mood, streak), _TeduhLoadingOverlay_, ubah tautan meeting, tambah catatan konselor, dan tandai sesi selesai.
- **Manajemen Jadwal (`CounselorScheduleScreen`, `CreateSchedulePresetScreen` + 6 widget terpisah):** Mendukung **Grup Jadwal** (edit slot `available` masa depan tanpa mengganggu slot `booked`, hapus grup) dan **Preset Tersimpan** (isi cepat, hapus preset tanpa menghapus slot kalender, _auto-overwrite_ nama sama).
- **Edit Profil & Dokumen Verifikasi (`EditProfileScreen`, `VerificationDocsPickerSection`):** Mengubah bio/tarif tidak memicu verifikasi; panel unggah dokumen verifikasi tampil saat `profession_title`/`specialty` berubah **atau** selama status konselor belum `verified` (sehingga konselor `pending` tetap bisa menambah/menghapus dokumen pada `verification_requests` aktif yang sama tanpa membuat request baru, dan konselor `rejected`/`unverified` dapat mengajukan ulang). Foto avatar & dokumen pendukung diunggah menggunakan nama file acak (`StoragePathHelper`).
- **Profil & Pengaturan Konselor (`CounselorAccountScreen` + 3 widget, `CounselorSettingsScreen`):** Supabase-native, dwibahasa, status verifikasi dari `counselor_verification_status_view`, rating & ulasan live (`CounselorReviewsSheet`), sinkronisasi foto profil ke `AppNavigator`, serta pengaturan dengan _error rollback_.
- **Navigasi (`AppNavigator`):** Getter `currentUserId` dan `currentCounselorId` memprioritaskan `SupabaseConfig.client.auth.currentUser?.id`, serta `toBookSession` memakai `SupabaseBookingService`.

## 7. Arsitektur UX Sisi Admin (Final)

- **Navigasi (`AdminBottomNav` & `AppNavigator`):** 4 tab utama (Beranda, Pengguna, Transaksi, Kelola); `AppNavigator.routeByRole` langsung mengarahkan `ROL003` ke `AdminDashboardScreen`.
- **Beranda Admin (`screens/home/admin/admin_dashboard_screen.dart`):** 4 kartu KPI operasional (Menunggu Verifikasi, Total Pengguna, Transaksi Lunas Bulan Ini + omzet, Sesi Aktif + jumlah pending), pintasan buat akun konselor baru, serta antrean verifikasi konselor tertunda (dihidrasi dari `counselor_verification_status_view`).
- **Kelola Pengguna & Verifikasi Konselor (`admin_users_screen.dart`, `admin_user_form_screen.dart`, `admin_user_detail_screen.dart`, `admin_shared_widgets.dart`):** Pencarian & filter peran + chip `Perlu Verifikasi`, buat akun via RPC `admin_create_user`, ubah data, _soft-delete_ via RPC `admin_soft_delete_user`, serta halaman detail 3 tab (**Ringkasan** + panel verifikasi yang menampilkan info Admin peninjau terakhir `admin_verif_ditinjau_oleh`, info _grace period_, pratinjau/salin _Signed URL_ `verification_docs`, serta simpan keputusan ke `verification_reviews`; **Transaksi**; dan **Log Aktivitas**).
- **Pemantauan Transaksi (`admin_transactions_screen.dart`):** _Read-only_ (status dikelola Midtrans & webhook), pencarian multi-kolom, filter status, ringkasan total lunas, dan _bottom sheet_ rincian sesi serta diskon voucher.
- **Master Data & Akun Admin (`admin_master_account_screen.dart`, `admin_master_data_screen.dart`):**
  - Kartu menggunakan `DefaultCard` dengan saklar aktif/nonaktif bertema seragam (`activeThumbColor: pureWhite`, `activeTrackColor: forestGreen`).
  - Pengelolaan master data: **Aspek Diary** (full CRUD + Icon Picker `DiaryIconRegistry`), **Dimensi Mood** (full CRUD + upload gambar 1:1 `272×272 px` via `SquareImageCropDialog` ke `master-assets` dengan nama file acak `StoragePathHelper`), **Voucher Konseling** (toggle aktif/nonaktif sesuai RLS `vouchers_update_admin`; `achievements` & `achievement_rewards` dikelola dari backend/developer).
  - Pengaturan akun Admin: ubah profil, ubah kata sandi, pilihan bahasa (`System / ID / EN`), dan keluar.

## 8. Progres Saat Ini

- **Selesai:**

  - Skema SQL (`00`–`07`): DDL 30 tabel public + `auth.users` = 31 tabel, 2 view verifikasi/rating, seeder bersih tanpa `pending_payment`, RLS 30/30 tabel public, RPC Admin/Voucher/Auto-Expire/Mailbox Atomik (`send_mail_message_with_attachments`), 4 Storage bucket, Realtime (`mail_messages`, `notifications`, `transactions`), 7 trigger notifikasi & 3 trigger gamifikasi/activity logs, serta schema terisolasi `demo` (`07_demo_clock.sql`).
  - Edge Functions: `midtrans-payment`, `midtrans-webhook`, dan `ai-summary` (`gemini-4-hydrogen` + 5s timeout fallback ke `gemini-3.5-flash-lite`, _background pending_, pembersihan status otomatis).
  - Seluruh modul Client, Counselor, dan Admin Supabase-native & dwibahasa, termasuk:
    - Optimasi Mailbox _incremental append_ dengan RPC atomik.
    - Revisi UI Home Screen (`HomeHeroSection` terpusat + tombol Lihat Detail Mood), Booking (label jumlah sesi di luar tombol + border lebih lembut), serta perbaikan _drag-to-scroll_ mouse di Web Desktop (`TeduhScrollBehavior`).
    - Form Diary _inline_ di Beranda (`HomeDiaryFormSection` + `DiaryAiSummarySection` sesuai 3 state final tanpa `EditorialHighlight`), panduan aspek via tombol info `(i)` (`DiaryAspectInfoSheet`), _auto-save_ draf lokal lintas Beranda ↔ tab Diary (`DiaryDraftStorage`), dan _guard_ minimal 20 karakter per aspek (`DiaryService.minCharsPerAspect`).
    - Modul Demo Tanggal (`AppClock` + `DemoClockOverlay`) final untuk simulasi **Diary & Mood** (perkembangan Pohon Kehidupan).
    - Perbaikan _auto-zoom stuck_ Flutter Web mobile (`web/index.html`) dan _autofill_ lengkap pada `LoginScreen`, `RegisterScreen`, serta `TeduhTextField`.

- **Berikutnya:**
  1. **Kebijakan Batas Sesi / Auto-Logout (Opsional):** Jika diinginkan di Web/Mobile, terapkan _idle timeout_ di `AuthGateScreen` atau `sessionStorage` khusus Web agar sesi tidak bertahan berhari-hari setelah tab ditutup.
  2. **Revisi & Pemolesan UI Tambahan:** Menyelesaikan catatan penyesuaian UI tersisa (termasuk verifikasi pemakaian `MasterAssetImage` secara merata pada seluruh layar Client/Counselor serta pengecekan halaman lain yang masih memakai `_NoStretchScrollBehavior` lokal).
  3. **Pengujian End-to-End Final:** Pengujian menyeluruh pasca perubahan lintas 3 role (Client, Counselor, Admin), alur _inline_ Diary + draf auto-save + guard 20 karakter + sheet panduan `(i)`, _autofill_ & _no-zoom_ di Web/HP, Mailbox _incremental append_ dengan lampiran, alur verifikasi Opsi A, pembayaran Midtrans (sukses, batal, & auto-expire 15 menit), serta AI Summary Diary & Mood; pastikan `AppClock.isActive = false` dan `offset_seconds = 0` sebelum rilis produksi.
  4. **Pengembangan Lanjut (Opsional / Pasca-MVP):** Implementasi RAG modul konselor berbasis `pgvector` pada `retrieveCounselorContext` di Edge Function `ai-summary`.
