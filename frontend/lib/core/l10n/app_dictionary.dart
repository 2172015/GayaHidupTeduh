/// Kamus dwibahasa aplikasi Gaya Hidup Teduh (Bahasa Indonesia & Inggris).
///
/// Aturan penamaan key: `<modul>_<label_pendek_indonesia>`
/// Fallback: jika key `'en'` tidak diisi/kosong, otomatis memakai teks `'id'`.
class AppDictionary {
  AppDictionary._();

  static const Map<String, Map<String, String>> entries = {
    // =========================================================================
    // UMUM / BAHASA
    // =========================================================================
    'bahasa_sistem': {'id': 'Ikuti Sistem', 'en': 'Follow System'},
    'bahasa_id': {'id': 'Indonesia', 'en': 'Indonesian'},
    'bahasa_en': {'id': 'Inggris', 'en': 'English'},

    // =========================================================================
    // AUTH GATE, LOGIN & REGISTER
    // =========================================================================
    'auth_menyiapkan_ruang': {
      'id': 'Menyiapkan ruang tenangmu...',
      'en': 'Preparing your calm space...',
    },
    'auth_masuk_loading': {
      'id': 'Masuk ke akunmu...',
      'en': 'Signing in to your account...',
    },
    'auth_daftar_loading': {
      'id': 'Menyiapkan akunmu...',
      'en': 'Setting up your account...',
    },
    'auth_judul_masuk': {'id': 'Selamat Datang Kembali', 'en': 'Welcome Back'},
    'auth_subjudul_masuk': {
      'id': 'Lanjutkan perjalanan tenangmu bersama Teduh',
      'en': 'Continue your restful journey with Teduh',
    },
    'auth_label_username_email': {
      'id': 'Username/Email',
      'en': 'Username/Email',
    },
    'auth_hint_username_email': {
      'id': 'Masukkan Username atau Email',
      'en': 'Enter Username or Email',
    },
    'auth_label_sandi': {'id': 'Kata Sandi', 'en': 'Password'},
    'auth_hint_sandi_masuk': {
      'id': 'Masukkan kata sandi',
      'en': 'Enter your password',
    },
    'auth_tombol_masuk': {'id': 'Masuk', 'en': 'Sign In'},
    'auth_belum_punya_akun': {
      'id': 'Belum punya akun? ',
      'en': "Don't have an account? ",
    },
    'auth_daftar_disini': {'id': 'Daftar di sini', 'en': 'Sign up here'},

    // Register
    'auth_judul_daftar': {'id': 'Buat Akun Baru', 'en': 'Create New Account'},
    'auth_subjudul_daftar': {
      'id': 'Mulai perjalanan tenangmu bersama Teduh',
      'en': 'Begin your restful journey with Teduh',
    },
    'auth_label_nama_lengkap': {'id': 'Nama Lengkap', 'en': 'Full Name'},
    'auth_hint_nama_lengkap': {
      'id': 'Masukkan nama lengkap',
      'en': 'Enter your full name',
    },
    'auth_label_username': {'id': 'Username', 'en': 'Username'},
    'auth_hint_username': {
      'id': 'Masukkan username',
      'en': 'Enter your username',
    },
    'auth_label_email': {'id': 'Email', 'en': 'Email'},
    'auth_hint_email': {'id': 'contoh@email.com', 'en': 'example@email.com'},
    'auth_label_telepon': {'id': 'Nomor Telepon', 'en': 'Phone Number'},
    'auth_label_gender': {'id': 'Jenis Kelamin', 'en': 'Gender'},
    'auth_hint_sandi_buat': {
      'id': 'Buat kata sandi',
      'en': 'Create a password',
    },
    'auth_label_konfirmasi_sandi': {
      'id': 'Konfirmasi Kata Sandi',
      'en': 'Confirm Password',
    },
    'auth_hint_konfirmasi_sandi': {
      'id': 'Ulangi kata sandi',
      'en': 'Re-enter your password',
    },
    'auth_persetujuan_sk_awal': {
      'id': 'Saya menyetujui ',
      'en': 'I agree to the ',
    },
    'auth_syarat_ketentuan': {
      'id': 'Syarat & Ketentuan',
      'en': 'Terms & Conditions',
    },
    'auth_persetujuan_sk_akhir': {
      'id': ' layanan Gaya Hidup Teduh. ',
      'en': ' of Gaya Hidup Teduh. ',
    },
    'auth_persetujuan_konselor': {
      'id': 'Saya menyetujui bahwa riwayat mood dan riwayat diary saya dapat dilihat oleh konselor untuk keperluan pendampingan. ',
      'en': 'I agree that my mood history and diary entries may be viewed by my counselor for counseling support. ',
    },
    'auth_persetujuan_promo': {
      'id': 'Saya bersedia menerima email penawaran, promosi, dan informasi menarik lainnya dari Gaya Hidup Teduh. (Opsional)',
      'en': 'I agree to receive promotional emails, offers, and updates from Gaya Hidup Teduh. (Optional)',
    },
    'auth_galat_persetujuan': {
      'id': 'Harap centang kedua persetujuan wajib (*) untuk melanjutkan pendaftaran.',
      'en': 'Please check both required consents (*) to continue registration.',
    },
    'auth_tombol_daftar': {'id': 'Daftar', 'en': 'Sign Up'},
    'auth_sudah_punya_akun': {
      'id': 'Sudah punya akun? ',
      'en': 'Already have an account? ',
    },
    'auth_masuk_disini': {'id': 'Masuk di sini', 'en': 'Sign in here'},

    // =========================================================================
    // PESAN GALAT AUTH SERVICE
    // =========================================================================
    'auth_galat_kredensial': {
      'id': 'Username/Email atau kata sandi salah.',
      'en': 'Incorrect username/email or password.',
    },
    'auth_galat_masuk_umum': {
      'id': 'Gagal masuk ke akun. Silakan coba lagi.',
      'en': 'Failed to sign in. Please try again.',
    },
    'auth_galat_profil_kosong': {
      'id': 'Data profil akun tidak ditemukan atau sudah nonaktif.',
      'en': 'Account profile was not found or has been deactivated.',
    },
    'auth_galat_email_belum_konfirmasi': {
      'id': 'Email belum dikonfirmasi. Cek kotak masuk emailmu.',
      'en': 'Email is not confirmed yet. Please check your inbox.',
    },
    'auth_galat_api_key': {
      'id': 'Koneksi server bermasalah (konfigurasi API key tidak valid).',
      'en': 'Server connection error (invalid API key configuration).',
    },
    'auth_galat_server': {
      'id': 'Gagal terhubung ke server. Silakan coba lagi.',
      'en': 'Failed to connect to the server. Please try again.',
    },
    'auth_galat_sandi_kosong': {
      'id': 'Kata sandi tidak boleh kosong.',
      'en': 'Password cannot be empty.',
    },
    'auth_galat_username_terpakai': {
      'id': 'Username sudah digunakan. Silakan pilih username lain.',
      'en': 'Username is already taken. Please choose another one.',
    },
    'auth_galat_daftar_umum': {
      'id': 'Pendaftaran gagal. Silakan coba beberapa saat lagi.',
      'en': 'Registration failed. Please try again shortly.',
    },
    'auth_galat_email_terdaftar': {
      'id': 'Email sudah terdaftar. Silakan masuk atau gunakan email lain.',
      'en': 'Email is already registered. Please sign in or use another email.',
    },
    'auth_galat_duplikat': {
      'id': 'Username atau email sudah digunakan.',
      'en': 'Username or email is already in use.',
    },
    'auth_galat_simpan_profil': {
      'id': 'Gagal menyimpan profil: {detail}',
      'en': 'Failed to save profile: {detail}',
    },

    // =========================================================================
    // VALIDASI FORM
    // =========================================================================
    'val_wajib_diisi': {'id': 'Wajib diisi.', 'en': 'Required.'},
    'val_min_karakter': {
      'id': 'Minimal {min} karakter.',
      'en': 'Minimum {min} characters.',
    },
    'val_maks_karakter': {
      'id': 'Maksimal {max} karakter.',
      'en': 'Maximum {max} characters.',
    },
    'val_nama_huruf': {
      'id': 'Hanya boleh berisi huruf.',
      'en': 'Letters only.',
    },
    'val_username_karakter': {
      'id': 'Hanya huruf, angka, titik (.), dan garis bawah (_).',
      'en': 'Only letters, numbers, dots (.), and underscores (_).',
    },
    'val_email_tidak_valid': {
      'id': 'Format email tidak valid.',
      'en': 'Invalid email format.',
    },
    'val_telepon_digit': {
      'id': 'Nomor telepon harus 9–{max} digit.',
      'en': 'Phone number must be 9–{max} digits.',
    },
    'val_sandi_kapital': {
      'id': 'Harus mengandung minimal 1 huruf kapital.',
      'en': 'Must contain at least 1 uppercase letter.',
    },
    'val_sandi_angka': {
      'id': 'Harus mengandung minimal 1 angka.',
      'en': 'Must contain at least 1 number.',
    },
    'val_sandi_simbol': {
      'id': 'Harus mengandung minimal 1 simbol (contoh: @, #, !).',
      'en': 'Must contain at least 1 symbol (e.g. @, #, !).',
    },
    'val_konfirmasi_sandi_beda': {
      'id': 'Konfirmasi kata sandi tidak cocok.',
      'en': 'Password confirmation does not match.',
    },
    'val_tanpa_spasi': {
      'id': 'Tidak boleh mengandung spasi.',
      'en': 'Cannot contain spaces.',
    },

    // =========================================================================
    // GENDER, KEKUATAN SANDI & TELEPON
    // =========================================================================
    'gender_laki_laki': {'id': 'Laki-laki', 'en': 'Male'},
    'gender_perempuan': {'id': 'Perempuan', 'en': 'Female'},
    'gender_tidak_mencantumkan': {
      'id': 'Tidak ingin mencantumkan',
      'en': 'Prefer not to say',
    },
    'sandi_syarat_panjang': {'id': '8+ karakter', 'en': '8+ characters'},
    'sandi_syarat_kapital': {'id': '1 Huruf Kapital', 'en': '1 Uppercase'},
    'sandi_syarat_angka': {'id': '1 Angka', 'en': '1 Number'},
    'sandi_syarat_simbol': {'id': '1 Simbol', 'en': '1 Symbol'},
    'telepon_cari_negara': {
      'id': 'Cari negara atau kode...',
      'en': 'Search country or dial code...',
    },

    // =========================================================================
    // BERANDA — MOOD & POHON KEHIDUPAN
    // =========================================================================
    'home_mood_menyimpan': {
      'id': 'Menyimpan suasana hatimu...',
      'en': 'Saving your mood...',
    },
    'home_mood_langkah': {
      'id': 'Dimensi {step} dari {total}',
      'en': 'Dimension {step} of {total}',
    },
    'home_mood_sebelumnya': {'id': 'Sebelumnya', 'en': 'Previous'},
    'home_mood_lanjut': {'id': 'Lanjut', 'en': 'Next'},
    'home_mood_simpan': {'id': 'Simpan Mood', 'en': 'Save Mood'},
    'home_streak_hari': {
      'id': '{days} Hari Beruntun',
      'en': '{days}-Day Streak',
    },
    'home_pohon_tahap_1': {'id': 'Tunas Harapan', 'en': 'Sprout of Hope'},
    'home_pohon_tahap_2': {'id': 'Pohon Muda', 'en': 'Young Tree'},
    'home_pohon_tahap_3': {'id': 'Pohon Rindang', 'en': 'Leafy Tree'},
    'home_pohon_tahap_4': {'id': 'Pohon Bercahaya', 'en': 'Radiant Tree'},
    'home_streak_target': {
      'id': '{current}/{target} hr ke target berikutnya',
      'en': '{current}/{target} days to next goal',
    },
    'home_streak_maksimal': {
      'id': 'Tahap tertinggi tercapai! Pertahankan ritmemu.',
      'en': 'Highest stage reached! Keep your rhythm going.',
    },
    'home_lihat_riwayat_mood': {
      'id': 'Lihat riwayat mood',
      'en': 'View mood history',
    },
    'home_mood_tersimpan_ringkas': {
      'id': 'Check-in hari ini tersimpan.',
      'en': "Today's check-in is saved.",
    },

    // =========================================================================
    // BERANDA — ME & MY EVERYDAY STORY (3 STATE)
    // =========================================================================
    'home_diary_ringkasan_ai': {'id': 'Ringkasan AI', 'en': 'AI Summary'},
    'home_diary_belum_judul': {
      'id': 'Bagaimana ceritamu hari ini?',
      'en': 'How is your story going today?',
    },
    'home_diary_belum_deskripsi': {
      'id': 'Luangkan beberapa menit untuk menuliskan perasaan, aktivitas, dan hal kecil yang kamu syukuri hari ini.',
      'en': 'Take a few minutes to note down your feelings, activities, and small things you are grateful for today.',
    },
    'home_diary_tombol_tulis': {
      'id': 'Tulis Cerita Hari Ini',
      'en': "Write Today's Story",
    },
    'home_diary_progres_pill': {
      'id': '{filled}/{total} Aspek Terisi',
      'en': '{filled}/{total} Aspects Filled',
    },
    'home_diary_belum_lengkap_label': {
      'id': 'Aspek yang belum diisi hari ini:',
      'en': 'Aspects not filled yet today:',
    },
    'home_diary_tombol_lengkapi': {
      'id': 'Lengkapi Diary Hari Ini',
      'en': "Complete Today's Diary",
    },
    'home_diary_tombol_lihat_ubah': {
      'id': 'Lihat / Ubah Diary Hari Ini',
      'en': "View / Edit Today's Diary",
    },

    // =========================================================================
    // BERANDA — STRIP KONSELING
    // =========================================================================
    'home_konseling_judul': {
      'id': 'Butuh teman bicara profesional?',
      'en': 'Need a professional to talk to?',
    },
    'home_konseling_aksi': {
      'id': 'Jadwalkan sesi konseling',
      'en': 'Book a counseling session',
    },

    // =========================================================================
    // DIARY (ME & MY EVERYDAY STORY)
    // =========================================================================
    'diary_judul_baru': {'id': 'New Diary', 'en': 'New Diary'},
    'diary_judul_edit': {'id': 'Edit Diary', 'en': 'Edit Diary'},
    'diary_tombol_arsip': {'id': 'Arsip', 'en': 'Archive'},
    'diary_hint_judul': {'id': 'Page Title', 'en': 'Page Title'},
    'diary_aspek_belum_terisi': {
      'id': 'Aspek yang belum terisi:',
      'en': 'Unfilled aspects:',
    },
    'diary_semua_aspek_terisi': {
      'id': 'Semua aspek hari ini sudah terisi',
      'en': 'All aspects filled for today',
    },
    'diary_tombol_simpan': {'id': 'Simpan Cerita', 'en': 'Save Story'},
    'diary_tombol_simpan_ubah': {
      'id': 'Simpan Perubahan',
      'en': 'Save Changes',
    },
    'diary_loading_simpan': {
      'id': 'Menyimpan ceritamu...',
      'en': 'Saving your story...',
    },
    'diary_loading_ubah': {
      'id': 'Menyimpan perubahan...',
      'en': 'Saving changes...',
    },
    'diary_sukses_simpan': {
      'id': 'Diary hari ini berhasil disimpan.',
      'en': "Today's diary has been saved.",
    },
    'diary_galat_judul_kosong': {
      'id': 'Judul halaman cerita tidak boleh kosong.',
      'en': 'Page title cannot be empty.',
    },
    'diary_galat_batas_edit': {
      'id':
          'Batas waktu penyuntingan (23:59 di hari pembuatan) telah berakhir.',
      'en': 'Editing window (23:59 on creation day) has ended.',
    },
    'diary_belum_ditulis': {'id': 'Belum ditulis', 'en': 'Not written yet'},

    // Arsip Diary
    'diary_arsip_kembali': {'id': 'Kembali', 'en': 'Back'},
    'diary_arsip_hint_cari': {
      'id': 'Cari riwayat diary...',
      'en': 'Search diary history...',
    },
    'diary_arsip_bulan': {'id': 'Bulan', 'en': 'Month'},
    'diary_arsip_filter_judul': {
      'id': 'Filter Bulan Riwayat',
      'en': 'Filter History by Month',
    },
    'diary_arsip_semua_bulan': {'id': 'Semua Bulan', 'en': 'All Months'},
    'diary_arsip_kosong_judul': {
      'id': 'Belum ada riwayat diary',
      'en': 'No diary history yet',
    },
    'diary_arsip_kosong_desc': {
      'id': 'Setiap diary yang kamu tulis akan otomatis tersimpan di sini.',
      'en': 'Every diary entry you write will be automatically saved here.',
    },
    'diary_arsip_tidak_ditemukan': {
      'id': 'Diary tidak ditemukan',
      'en': 'No matching diary found',
    },
    'diary_arsip_coba_lain': {
      'id': 'Coba ubah kata kunci pencarian atau pilih bulan lain.',
      'en': 'Try another keyword or choose a different month.',
    },

    // =========================================================================
    // NOTIFIKASI (HOME TRIGGER & DROPDOWN)
    // =========================================================================
    'notif_tombol': {'id': 'Notifikasi', 'en': 'Notifications'},
    'notif_lihat_semua': {
      'id': 'Lihat Semua Notifikasi',
      'en': 'View All Notifications',
    },

    // =========================================================================
    // DIARY DETAIL & ANALISIS RINGKAS
    // =========================================================================
    'diary_detail_diperbarui': {
      'id': 'Diperbarui {date}',
      'en': 'Updated {date}',
    },
    'diary_detail_aspek_terisi': {
      'id': '{filled}/{total} Aspek Terisi',
      'en': '{filled}/{total} Aspects Filled',
    },
    'diary_detail_dapat_diedit': {
      'id': 'Dapat Diedit s.d. 23:59',
      'en': 'Editable until 23:59',
    },
    'diary_detail_terkunci': {'id': 'Terkunci', 'en': 'Locked'},
    'diary_detail_tombol_edit': {
      'id': 'Edit Diary Hari Ini',
      'en': "Edit Today's Diary",
    },
    'diary_detail_hapus_tooltip': {'id': 'Hapus Diary', 'en': 'Delete Diary'},
    'diary_detail_hapus_judul': {
      'id': 'Hapus Cerita Ini?',
      'en': 'Delete This Story?',
    },
    'diary_detail_hapus_pesan': {
      'id': 'Halaman "{title}" akan dihapus dari daftar ceritamu.',
      'en': 'The page "{title}" will be removed from your diary list.',
    },
    'diary_detail_hapus_konfirmasi': {'id': 'Hapus', 'en': 'Delete'},
    'diary_detail_menghapus': {
      'id': 'Menghapus cerita...',
      'en': 'Deleting story...',
    },
    'diary_detail_galat_hapus': {
      'id': 'Batas waktu penghapusan (23:59 di hari pembuatan) telah berakhir.',
      'en': 'Deletion window (23:59 on creation day) has ended.',
    },

    // Analisis Diary (Beranda)
    'diary_ai_kosong_judul': {
      'id': 'Mulai Lembar Ceritamu Hari Ini',
      'en': 'Start Your Story Page Today',
    },
    'diary_ai_kosong_ringkasan': {
      'id': 'Belum ada catatan refleksi yang tersimpan. Luangkan beberapa menit untuk menuliskan syukur dan perasaanmu hari ini.',
      'en': 'No reflection entries saved yet. Take a few minutes to write down your gratitude and feelings today.',
    },
    'diary_ai_baik_judul': {
      'id': 'Ritme Refleksimu Terjaga Baik',
      'en': 'Your Reflection Rhythm Is Strong',
    },
    'diary_ai_baik_ringkasan': {
      'id': 'Kamu sudah mencatat {count} cerita bulan ini, termasuk "{title}". Aspek {aspect} paling konsisten hadir dalam tulisanmu.',
      'en': 'You have written {count} entries this month, including "{title}". The {aspect} aspect appears most consistently in your stories.',
    },
    'diary_ai_awal_judul': {
      'id': 'Langkah Positif dalam Bercerita',
      'en': 'A Positive Step in Reflecting',
    },
    'diary_ai_awal_ringkasan': {
      'id': 'Tercatat {count} refleksi bulan ini dengan sorotan utama pada {aspect}. Melanjutkan kebiasaan kecil ini membantu menjaga kejernihan pikiran.',
      'en': '{count} reflections recorded this month with a main focus on {aspect}. Keeping this small habit helps maintain mental clarity.',
    },
    'diary_ai_kembali_judul': {
      'id': 'Saatnya Menyapa Dirimu Kembali',
      'en': 'Time to Check In With Yourself Again',
    },
    'diary_ai_kembali_ringkasan': {
      'id': 'Cerita terakhirmu berjudul "{title}". Mari lanjutkan refleksi bulan ini melalui aspek kehidupanmu.',
      'en': 'Your last story was "{title}". Let\'s continue reflecting this month across your life aspects.',
    },
    'diary_ai_hari_ini_judul': {
      'id': 'Refleksi Hari Ini Lengkap',
      'en': "Today's Reflection Complete",
    },

    'diary_tombol_simpan_ringkas': {'id': 'Simpan', 'en': 'Save'},
    'diary_status_tersimpan': {'id': 'Tersimpan', 'en': 'Saved'},

    // =========================================================================
    // ANALISIS MOOD KESELURUHAN (HOME HERO & RIWAYAT)
    // =========================================================================
    'mood_ai_very_low_judul': {
      'id': 'Batin Sedang Butuh Perhatian Lembut',
      'en': 'Your Mind Needs Gentle Care Today',
    },
    'mood_ai_low_judul': {
      'id': 'Ritme Emosi Sedang Melambat',
      'en': 'Your Emotional Rhythm Is Slowing Down',
    },
    'mood_ai_balance_judul': {
      'id': 'Suasana Hati Berada di Titik Seimbang',
      'en': 'Your Mood Is in a Balanced Place',
    },
    'mood_ai_high_judul': {
      'id': 'Keseimbangan Emosi Terjaga Baik',
      'en': 'Your Emotional Balance Is Well Maintained',
    },
    'mood_ai_very_high_judul': {
      'id': 'Harmoni Batin Sangat Prima',
      'en': 'Your Inner Harmony Is Thriving',
    },
    'mood_galat_sudah_checkin': {
      'id': 'Check-in mood hari ini sudah tersimpan dan tidak dapat diubah kembali.',
      'en': "Today's mood check-in is already saved and cannot be modified.",
    },

    // =========================================================================
    // FALLBACK LOADING / ERROR HOME & DIARY
    // =========================================================================
    'umum_muat_ulang': {'id': 'Muat Ulang', 'en': 'Reload'},
    'home_mood_data_kosong': {
      'id': 'Data dimensi mood belum tersedia.',
      'en': 'Mood dimensions are not available yet.',
    },
    'diary_aspek_gagal_muat': {
      'id': 'Aspek diary belum berhasil dimuat.',
      'en': 'Failed to load diary aspects.',
    },

    // =========================================================================
    // TERJEMAHAN QUESTION & DESCRIPTION MASTER DB (5 ASPEK & 7 DIMENSI)
    // =========================================================================
    'diary_q_asp001': {
      'id': 'Apakah hari ini kau sudah bercakap-cakap dengan Tuhan?',
      'en': 'Have you talked with God today?',
    },
    'diary_d_asp001': {
      'id': 'Bagian ini tentang:\n• Sikap hatimu untuk menyapa Tuhan dengan penuh cinta hari ini.\n• Pesan yang kau dapatkan pada waktu kau datang pada Tuhan dan berdoa.\n• Peristiwa yang membuatmu merasa Tuhan sungguh hadir sangat dekat di hidupmu, menemani dan mengatur semua yang baik untukmu.\n• Doa dan keinginan hatimu. Juga hari dan tanggal ketika Tuhan menjawab doa-doamu di waktu dan dengan cara yang tak terduga.',
      'en': 'This section is about:\n• The posture of your heart in greeting God with love today.\n• Messages you received when coming to God in prayer.\n• Moments when you felt God closely present, guiding and arranging good things in your life.\n• Your prayers and heart\'s desires, including when God answered them in unexpected times and ways.',
    },
    'diary_q_asp002': {
      'id': 'Apakah hari ini kau digerakkan Tuhan melakukan sesuatu untuk seseorang?',
      'en': 'Were you moved today to do something meaningful for someone?',
    },
    'diary_d_asp002': {
      'id': 'Bagian ini tentang:\n• Hal-hal yang kau lakukan untuk menunjukkan kasih dan perhatian kepada orang-orang di sekitarmu.\n• Kegiatan yang kau lakukan untuk membangun waktu yang berkualitas bersama keluarga.\n• Percakapan paling berkesan hari ini dengan orang-orang yang kau sayangi.\n• Kebaikan indah dan sebuah pemberian untuk seseorang. Sesuatu yang menyentuh hatinya dan membuatnya merasa dicintai.',
      'en': 'This section is about:\n• Things you did to show love and care to people around you.\n• Activities you did to build quality time with your family.\n• Your most memorable conversation today with someone you care about.\n• A kind gesture or gift that touched someone\'s heart and made them feel loved.',
    },
    'diary_q_asp003': {
      'id': 'Apakah hari ini kau sudah mengungkapkan perasaan-perasaanmu?',
      'en': 'Have you expressed your feelings today?',
    },
    'diary_d_asp003': {
      'id': 'Bagian ini tentang:\n• Perasaan-perasaan yang mengganggumu dan caramu berespon untuk mengendalikannya.\n• Masalah-masalah yang membebanimu dan bagaimana kau berusaha bijaksana untuk mengatasinya.\n• Kebiasaan dan perilaku buruk yang ingin kau hilangkan yang selama ini membelenggu dan merusak hidupmu.\n• Perubahan karakter dan sikap hati yang kau rindukan terjadi dalam dirimu.',
      'en': 'This section is about:\n• Feelings that troubled you and how you responded to manage them.\n• Problems weighing on you and how you wisely tried to work through them.\n• Habits or behaviors you want to let go of that have held you back.\n• Changes in character and attitude you long to grow within yourself.',
    },
    'diary_q_asp004': {
      'id': 'Apakah hari ini kau sudah mengelola tubuhmu nyaman, senang dan sehat?',
      'en': 'Have you taken good care of your body to feel comfortable, happy, and healthy today?',
    },
    'diary_d_asp004': {
      'id': 'Bagian ini tentang:\n• Kebiasaan baik yang kau lakukan agar tubuh serta pikiranmu lebih sehat.\n• Hal-hal yang kau lakukan untuk memperbaiki penampilan dengan cara yang sederhana namun membuatmu menjadi menarik dan percaya diri.\n• Daftar musik dan lagu yang kau dengarkan, buku yang kau baca dan film inspiratif yang kau tonton.\n• Jadwal kegiatan, olahraga, belanja dan catatan pengeluaranmu setiap hari.',
      'en': 'This section is about:\n• Good habits you practiced to keep your body and mind healthier.\n• Simple things you did to look after yourself and feel confident.\n• Music or songs you listened to, books you read, and inspiring films you watched.\n• Your daily schedule, exercise, shopping, and spending notes.',
    },
    'diary_q_asp005': {
      'id': 'Apakah hari ini kau sudah menggunakan karuniamu untuk mengembangkan diri?',
      'en': 'Have you used your gifts to grow yourself today?',
    },
    'diary_d_asp005': {
      'id': 'Bagian ini tentang:\n• Jadwal pekerjaan, studi, meeting dan pengingat akan tugas-tugasmu.\n• Hobi, kegiatan yang kau gemari, dan rencana proyek-proyek impianmu.\n• Ide-ide menarik dan kreatif untuk memaksimalkan potensi yang ada dalammu.\n• Usahamu untuk meningkatkan keterampilan dan talentamu.\n• Hal-hal yang kau lakukan dengan bakat dan semua kelebihanmu untuk melayani Tuhan dan sesama.',
      'en': 'This section is about:\n• Work, study, meeting schedules, and reminders of your tasks.\n• Hobbies, favorite activities, and plans for your dream projects.\n• Creative ideas to maximize your potential.\n• Your efforts to improve your skills and talents.\n• Ways you used your talents and strengths to serve God and others.',
    },
    'mood_q_dim001': {
      'id': 'Seberapa cerah hatimu hari ini? Hal kecil apa yang memantik senyummu?',
      'en': 'How bright is your heart today? What small thing sparked your smile?',
    },
    'mood_q_dim002': {
      'id': 'Seberapa damai hening yang kau rasakan? Bagaimana caramu merawat jeda hari ini?',
      'en': 'How peaceful do you feel today? How did you care for your quiet moments?',
    },
    'mood_q_dim003': {
      'id': 'Seberapa utuh perasaanmu hari ini? Pencapaian apa yang sedang kau syukuri?',
      'en': 'How fulfilled do you feel today? What progress are you grateful for?',
    },
    'mood_q_dim004': {
      'id': 'Seberapa penuh tenaga fisik dan batinmu? Apakah tubuhmu sedang meminta istirahat?',
      'en': 'How full is your physical and mental energy? Is your body asking for rest?',
    },
    'mood_q_dim005': {
      'id': 'Seberapa riuh pikiranmu saat ini? Kekhawatiran apa yang sedang melintas?',
      'en': 'How crowded is your mind right now? What worries have crossed your thoughts?',
    },
    'mood_q_dim006': {
      'id': 'Seberapa panas emosimu hari ini? Apa yang sedang mengusik ketenanganmu?',
      'en': 'How intense is your frustration today? What has disturbed your peace?',
    },
    'mood_q_dim007': {
      'id': 'Seberapa berat awan yang memayungi harimu? Adakah hal yang sedang membebanimu?',
      'en': 'How heavy does your day feel? Is there something weighing on your heart?',
    },
  };
}
