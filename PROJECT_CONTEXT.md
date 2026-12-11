# Konteks Proyek: Gaya Hidup Teduh (Flutter + Supabase)

## 1. Arsitektur, Stack & Konvensi Kode

- Frontend: Flutter (`supabase_flutter ^2.18.3`, `shared_preferences`), desain minimalis bersih (Warm Ivory `#F4F1EA`, Deep Forest Green `#2C473E`, Sage Green `#9AB08A`, font Poppins).
- Backend: Supabase-native (Auth, PostgreSQL, Storage, Realtime — tanpa Laravel).
- Validasi lapis ganda: `FormValidator` di sisi Flutter + constraint/RLS/RPC di PostgreSQL.
- Istilah fitur: fitur tulisan harian bernama _Me & My Everyday Story_ dan selalu disebut **diary** (bukan _journal_). Fitur mood tracker bernama _Pohon Kehidupan_.
- **Penamaan File Baru:** Jangan gunakan kata `teduh` pada nama file baru (gunakan nama fungsional/modul langsung atau prefiks generik seperti `app_`, misalnya `app_date_formatter.dart`, `diary_service.dart`). File lama yang sudah memakai `teduh_` dipertahankan kecuali diminta refactor.

## 2. Struktur Folder (`frontend/lib/`)

    frontend/lib/
    ├── main.dart
    ├── core/
    │   ├── config/          # supabase_config
    │   ├── l10n/            # app_date_formatter, app_dictionary, app_i18n, locale_controller
    │   ├── navigation/      # app_navigator
    │   ├── theme/           # app_colors, app_text_theme, app_theme
    │   └── utils/           # form_validator
    ├── models/
    │   ├── common/          # app_notification, app_settings, payment_method_type
    │   ├── counseling/      # booking_slot_item, counseling_booking, counseling_schedule,
    │   │                    # counseling_session_status, counselor_detail, counselor_note,
    │   │                    # counselor_review, counselor_schedule_template
    │   ├── diary/           # diary, diary_aspect, diary_detail
    │   ├── mail/            # mail_message
    │   ├── mood/            # mood_detail, mood_dimension, mood_level, mood_record
    │   └── user/            # role_model, user_gender, user_model, user_profile, voucher
    ├── screens/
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
    │   │   └── widgets/     # diary_aspect_section, diary_item_section
    │   ├── home/
    │   │   ├── admin/
    │   │   ├── client/      # home_screen, notification_screen
    │   │   │   └── widgets/ # animated_life_tree, diary_ai_summary_section,
    │   │   │                # home_counseling_strip, home_hero_section,
    │   │   │                # home_mood_checkin_section, notification_card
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
    │   │   └── widgets/     # avatar_preset_selector, profile_menu_card
    │   └── schedule/
    │       └── counselor/   # counselor_schedule_screen, create_schedule_preset_screen
    │           └── widgets/ # saved_presets_sheet, schedule_slot_detail_sheet, schedule_week_grid
    ├── services/
    │   ├── auth_service.dart
    │   ├── counseling_service.dart
    │   ├── diary_analysis_service.dart
    │   ├── diary_service.dart
    │   ├── mailbox_service.dart
    │   ├── mood_analysis_service.dart
    │   ├── mood_service.dart
    │   ├── notification_service.dart
    │   ├── profile_service.dart
    │   └── voucher_service.dart
    └── widgets/
        ├── cards/           # action_card, allow_image, card_tile, default_card
        ├── common/
        ├── dialogs/         # loading_screen, teduh_confirm_dialog, teduh_input_dialog, teduh_loading_overlay
        ├── display/         # editorial_highlight, pill, profile_avatar, teduh_logo, week_calendar_strip
        ├── inputs/          # gender_radio_group, language_switcher_chip, password_strength_checklist,
        │                    # search_filter_bar, star_rating_selector, teduh_phone_field,
        │                    # teduh_review_text_field, teduh_text_field
        ├── layout/          # teduh_bottom_action_bar, teduh_page_header, teduh_scaffold, teduh_scroll_header
        ├── navigation/      # bottom_navigation_bar, counselor_bottom_nav
        └── sections/        # default_hero_section, default_section, default_surface_sheet

## 3. Konvensi Database (27 Tabel Public + `auth.users` = 28 Tabel)

- **Zero Nullable FK:** Tidak boleh ada kolom Foreign Key yang `NULL`. Relasi opsional atau M:N wajib dipisah ke tabel perantara (`achievement_rewards`, `used_vouchers`, `transaction_details`).
- **Penamaan FK:** `<nama_tabel_tunggal>_<PK>` (contoh: `user_role_id`, `profile_id`, `diary_aspect_id`, `counseling_session_id`, `mail_room_counseling_session_id`). Jika dua FK menunjuk tabel yang sama, beri prefiks peran (`client_profile_id`, `counselor_profile_id`, `sender_profile_id`).
- **Tipe Data:** `profiles.bio` = `VARCHAR(255)`; `diary_aspects.description`, `diary_details.content`, `counseling_notes.content`, `mail_messages.content` = `VARCHAR(1000)`; `TEXT` hanya untuk `ai_summary`.
- **Master Data & Skala (Sudah Sinkron di `01_schema.sql` & `02_seed.sql`):**
  - 5 aspek diary (`ASP001`–`ASP005`): `Me & My God`, `Me & My Beloved`, `Me & My Feeling`, `Me & My Lifestyle`, `Me & My Passion`.
  - 7 dimensi mood (`DIM001`–`DIM007`): `Bahagia`, `Tenang`, `Puas`, `Energi`, `Cemas`, `Marah`, `Sedih` dengan constraint skala Likert `1–5` (`CHECK (score BETWEEN 1 AND 5)`).
  - Default `user_settings.settings` menyertakan `"language": "system"`.
- **Role Security:** `user_role_id` pada trigger `handle_new_auth_user()` hanya dibaca dari `raw_app_meta_data` (registrasi publik otomatis `ROL001`).
- **RLS Aktif (`03_rls_policies.sql`):** Modul A (Auth & Profil) dan Modul B (Diary & Mood — CRUD pemilik + akses baca konselor pada sesi aktif/selesai).
- **Mailbox:** Kronologis (`ORDER BY created_at ASC, id ASC`, default `clock_timestamp()`) tanpa sistem reply, dengan Supabase Realtime aktif di `mail_messages`.
- **SQL Script:** Hindari delimiter `$$` bila memungkinkan (pakai single-quote escaping agar aman di semua SQL Editor).

## 4. Aturan Lokalisasi (ID & EN)

- Default: `AppLanguageMode.system` (`en` jika bahasa HP Inggris, selain itu fallback ke `id`). Disimpan lokal via `SharedPreferences` & sinkron ke `user_settings.settings['language']`.
- Menggunakan `lib/core/l10n/` (`AppDictionary` dengan key pendek Bahasa Indonesia `<modul>_<label>`, `AppI18n.t`, `context.tr`, `LocaleController`, dan `AppDateFormatter`).
- Nama hari & bulan terpusat di `AppDateFormatter` (tidak diduplikasi di `AppDictionary`).
- Data master: kategori `diary_aspects` tetap Bahasa Inggris, nama `mood_dimensions` tetap Bahasa Indonesia; `question` & `description` sudah terjemahan lengkap di `AppDictionary` (`diary_q_asp001..005`, `diary_d_asp001..005`, `mood_q_dim001..007`) dengan fallback otomatis ke teks database.

## 5. Arsitektur UX Home & Diary (Hasil Revisi Dosen)

- **Home Screen (Mood):** Dilengkapi state loading & empty-guard. Jika belum check-in hari ini, form check-in mood tampil inline langsung di Home (`HomeMoodCheckInHero` + `HomeMoodCheckInPanel`). Setelah check-in, berganti menjadi `HomeHeroSection` compact horizontal split (pohon kecil di kiri, streak + micro-insight + progress bar + `Pill` _Lihat riwayat mood_ di kanan, dan strip 7 hari minggu berjalan).
- **Home Screen (Diary — 3 State):** (1) Belum ada diary hari ini -> tombol tulis diary baru; (2) Diary hari ini belum lengkap -> daftar aspek belum terisi + tombol edit diary hari ini; (3) Lengkap semua aspek -> tampilkan Ringkasan AI + tombol lihat/ubah. Semuanya langsung mengarah ke tab `DiaryScreen`.
- **Home Screen (Konseling):** Tanpa rekomendasi konselor acak; cukup `HomeCounselingStrip` satu baris.
- **Tab Diary (`DiaryScreen`):** Fokus langsung pada _New / Edit Diary_ hari ini dengan tombol **Arsip** dan **Simpan / Tersimpan** (_dirty-state_ otomatis) yang selalu _pinned_ di pojok kanan atas header, _selection handle_ kolom judul berwarna _Sage Green_, serta _pill_ aspek belum terisi sejajar dalam 1 baris horizontal. Seluruh riwayat diary (termasuk bulan berjalan) berada di `DiaryArchiveScreen`.
- **Screen Dihapus/Dilebur:** `mood_tracker_screen.dart`, `mood_hero_section.dart`, dan `diary_form_screen.dart` digantikan oleh `HomeScreen` dan `DiaryScreen`.

## 6. Progres Saat Ini

- **Selesai:**
  - Skema SQL (`00`–`03`) final untuk Modul A & Modul B: 5 aspek diary resmi, 7 dimensi mood skala Likert 1–5, `diary_aspects.description VARCHAR(1000)`, serta RLS Modul A & B.
  - Fase 1: Auth Supabase-native + fondasi `lib/core/l10n/` + lokalisasi penuh modul Auth.
  - Fase 2 (Home, Diary & Mood): Revisi UX & integrasi Supabase penuh (`SupabaseDiaryService`, `SupabaseMoodService`), model dinamis, guard loading/empty state, pembersihan `AppNavigator`, serta lokalisasi penuh untuk `HomeScreen`, `DiaryScreen`, `DiaryArchiveScreen`, `DiaryDetailScreen`, `NotificationCard`, `DiaryAnalysisService`, dan `MoodAnalysisService`.
- **Berikutnya:**
  - Lokalisasi penuh `MoodHistoryScreen` & widget riwayat mood (jika diperlukan).
  - Integrasi Supabase + RLS + lokalisasi modul **Profile & Settings** (termasuk pengubah bahasa `System / ID / EN` yang sync ke `user_settings`), **Notifications**, **Counseling / Booking / Payment**, dan **Mailbox**.
