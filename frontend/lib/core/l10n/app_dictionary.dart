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
    'home_lihat_detail_mood': {
      'id': 'Lihat Detail Mood',
      'en': 'View Mood Details',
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

    // =========================================================================
    // NAVIGASI BAWAH
    // =========================================================================
    'nav_beranda': {'id': 'Beranda', 'en': 'Home'},
    'nav_diary': {'id': 'Diary', 'en': 'Diary'},
    'nav_konseling': {'id': 'Konseling', 'en': 'Counseling'},
    'nav_profil': {'id': 'Profil', 'en': 'Profile'},
    'nav_jadwal': {'id': 'Jadwal', 'en': 'Schedule'},
    'nav_sesi_klien': {'id': 'Sesi Klien', 'en': 'Sessions'},

    // =========================================================================
    // PROFIL & PENGATURAN (SERVICE & BAHASA)
    // =========================================================================
    'pengaturan_bahasa_sistem_sub': {
      'id': 'Mengikuti pengaturan bahasa perangkat',
      'en': 'Follow your device language setting',
    },
    'pengaturan_bahasa_id_sub': {
      'id': 'Tampilkan teks aplikasi dalam Bahasa Indonesia',
      'en': 'Display app text in Indonesian',
    },
    'pengaturan_bahasa_en_sub': {
      'id': 'Tampilkan teks aplikasi dalam Bahasa Inggris',
      'en': 'Display app text in English',
    },
    'profil_galat_sesi': {
      'id': 'Sesi login tidak ditemukan. Silakan masuk kembali.',
      'en': 'Login session not found. Please sign in again.',
    },
    'profil_galat_sandi_lama': {
      'id': 'Kata sandi lama tidak sesuai.',
      'en': 'Current password is incorrect.',
    },
    'profil_galat_sandi_sama': {
      'id': 'Kata sandi baru tidak boleh sama dengan kata sandi lama.',
      'en': 'New password must be different from your current password.',
    },
    'profil_galat_ganti_sandi': {
      'id': 'Gagal memperbarui kata sandi. Silakan coba lagi.',
      'en': 'Failed to update password. Please try again.',
    },
    'profil_galat_simpan': {
      'id': 'Gagal menyimpan perubahan profil. Silakan coba lagi.',
      'en': 'Failed to save profile changes. Please try again.',
    },

    // =========================================================================
    // PROFIL CLIENT, EDIT PROFIL, SANDI, AVATAR, PENGATURAN & TENTANG
    // =========================================================================
    'profil_judul': {'id': 'Profil', 'en': 'Profile'},
    'profil_foto_sukses': {
      'id': 'Foto profil berhasil diperbarui.',
      'en': 'Profile photo updated successfully.',
    },
    'profil_voucher_judul': {'id': 'Voucher Saya', 'en': 'My Vouchers'},
    'profil_voucher_tersedia': {
      'id': '{count} voucher tersedia',
      'en': '{count} vouchers available',
    },
    'profil_menu_ubah_sandi': {
      'id': 'Ubah Kata Sandi',
      'en': 'Change Password',
    },
    'profil_menu_pengaturan': {'id': 'Pengaturan', 'en': 'Settings'},
    'profil_menu_tentang': {
      'id': 'Tentang Gaya Hidup Teduh',
      'en': 'About Gaya Hidup Teduh',
    },
    'profil_tombol_keluar': {'id': 'Keluar', 'en': 'Sign Out'},
    'profil_keluar_judul': {'id': 'Keluar dari Akun?', 'en': 'Sign Out?'},
    'profil_keluar_pesan': {
      'id': 'Kamu akan keluar dari sesi Gaya Hidup Teduh saat ini dan perlu masuk kembali.',
      'en': 'You will be signed out of your current Gaya Hidup Teduh session and will need to sign in again.',
    },
    'profil_ubah_tombol': {'id': 'Ubah Profil', 'en': 'Edit Profile'},
    'profil_gagal_muat': {
      'id': 'Gagal memuat data profil.',
      'en': 'Failed to load profile data.',
    },
    'profil_perjalanan_judul': {
      'id': 'Perjalanan Teduhku',
      'en': 'My Teduh Journey',
    },
    'profil_perjalanan_streak': {
      'id': '{days} Hari Streak',
      'en': '{days}-Day Streak',
    },
    'profil_perjalanan_desc': {
      'id': 'Pertahankan streakmu dengan mengisi Mood Tracker setiap hari',
      'en': 'Keep your streak going by completing your Mood Tracker every day',
    },
    'profil_stat_diary': {'id': 'Diary', 'en': 'Diary'},
    'profil_stat_checkin': {'id': 'Check-In', 'en': 'Check-Ins'},
    'profil_stat_sesi': {'id': 'Sesi Selesai', 'en': 'Completed'},

    // Pengaturan
    'pengaturan_judul': {'id': 'Pengaturan', 'en': 'Settings'},
    'pengaturan_subjudul': {
      'id': 'Kelola preferensi notifikasi, privasi akun, dan bahasa aplikasi',
      'en':
          'Manage notification preferences, account privacy, and app language',
    },
    'pengaturan_bagian_notif': {'id': 'Notifikasi', 'en': 'Notifications'},
    'pengaturan_notif_mail': {
      'id': 'Notifikasi Mail Konselor',
      'en': 'Counselor Mail Notifications',
    },
    'pengaturan_notif_mail_sub': {
      'id': 'Terima pemberitahuan saat konselor membalas pesan di Mail',
      'en': 'Get notified when a counselor replies to your Mail',
    },
    'pengaturan_notif_pengingat': {
      'id': 'Notifikasi Reminder Harian',
      'en': 'Daily Reminder Notifications',
    },
    'pengaturan_notif_pengingat_sub': {
      'id': 'Pengingat untuk mengisi Mood Tracker dan jadwal sesi konseling',
      'en': 'Reminders to complete your Mood Tracker and counseling schedule',
    },
    'pengaturan_bagian_privasi': {
      'id': 'Email & Privasi',
      'en': 'Email & Privacy',
    },
    'pengaturan_email_promo': {
      'id': 'Email Update & Promo',
      'en': 'Updates & Promo Emails',
    },
    'pengaturan_email_promo_sub': {
      'id': 'Terima informasi fitur baru dan voucher promo melalui email',
      'en': 'Receive news about new features and promo vouchers via email',
    },
    'pengaturan_tampil_email': {
      'id': 'Tampilkan Email ke Konselor',
      'en': 'Show Email to Counselor',
    },
    'pengaturan_tampil_email_sub': {
      'id': 'Izinkan konselor melihat alamat emailmu pada detail sesi',
      'en':
          'Allow your counselor to view your email address in session details',
    },
    'pengaturan_bagian_bahasa': {'id': 'Bahasa Aplikasi', 'en': 'App Language'},
    'pengaturan_galat_simpan': {
      'id': 'Gagal menyimpan pengaturan. Silakan coba lagi.',
      'en': 'Failed to save settings. Please try again.',
    },

    // Edit Profil
    'profil_edit_judul': {'id': 'Ubah Profil', 'en': 'Edit Profile'},
    'profil_edit_simpan': {'id': 'Simpan Perubahan', 'en': 'Save Changes'},
    'profil_edit_menyimpan': {
      'id': 'Menyimpan profil...',
      'en': 'Saving profile...',
    },
    'profil_edit_sukses': {
      'id': 'Perubahan profil berhasil disimpan.',
      'en': 'Profile changes saved successfully.',
    },
    'profil_edit_info_pribadi': {
      'id': 'Informasi Pribadi',
      'en': 'Personal Information',
    },
    'profil_edit_nama_gelar': {
      'id': 'Nama Lengkap & Gelar',
      'en': 'Full Name & Title',
    },
    'profil_edit_hint_nama_gelar': {
      'id': 'Contoh: Clara Elson, Psikolog',
      'en': 'e.g. Clara Elson, Psychologist',
    },
    'profil_edit_info_praktik': {
      'id': 'Informasi Praktik',
      'en': 'Practice Information',
    },
    'profil_edit_profesi': {'id': 'Profesi / Peran', 'en': 'Profession / Role'},
    'profil_edit_hint_profesi': {
      'id': 'Contoh: Psikolog, Counselor, Therapist',
      'en': 'e.g. Psychologist, Counselor, Therapist',
    },
    'profil_edit_spesialisasi': {'id': 'Spesialisasi', 'en': 'Specialization'},
    'profil_edit_hint_spesialisasi': {
      'id': 'Contoh: Mindfulness Specialist',
      'en': 'e.g. Mindfulness Specialist',
    },
    'profil_edit_tarif': {
      'id': 'Tarif Default per Sesi (Rp)',
      'en': 'Default Fee per Session (Rp)',
    },
    'profil_edit_hint_tarif': {'id': 'Contoh: 250000', 'en': 'e.g. 250000'},
    'profil_edit_galat_tarif': {
      'id': 'Masukkan nominal yang valid.',
      'en': 'Please enter a valid amount.',
    },
    'profil_edit_bio': {'id': 'Bio Singkat', 'en': 'Short Bio'},
    'profil_edit_hint_bio': {
      'id': 'Ceritakan pendekatan konseling dan pengalamanmu...',
      'en': 'Describe your counseling approach and experience...',
    },
    'profil_edit_galat_bio': {
      'id': 'Bio singkat wajib diisi.',
      'en': 'Short bio is required.',
    },

    // Ubah Kata Sandi
    'sandi_judul': {'id': 'Ubah Kata Sandi', 'en': 'Change Password'},
    'sandi_subjudul': {
      'id': 'Masukkan kata sandi lama terlebih dahulu, lalu buat kata sandi baru minimal 8 karakter.',
      'en': 'Enter your current password first, then create a new password with at least 8 characters.',
    },
    'sandi_lama_label': {'id': 'Kata Sandi Lama', 'en': 'Current Password'},
    'sandi_lama_hint': {
      'id': 'Masukkan kata sandi saat ini',
      'en': 'Enter your current password',
    },
    'sandi_lama_wajib': {
      'id': 'Kata sandi lama wajib diisi.',
      'en': 'Current password is required.',
    },
    'sandi_baru_label': {'id': 'Kata Sandi Baru', 'en': 'New Password'},
    'sandi_baru_hint': {
      'id': 'Minimal 8 karakter',
      'en': 'Minimum 8 characters',
    },
    'sandi_konfirmasi_label': {
      'id': 'Konfirmasi Kata Sandi Baru',
      'en': 'Confirm New Password',
    },
    'sandi_konfirmasi_hint': {
      'id': 'Ulangi kata sandi baru',
      'en': 'Re-enter your new password',
    },
    'sandi_tombol_simpan': {'id': 'Simpan Kata Sandi', 'en': 'Save Password'},
    'sandi_loading': {
      'id': 'Memperbarui kata sandi...',
      'en': 'Updating password...',
    },
    'sandi_sukses': {
      'id': 'Kata sandi berhasil diperbarui.',
      'en': 'Password updated successfully.',
    },

    // Avatar Selector
    'avatar_ubah_judul': {
      'id': 'Ubah Foto Profil',
      'en': 'Change Profile Photo',
    },
    'avatar_kamera_judul': {
      'id': 'Ambil Foto (Kamera)',
      'en': 'Take Photo (Camera)',
    },
    'avatar_kamera_sub': {
      'id': 'Gunakan kamera perangkat untuk foto baru',
      'en': 'Use your device camera for a new photo',
    },
    'avatar_galeri_judul': {
      'id': 'Pilih dari Galeri',
      'en': 'Choose from Gallery',
    },
    'avatar_galeri_sub': {
      'id': 'Unggah foto dari penyimpanan perangkat',
      'en': 'Upload a photo from your device storage',
    },
    'avatar_petunjuk_preset': {
      'id': 'Ketuk foto untuk Kamera/Galeri, atau pilih preset',
      'en': 'Tap photo for Camera/Gallery, or choose a preset',
    },

    // Tentang Aplikasi
    'tentang_header': {'id': 'Tentang Aplikasi', 'en': 'About App'},
    'tentang_subjudul': {
      'id': 'Ruang digital untuk merawat kesehatan mental dan bertumbuh selangkah demi selangkah.',
      'en': 'A digital space to nurture your mental wellness and grow step by step.',
    },
    'tentang_versi': {'id': 'Versi {version}', 'en': 'Version {version}'},
    'tentang_visi_judul': {'id': 'Visi Kami', 'en': 'Our Vision'},
    'tentang_visi_isi': {
      'id': 'Gaya Hidup Teduh dirancang untuk menemanimu mengenali emosi secara jujur, membangun kebiasaan refleksi diri, dan terhubung dengan pendampingan profesional dalam keseharian.',
      'en': 'Gaya Hidup Teduh is designed to accompany you in recognizing emotions honestly, building daily self-reflection habits, and connecting with professional support.',
    },
    'tentang_pilar_judul': {
      'id': 'Tiga Pilar Utama',
      'en': 'Three Core Pillars',
    },
    'tentang_pilar_1_judul': {
      'id': 'Mood Tracker & Pohon Kehidupan',
      'en': 'Mood Tracker & Tree of Life',
    },
    'tentang_pilar_1_desc': {
      'id': 'Pantau 7 dimensi emosimu setiap hari dan rawat pertumbuhan Pohon Kehidupan melalui kebiasaan check-in yang konsisten.',
      'en': 'Track your 7 emotional dimensions daily and nurture your Tree of Life through consistent check-ins.',
    },
    'tentang_pilar_2_judul': {
      'id': 'Me & My Everyday Story',
      'en': 'Me & My Everyday Story',
    },
    'tentang_pilar_2_desc': {
      'id': 'Ruang diary pribadi yang aman untuk merefleksikan keseharianmu melalui 5 aspek kehidupan (God, Beloved, Feeling, Lifestyle, Passion).',
      'en': 'A safe personal diary space to reflect on your daily life through 5 life aspects (God, Beloved, Feeling, Lifestyle, Passion).',
    },
    'tentang_pilar_3_judul': {
      'id': 'Konseling Profesional',
      'en': 'Professional Counseling',
    },
    'tentang_pilar_3_desc': {
      'id': 'Terhubung langsung dengan konselor dan psikolog terpercaya melalui sesi daring terjadwal, catatan perkembangan, dan Mail terpadu.',
      'en': 'Connect directly with trusted counselors and psychologists through scheduled online sessions, progress notes, and integrated Mail.',
    },

    'avatar_mengunggah': {
      'id': 'Mengunggah foto profil...',
      'en': 'Uploading profile photo...',
    },
    'avatar_galat_unggah': {
      'id': 'Gagal mengunggah foto profil. Pastikan koneksi stabil dan ukuran foto maksimal 2 MB.',
      'en': 'Failed to upload profile photo. Check your connection and keep file size under 2 MB.',
    },
    'avatar_galat_ukuran': {
      'id': 'Ukuran foto melebihi batas maksimal 2 MB.',
      'en': 'Photo size exceeds the 2 MB maximum limit.',
    },
    'avatar_galat_ambil': {
      'id': 'Gagal mengambil gambar dari perangkat.',
      'en': 'Failed to pick image from device.',
    },

    // =========================================================================
    // RIWAYAT MOOD, LEVEL MOOD & KALENDER STRIP
    // =========================================================================
    'mood_riwayat_judul': {'id': 'Riwayat Mood', 'en': 'Mood History'},
    'mood_riwayat_subjudul': {
      'id': 'Telusuri jejak suasana hati dan perkembangan harianmu',
      'en': 'Explore your mood trail and daily emotional progress',
    },
    'mood_pill_status': {'id': 'Mood: {level}', 'en': 'Mood: {level}'},
    'mood_belum_checkin_pill': {'id': 'Belum Check-In', 'en': 'Not Checked In'},
    'mood_belum_checkin_judul': {
      'id': 'Belum ada Check-In',
      'en': 'No Check-In Yet',
    },
    'mood_belum_checkin_desc': {
      'id': 'Tidak ada catatan suasana hati yang tersimpan pada tanggal ini.',
      'en': 'No mood check-in was saved on this date.',
    },
    'mood_streak_hari': {'id': '{days} Hari Streak', 'en': '{days}-Day Streak'},
    'mood_streak_progres': {
      'id': '{current}/{target} hr',
      'en': '{current}/{target}d',
    },
    'mood_streak_mulai': {
      'id': 'Mulai Siram Tunasmu Hari Ini',
      'en': 'Start Watering Your Sprout Today',
    },
    'mood_streak_tahap_1': {
      'id': 'Tahap 1: Tunas Harapan',
      'en': 'Stage 1: Sprout of Hope',
    },
    'mood_streak_tahap_2': {
      'id': 'Tahap 2: Pohon Muda',
      'en': 'Stage 2: Young Tree',
    },
    'mood_streak_tahap_3': {
      'id': 'Tahap 3: Pohon Rindang',
      'en': 'Stage 3: Leafy Tree',
    },
    'mood_streak_tahap_4': {
      'id': 'Tahap 4: Pohon Bercahaya',
      'en': 'Stage 4: Radiant Tree',
    },
    'mood_level_sangat_rendah': {'id': 'Sangat Rendah', 'en': 'Very Low'},
    'mood_level_rendah': {'id': 'Rendah', 'en': 'Low'},
    'mood_level_seimbang': {'id': 'Seimbang', 'en': 'Balanced'},
    'mood_level_baik': {'id': 'Baik', 'en': 'Good'},
    'mood_level_sangat_baik': {'id': 'Sangat Baik', 'en': 'Very Good'},
    'mood_analisis_per_dimensi': {
      'id': 'Analisis per Dimensi',
      'en': 'Analysis by Dimension',
    },
    'mood_analisis_saran': {
      'id': 'Saran: {suggestion}',
      'en': 'Suggestion: {suggestion}',
    },
    'mood_detail_emosi': {
      'id': 'Detail {count} Emosi',
      'en': '{count} Emotion Details',
    },
    'mood_keseimbangan_hari_ini': {
      'id': 'Keseimbangan Hari Ini: {score} / {max}',
      'en': "Today's Balance: {score} / {max}",
    },
    'kalender_tombol': {'id': 'Kalender', 'en': 'Calendar'},
    'kalender_hari_sebelumnya': {'id': 'Hari Sebelumnya', 'en': 'Previous Day'},
    'kalender_hari_berikutnya': {'id': 'Hari Berikutnya', 'en': 'Next Day'},

    // =========================================================================
    // NOTIFIKASI (HALAMAN LENGKAP & KATEGORI)
    // =========================================================================
    'notif_subjudul': {
      'id': 'Pembaruan sesi konseling, pesan masuk, dan progres harianmu',
      'en': 'Updates on counseling sessions, incoming mail, and daily progress',
    },
    'notif_kat_mail': {'id': 'Pesan Konselor', 'en': 'Counselor Mail'},
    'notif_kat_konseling': {
      'id': 'Jadwal Konseling',
      'en': 'Counseling Schedule',
    },
    'notif_kat_streak': {'id': 'Pohon Kehidupan', 'en': 'Tree of Life'},
    'notif_kat_voucher': {'id': 'Voucher Baru', 'en': 'New Voucher'},
    'notif_filter_semua': {'id': 'Semua', 'en': 'All'},
    'notif_tandai_semua_dibaca': {
      'id': 'Tandai Semua Dibaca',
      'en': 'Mark All as Read',
    },
    'notif_hapus_semua_dibaca': {
      'id': 'Hapus yang Sudah Dibaca',
      'en': 'Delete Read Notifications',
    },
    'notif_hapus_dibaca_judul': {
      'id': 'Hapus Notifikasi Dibaca?',
      'en': 'Delete Read Notifications?',
    },
    'notif_hapus_dibaca_pesan': {
      'id': 'Semua notifikasi yang sudah dibaca akan dihapus dari daftar notifikasimu.',
      'en': 'All notifications you have already read will be removed from your list.',
    },
    'notif_hapus_konfirmasi': {'id': 'Hapus', 'en': 'Delete'},
    'notif_kosong_judul': {
      'id': 'Belum ada notifikasi',
      'en': 'No notifications yet',
    },
    'notif_kosong_desc': {
      'id': 'Belum ada notifikasi pada kategori ini.',
      'en': 'There are no notifications in this category yet.',
    },
    'notif_galat_aksi': {
      'id': 'Gagal memperbarui notifikasi. Silakan coba lagi.',
      'en': 'Failed to update notification. Please try again.',
    },

    // =========================================================================
    // VOUCHER CLIENT
    // =========================================================================
    'voucher_subjudul': {
      'id': 'Gunakan voucher potongan untuk sesi konseling berikutnya',
      'en': 'Apply discount vouchers for your next counseling session',
    },
    'voucher_tab_tersedia': {
      'id': 'Tersedia ({count})',
      'en': 'Available ({count})',
    },
    'voucher_tab_riwayat': {
      'id': 'Riwayat ({count})',
      'en': 'History ({count})',
    },
    'voucher_kosong_tersedia_judul': {
      'id': 'Belum ada voucher tersedia',
      'en': 'No vouchers available',
    },
    'voucher_kosong_tersedia_desc': {
      'id': 'Selesaikan pencapaian harian untuk mendapatkan voucher potongan konseling.',
      'en': 'Complete daily milestones to earn counseling discount vouchers.',
    },
    'voucher_kosong_riwayat_judul': {
      'id': 'Belum ada riwayat voucher',
      'en': 'No voucher history yet',
    },
    'voucher_kosong_riwayat_desc': {
      'id': 'Voucher yang sudah dipakai atau kedaluwarsa akan tampil di sini.',
      'en': 'Used or expired vouchers will appear here.',
    },
    'voucher_dipilih_snackbar': {
      'id': 'Voucher "{code}" dipilih untuk sesi konseling.',
      'en': 'Voucher "{code}" selected for your counseling session.',
    },
    'voucher_berlaku_hingga': {
      'id': 'Berlaku hingga {date}',
      'en': 'Valid until {date}',
    },
    'voucher_tanpa_batas': {
      'id': 'Berlaku tanpa batas waktu',
      'en': 'No expiration date',
    },
    'voucher_badge_gratis': {
      'id': 'Gratis\n{count} Sesi',
      'en': 'Free\n{count} Session',
    },
    'voucher_tombol_pakai': {'id': 'Pakai', 'en': 'Use'},
    'voucher_status_terpakai': {'id': 'Terpakai', 'en': 'Used'},
    'voucher_status_kedaluwarsa': {'id': 'Kedaluwarsa', 'en': 'Expired'},
    'voucher_status_nonaktif': {'id': 'Tidak Aktif', 'en': 'Inactive'},
    'voucher_galat_muat': {
      'id': 'Gagal memuat daftar voucher.',
      'en': 'Failed to load vouchers.',
    },

    // =========================================================================
    // BOOKING & DAFTAR KONSELOR (CLIENT)
    // =========================================================================
    'booking_judul': {'id': 'Pilih Konselor', 'en': 'Counselors'},
    'booking_subjudul': {
      'id': 'Pilih tanggal dan jadwal konselor minimal 24 jam sebelum sesi',
      'en': 'Choose a date and counselor slot at least 24 hours before the session',
    },
    'booking_pilih_tanggal': {
      'id': 'Pilih Tanggal Sesi',
      'en': 'Select Session Date',
    },
    'booking_filter_spesialisasi': {
      'id': 'Filter Spesialisasi Konselor',
      'en': 'Filter Counselor Specialty',
    },
    'booking_semua_spesialisasi': {
      'id': 'Semua Spesialisasi',
      'en': 'All Specialties',
    },
    'booking_hint_cari': {
      'id': 'Cari nama konselor...',
      'en': 'Search counselor name...',
    },
    'booking_filter_aktif': {'id': 'Filter', 'en': 'Filter'},
    'booking_terpilih': {'id': 'Terpilih: {name}', 'en': 'Selected: {name}'},
    'booking_booked': {'id': 'Terpesan', 'en': 'Booked'},
    'booking_kosong_judul': {
      'id': 'Konselor tidak ditemukan',
      'en': 'No counselors found',
    },
    'booking_kosong_desc': {
      'id': 'Tidak ada jadwal tersedia. Coba pilih tanggal lain, ubah kata kunci, atau reset filter.',
      'en': 'No schedules available. Try another date, change the keyword, or reset filters.',
    },
    'booking_galat_muat': {
      'id': 'Gagal memuat daftar konselor.',
      'en': 'Failed to load counselors.',
    },
    'booking_sesi_dipilih': {
      'id': '{count} Sesi Dipilih',
      'en': '{count} Session(s) Chosen',
    },
    'booking_tombol_pesan': {
      'id': 'Lanjut ke Pembayaran',
      'en': 'Book Appointment',
    },
    'booking_lihat_profil': {'id': 'Lihat Profil', 'en': 'View Profile'},
    'booking_slot_kosong_ringkas': {
      'id': 'Tidak ada slot tersedia (< 24 jam sebelum sesi)',
      'en': 'No slots available (< 24 hours before session)',
    },
    'booking_profil_judul': {
      'id': 'Profil Konselor',
      'en': 'Counselor Profile',
    },
    'booking_terverifikasi': {'id': 'Terverifikasi', 'en': 'Verified'},
    'booking_ulasan_count': {'id': '{count} Ulasan', 'en': '{count} Reviews'},
    'booking_tentang_konselor': {
      'id': 'Tentang Konselor',
      'en': 'About Counselor',
    },
    'booking_pilih_waktu': {'id': 'Pilih Waktu', 'en': 'Choose Time'},
    'booking_terkunci_konselor_lain': {
      'id': 'Kamu sedang memilih sesi bersama {name}. Selesaikan atau hapus pilihan tersebut untuk memesan konselor ini.',
      'en': 'You currently have slots selected with {name}. Complete or remove them to book this counselor.',
    },
    'booking_slot_kosong_profil': {
      'id': 'Tidak ada slot tersedia pada tanggal ini (< 24 jam sebelum sesi).',
      'en': 'No slots available on this date (< 24 hours before session).',
    },
    'booking_ulasan_kosong': {
      'id': 'Belum ada ulasan dari klien untuk konselor ini.',
      'en': 'No client reviews for this counselor yet.',
    },
    'kalender_bulan_sebelumnya': {
      'id': 'Bulan Sebelumnya',
      'en': 'Previous Month',
    },
    'kalender_bulan_berikutnya': {'id': 'Bulan Berikutnya', 'en': 'Next Month'},

    // =========================================================================
    // CHECKOUT & PAYMENT GATEWAY (CLIENT)
    // =========================================================================
    'checkout_judul': {'id': 'Checkout', 'en': 'Checkout'},
    'checkout_subjudul': {
      'id': 'Periksa kembali jadwal sesi dan pilih metode pembayaranmu',
      'en': 'Review your session schedule and choose your payment method',
    },
    'checkout_loading': {
      'id': 'Menyiapkan pembayaran...',
      'en': 'Preparing payment...',
    },
    'checkout_tombol_bayar': {
      'id': 'Lanjut ke Pembayaran',
      'en': 'Proceed to Payment',
    },
    'checkout_tombol_konfirmasi_gratis': {
      'id': 'Konfirmasi Sesi Gratis',
      'en': 'Confirm Free Session',
    },
    'checkout_batal_tombol': {'id': 'Batalkan Pesanan', 'en': 'Cancel Order'},
    'checkout_batal_judul': {
      'id': 'Batalkan Pesanan Konseling?',
      'en': 'Cancel Counseling Order?',
    },
    'checkout_batal_pesan': {
      'id': 'Pesanan {id} akan dibatalkan dan jadwal yang dipilih akan dilepaskan.',
      'en': 'Order {id} will be cancelled and the selected schedule will be released.',
    },
    'checkout_galat_slot': {
      'id': 'Slot jadwal sudah tidak tersedia. Silakan pilih jadwal lain.',
      'en': 'This schedule slot is no longer available. Please choose another slot.',
    },
    'checkout_galat_proses': {
      'id': 'Gagal memproses pesanan. Silakan coba lagi.',
      'en': 'Failed to process your order. Please try again.',
    },

    // Payment Gateway
    'payment_judul': {'id': 'Pembayaran', 'en': 'Payment'},
    'payment_subjudul': {
      'id': 'Selesaikan pembayaran sesuai metode yang dipilih',
      'en': 'Complete your payment using the selected method',
    },
    'payment_batas_waktu': {
      'id': 'Batas waktu {time}',
      'en': 'Time limit {time}',
    },
    'payment_loading': {
      'id': 'Memeriksa status pembayaran...',
      'en': 'Checking payment status...',
    },
    'payment_tombol_cek': {
      'id': 'Cek Status Pembayaran',
      'en': 'Check Payment Status',
    },
    'payment_sukses': {
      'id': 'Pembayaran terverifikasi! Sesi konselingmu telah terjadwal.',
      'en': 'Payment verified! Your counseling session is now scheduled.',
    },
    'payment_galat_verifikasi': {
      'id': 'Gagal memverifikasi pembayaran. Silakan coba lagi.',
      'en': 'Failed to verify payment. Please try again.',
    },
    'payment_va_label': {
      'id': 'Nomor Virtual Account',
      'en': 'Virtual Account Number',
    },
    'payment_va_salin_label': {'id': 'Nomor VA', 'en': 'VA Number'},
    'payment_nominal_salin_label': {
      'id': 'Nominal pembayaran',
      'en': 'Payment amount',
    },
    'payment_salin_tombol': {'id': 'Salin', 'en': 'Copy'},
    'payment_salin_tooltip': {'id': 'Salin nominal', 'en': 'Copy amount'},
    'payment_salin_sukses': {
      'id': '{label} berhasil disalin.',
      'en': '{label} copied to clipboard.',
    },
    'payment_total_label': {'id': 'Total Pembayaran', 'en': 'Total Payment'},
    'payment_unduh_qris': {'id': 'Unduh QRIS', 'en': 'Download QRIS'},
    'payment_unduh_qris_sukses': {
      'id': 'Kode QRIS berhasil disimpan ke galeri.',
      'en': 'QRIS code saved to gallery.',
    },
    'payment_cara_bayar': {'id': 'Cara Pembayaran', 'en': 'How to Pay'},
    'payment_step_qris_1': {
      'id': '1. Buka aplikasi e-wallet atau mobile banking Anda (GoPay, OVO, DANA, BCA, dll).',
      'en': '1. Open your e-wallet or mobile banking app (GoPay, OVO, DANA, BCA, etc.).',
    },
    'payment_step_qris_2': {
      'id': '2. Pindai kode QRIS di atas atau unggah gambar QR dari galeri.',
      'en': '2. Scan the QRIS code above or upload the QR image from your gallery.',
    },
    'payment_step_qris_3': {
      'id': '3. Pastikan nominal dan nama penerima GAYA HIDUP TEDUH sudah sesuai.',
      'en': '3. Make sure the amount and merchant name GAYA HIDUP TEDUH match.',
    },
    'payment_step_qris_4': {
      'id': '4. Masukkan PIN dan selesaikan transaksi.',
      'en': '4. Enter your PIN and complete the transaction.',
    },
    'payment_step_qris_5': {
      'id': '5. Tekan tombol "Cek Status Pembayaran" untuk memperbarui status sesi Anda.',
      'en': '5. Tap "Check Payment Status" to update your session status.',
    },
    'payment_step_bca_1': {
      'id': '1. Buka aplikasi mobile banking BCA Anda.',
      'en': '1. Open your BCA mobile banking app.',
    },
    'payment_step_bca_2': {
      'id': '2. Pilih menu "Transfer > BCA Virtual Account".',
      'en': '2. Select "Transfer > BCA Virtual Account".',
    },
    'payment_step_bca_3': {
      'id': '3. Masukkan nomor Virtual Account: 8077 0812 3456 7890.',
      'en': '3. Enter Virtual Account number: 8077 0812 3456 7890.',
    },
    'payment_step_bca_4': {
      'id': '4. Periksa ulang nominal pembayaran.',
      'en': '4. Double-check the payment amount.',
    },
    'payment_step_bca_5': {
      'id': '5. Masukkan PIN dan selesaikan transaksi.',
      'en': '5. Enter your PIN and complete the transaction.',
    },
    'payment_step_bca_6': {
      'id': '6. Tekan tombol "Cek Status Pembayaran" untuk memperbarui status sesi Anda.',
      'en': '6. Tap "Check Payment Status" to update your session status.',
    },

    // =========================================================================
    // SESI KONSELING, DETAIL SESI & CATATAN KONSELOR (CLIENT)
    // =========================================================================
    'konseling_status_pending': {
      'id': 'Menunggu Pembayaran',
      'en': 'Pending Payment',
    },
    'konseling_status_scheduled': {'id': 'Terjadwal', 'en': 'Scheduled'},
    'konseling_status_completed': {'id': 'Selesai', 'en': 'Completed'},
    'konseling_status_cancelled': {'id': 'Dibatalkan', 'en': 'Cancelled'},
    'konseling_subjudul': {
      'id': 'Ruang aman untuk bercerita dan bertumbuh\nbersama konselor profesional',
      'en': 'A safe space to share and grow\nwith professional counselors',
    },
    'konseling_tombol_pesan_baru': {
      'id': 'Pesan Sesi Baru',
      'en': 'Book New Session',
    },
    'konseling_tab_aktif': {'id': 'Sesi Aktif', 'en': 'Ongoing Sessions'},
    'konseling_tab_riwayat': {'id': 'Riwayat Sesi', 'en': 'Session History'},
    'konseling_kosong_semua_judul': {
      'id': 'Belum ada riwayat sesi',
      'en': 'No counseling sessions yet',
    },
    'konseling_kosong_semua_desc': {
      'id': 'Ketuk tombol "Pesan Sesi Baru" di atas untuk menjadwalkan sesi konseling pertamamu.',
      'en': 'Tap "Book New Session" above to schedule your first counseling session.',
    },
    'konseling_kosong_aktif_judul': {
      'id': 'Tidak ada sesi aktif',
      'en': 'No ongoing sessions',
    },
    'konseling_kosong_aktif_desc': {
      'id': 'Kamu belum memiliki sesi terjadwal atau menunggu pembayaran saat ini.',
      'en': 'You have no scheduled or pending payment sessions right now.',
    },
    'konseling_kosong_riwayat_judul': {
      'id': 'Belum ada riwayat sesi',
      'en': 'No session history yet',
    },
    'konseling_kosong_riwayat_desc': {
      'id': 'Sesi konseling yang telah selesai atau dibatalkan akan muncul di sini.',
      'en': 'Completed or cancelled counseling sessions will appear here.',
    },
    'konseling_galat_muat': {
      'id': 'Gagal memuat daftar sesi konseling.',
      'en': 'Failed to load counseling sessions.',
    },
    'konseling_paket_judul': {
      'id': 'Paket {count} Sesi Konseling',
      'en': '{count}-Session Counseling Bundle',
    },
    'konseling_paket_total': {'id': 'Total: {amount}', 'en': 'Total: {amount}'},
    'konseling_paket_lanjut': {
      'id': 'Lanjutkan Checkout',
      'en': 'Continue to Checkout',
    },

    // Detail Sesi
    'konseling_detail_judul': {'id': 'Detail Sesi', 'en': 'Session Details'},
    'konseling_detail_memproses': {
      'id': 'Memproses sesi...',
      'en': 'Processing session...',
    },
    'konseling_detail_selesaikan_bayar': {
      'id': 'Selesaikan Pembayaran',
      'en': 'Complete Payment',
    },
    'konseling_detail_gabung_meet': {
      'id': 'Gabung Online Meet',
      'en': 'Join Online Meet',
    },
    'konseling_detail_link_belum_ada': {
      'id': 'Link belum tersedia',
      'en': 'Link not available yet',
    },
    'konseling_detail_link_disalin': {
      'id': 'Link Online Meet berhasil disalin.',
      'en': 'Online Meet link copied.',
    },
    'konseling_detail_ruang_judul': {
      'id': 'Ruang Konseling Online',
      'en': 'Online Counseling Room',
    },
    'konseling_detail_ruang_desc': {
      'id': 'Gunakan tautan di bawah ini untuk bergabung ke ruang konseling online bersama konselormu:',
      'en': 'Use the link below to join your online counseling room with your counselor:',
    },
    'konseling_detail_salin_link': {'id': 'Salin Link', 'en': 'Copy Link'},
    'konseling_detail_buka_link': {'id': 'Buka', 'en': 'Open'},
    'konseling_detail_membuka_link': {
      'id': 'Membuka {url}...',
      'en': 'Opening {url}...',
    },
    'konseling_detail_layanan': {
      'id': 'Layanan Sesi',
      'en': 'Session Services',
    },
    'konseling_detail_mail': {'id': 'Mail', 'en': 'Mail'},
    'konseling_detail_catatan': {
      'id': 'Catatan Konselor',
      'en': 'Counselor Notes',
    },
    'konseling_detail_rincian_bayar': {
      'id': 'Rincian Pembayaran',
      'en': 'Payment Details',
    },
    'konseling_detail_biaya_sesi': {'id': 'Biaya Sesi', 'en': 'Session Fee'},
    'konseling_detail_total': {'id': 'Total Biaya', 'en': 'Total Amount'},
    'konseling_detail_batal_tombol': {
      'id': 'Batalkan Sesi',
      'en': 'Cancel Session',
    },
    'konseling_detail_batal_judul': {
      'id': 'Batalkan Sesi Konseling?',
      'en': 'Cancel Counseling Session?',
    },
    'konseling_detail_batal_pesan': {
      'id': 'Sesi {id} bersama {name} akan dibatalkan.',
      'en': 'Session {id} with {name} will be cancelled.',
    },
    'konseling_detail_batal_sukses': {
      'id': 'Sesi konseling berhasil dibatalkan.',
      'en': 'Counseling session cancelled successfully.',
    },
    'konseling_detail_ulasan_judul': {
      'id': 'Beri Ulasan Sesi Ini',
      'en': 'Rate & Review This Session',
    },
    'konseling_detail_ulasan_wajib': {
      'id': 'Tuliskan ulasan singkatmu terlebih dahulu.',
      'en': 'Please write a short review first.',
    },
    'konseling_detail_ulasan_tombol': {
      'id': 'Kirim Ulasan',
      'en': 'Submit Review',
    },
    'konseling_detail_ulasan_sukses': {
      'id': 'Terima kasih! Ulasanmu berhasil disimpan.',
      'en': 'Thank you! Your review has been saved.',
    },
    'konseling_detail_galat_aksi': {
      'id': 'Gagal memproses permintaan. Silakan coba lagi.',
      'en': 'Failed to process request. Please try again.',
    },

    // Catatan Konselor
    'konseling_catatan_jumlah': {
      'id': '{count} Catatan Konselor',
      'en': '{count} Counselor Notes',
    },
    'konseling_catatan_kosong_judul': {
      'id': 'Belum ada catatan',
      'en': 'No notes yet',
    },
    'konseling_catatan_kosong_desc': {
      'id': 'Belum ada catatan dari konselor untuk sesi ini.',
      'en': 'There are no counselor notes for this session yet.',
    },

    // =========================================================================
    // MAILBOX (CLIENT & COUNSELOR)
    // =========================================================================
    'mail_kosong_readonly_judul': {
      'id': 'Tidak ada riwayat pesan',
      'en': 'No message history',
    },
    'mail_kosong_readonly_desc': {
      'id': 'Masa pengiriman pesan untuk sesi ini telah berakhir.',
      'en': 'The messaging window for this session has ended.',
    },
    'mail_kosong_aktif_judul': {
      'id': 'Mulai percakapan',
      'en': 'Start a conversation',
    },
    'mail_kosong_aktif_desc': {
      'id': 'Kirim pesan atau lampiran pendukung untuk berdiskusi sebelum maupun sesudah sesi.',
      'en': 'Send a message or supporting attachment to discuss before or after your session.',
    },
    'mail_readonly_banner': {
      'id': 'Sesi telah berakhir lebih dari 48 jam. Riwayat pesan tetap dapat dibaca, namun pengiriman pesan baru telah ditutup.',
      'en': 'This session ended more than 48 hours ago. Message history remains readable, but sending new messages is closed.',
    },
    'mail_hint_pesan': {'id': 'Tulis pesan...', 'en': 'Write a message...'},
    'mail_lampirkan_tooltip': {
      'id': 'Lampirkan Gambar (Maks. 2 MB)',
      'en': 'Attach Image (Max. 2 MB)',
    },
    'mail_lampiran_penuh_tooltip': {
      'id': 'Batas maksimal {max} file tercapai',
      'en': 'Maximum limit of {max} files reached',
    },
    'mail_kirim_tooltip': {'id': 'Kirim Pesan', 'en': 'Send Message'},
    'mail_info_lampiran': {
      'id': 'Maks. {max} file (2 MB/file) • {count}/{max}',
      'en': 'Max. {max} files (2 MB/file) • {count}/{max}',
    },
    'mail_galat_maks_file': {
      'id': 'Maksimal {max} file lampiran dalam sekali pengiriman.',
      'en': 'Maximum {max} attachments per message.',
    },
    'mail_galat_ukuran': {
      'id': 'Ukuran file melebihi batas maksimal 2 MB.',
      'en': 'File size exceeds the 2 MB maximum limit.',
    },
    'mail_galat_ambil_file': {
      'id': 'Gagal mengambil file dari perangkat.',
      'en': 'Failed to pick file from device.',
    },
    'mail_galat_muat': {
      'id': 'Gagal memuat percakapan.',
      'en': 'Failed to load messages.',
    },
    'mail_galat_kirim': {
      'id': 'Gagal mengirim pesan. Silakan coba lagi.',
      'en': 'Failed to send message. Please try again.',
    },
    'mail_pilih_lampiran_judul': {
      'id': 'Tambah Lampiran',
      'en': 'Add Attachment',
    },
    'mail_lampiran_kamera': {
      'id': 'Ambil Foto (Kamera)',
      'en': 'Take Photo (Camera)',
    },
    'mail_lampiran_galeri': {
      'id': 'Pilih dari Galeri',
      'en': 'Choose from Gallery',
    },
    'mail_dokumen_label': {'id': 'Dokumen', 'en': 'Document'},
    'mail_lampiran_tutup': {'id': 'Tutup', 'en': 'Close'},
    'mail_lampiran_salin_link': {'id': 'Salin Tautan', 'en': 'Copy Link'},
    'mail_lampiran_link_disalin': {
      'id': 'Tautan lampiran berhasil disalin.',
      'en': 'Attachment link copied.',
    },
    'mail_lampiran_belum_tersedia': {
      'id': 'Berkas lampiran tidak tersedia di penyimpanan.',
      'en': 'Attachment file is not available in storage.',
    },
    'mail_session_id': {'id': 'ID Sesi: {id}', 'en': 'Session ID: {id}'},

    // =========================================================================
    // ACHIEVEMENTS (GAMIFIKASI CLIENT)
    // =========================================================================
    'profil_pencapaian_judul': {
      'id': 'Pencapaian Saya',
      'en': 'My Achievements',
    },
    'profil_pencapaian_ringkas': {
      'id': '{unlocked} dari {total} lencana diraih',
      'en': '{unlocked} of {total} badges unlocked',
    },
    'ach_judul': {'id': 'Pencapaian', 'en': 'Achievements'},
    'ach_subjudul': {
      'id': 'Setiap langkah kecil merawat diri layak dirayakan.',
      'en':
          'Every small step in caring for yourself deserves to be celebrated.',
    },
    'ach_progres_label': {
      'id': '{unlocked} dari {total} lencana terbuka',
      'en': '{unlocked} of {total} badges unlocked',
    },
    'ach_filter_semua': {'id': 'Semua', 'en': 'All'},
    'ach_filter_mood': {'id': 'Pohon Kehidupan', 'en': 'Life Tree'},
    'ach_filter_diary': {'id': 'Diary', 'en': 'Diary'},
    'ach_status_diraih': {'id': 'Diraih • {date}', 'en': 'Unlocked • {date}'},
    'ach_status_terkunci': {'id': 'Terkunci', 'en': 'Locked'},
    'ach_hadiah_label': {'id': 'Hadiah: {title}', 'en': 'Reward: {title}'},
    'ach_progres_hari': {
      'id': '{current}/{target} hari',
      'en': '{current}/{target} days',
    },
    'ach_progres_diary': {
      'id': '{current}/{target} diary',
      'en': '{current}/{target} diaries',
    },
    'ach_kosong_judul': {
      'id': 'Belum ada pencapaian',
      'en': 'No achievements yet',
    },
    'ach_kosong_desc': {
      'id': 'Mulai check-in mood atau menulis diary untuk membuka lencana pertamamu.',
      'en': 'Start checking in your mood or writing a diary to unlock your first badge.',
    },
    'ach_galat_muat': {
      'id': 'Gagal memuat daftar pencapaian.',
      'en': 'Failed to load achievements.',
    },
    // Terjemahan 6 Master Lencana (fallback otomatis ke teks DB jika ada lencana baru)
    'ach_name_ach001': {'id': 'Tunas Ketenangan', 'en': 'Calm Sprout'},
    'ach_desc_ach001': {
      'id': 'Menjaga konsistensi Pohon Kehidupan selama 7 hari berturut-turut.',
      'en': 'Maintain your Life Tree streak for 7 consecutive days.',
    },
    'ach_name_ach002': {'id': 'Pohon Rindang', 'en': 'Flourishing Tree'},
    'ach_desc_ach002': {
      'id':
          'Menjaga konsistensi Pohon Kehidupan selama 14 hari berturut-turut.',
      'en': 'Maintain your Life Tree streak for 14 consecutive days.',
    },
    'ach_name_ach003': {
      'id': 'Pohon Kehidupan Bercahaya',
      'en': 'Radiant Tree of Life',
    },
    'ach_desc_ach003': {
      'id':
          'Menjaga streak check-in mood harian selama 30 hari berturut-turut.',
      'en': 'Maintain your daily mood check-in streak for 30 consecutive days.',
    },
    'ach_name_ach004': {'id': 'Penulis Konsisten', 'en': 'Consistent Writer'},
    'ach_desc_ach004': {
      'id': 'Menyelesaikan 7 catatan Me & My Everyday Story.',
      'en': 'Complete 7 Me & My Everyday Story diary entries.',
    },
    'ach_name_ach005': {'id': 'Perawat Refleksi', 'en': 'Reflection Keeper'},
    'ach_desc_ach005': {
      'id': 'Menyelesaikan 14 catatan Me & My Everyday Story.',
      'en': 'Complete 14 Me & My Everyday Story diary entries.',
    },
    'ach_name_ach006': {
      'id': 'Penjaga Kisah Harian',
      'en': 'Everyday Story Guardian',
    },
    'ach_desc_ach006': {
      'id': 'Menyelesaikan 30 catatan Me & My Everyday Story.',
      'en': 'Complete 30 Me & My Everyday Story diary entries.',
    },

    // =========================================================================
    // POV COUNSELOR — DASHBOARD, SESI & DETAIL KLIEN
    // =========================================================================
    'konselor_portal': {'id': 'Portal Konselor', 'en': 'Counselor Portal'},
    'konselor_label_default': {'id': 'Konselor', 'en': 'Counselor'},
    'konselor_klien_label': {'id': 'Klien', 'en': 'Client'},
    'konselor_pengingat_judul': {'id': 'Pengingat', 'en': 'Reminders'},
    'konselor_pengingat_subjudul': {
      'id':
          'Sesi yang segera dimulai, pesan belum dibaca, atau catatan tertunda',
      'en': 'Upcoming sessions, unread messages, or pending session notes',
    },
    'konselor_pengingat_beres_judul': {
      'id': 'Semua pengingat beres',
      'en': 'All caught up',
    },
    'konselor_pengingat_beres_desc': {
      'id': 'Tidak ada sesi mendesak, pesan tertunda, maupun catatan yang belum diisi.',
      'en': 'No urgent sessions, unread messages, or pending notes right now.',
    },
    'konselor_pengingat_mulai': {
      'id': 'Sesi dimulai dalam {time}',
      'en': 'Session starts in {time}',
    },
    'konselor_pengingat_berlangsung': {
      'id': 'Sesi sedang berlangsung sekarang',
      'en': 'Session is currently in progress',
    },
    'konselor_pengingat_mail': {
      'id': '{count} pesan mail klien belum terbaca',
      'en': '{count} unread client mail message(s)',
    },
    'konselor_pengingat_catatan': {
      'id': 'Catatan konselor belum diberikan',
      'en': 'Counselor notes have not been added yet',
    },
    'konselor_countdown_1_menit': {'id': '1 menit lagi', 'en': '1 minute'},
    'konselor_countdown_jam_menit': {
      'id': '{hours} jam {minutes} menit lagi',
      'en': '{hours}h {minutes}m',
    },
    'konselor_countdown_jam': {'id': '{hours} jam lagi', 'en': '{hours}h'},
    'konselor_countdown_menit': {
      'id': '{minutes} menit lagi',
      'en': '{minutes}m',
    },
    'konselor_galat_muat_dashboard': {
      'id': 'Gagal memuat data beranda konselor.',
      'en': 'Failed to load counselor dashboard.',
    },
    'konselor_sesi_judul': {
      'id': 'Sesi Konseling Klien',
      'en': 'Client Counseling Sessions',
    },
    'konselor_filter_terjadwal': {'id': 'Terjadwal', 'en': 'Scheduled'},
    'konselor_filter_selesai': {'id': 'Selesai', 'en': 'Completed'},
    'konselor_filter_semua': {'id': 'Semua', 'en': 'All'},
    'konselor_sesi_kosong': {
      'id': 'Tidak ada sesi pada kategori ini.',
      'en': 'No sessions in this category.',
    },
    'konselor_galat_muat_sesi': {
      'id': 'Gagal memuat daftar sesi klien.',
      'en': 'Failed to load client sessions.',
    },
    'konselor_tombol_pesan': {'id': 'Pesan', 'en': 'Mail'},
    'konselor_tombol_lihat_klien': {'id': 'Lihat Klien', 'en': 'View Client'},
    'konselor_detail_judul': {
      'id': 'Detail Klien & Sesi',
      'en': 'Client & Session Detail',
    },
    'konselor_detail_galat_muat': {
      'id': 'Gagal memuat data klien.',
      'en': 'Failed to load client data.',
    },
    'konselor_tab_diary': {'id': 'Diary ({count})', 'en': 'Diary ({count})'},
    'konselor_tab_mood': {'id': 'Mood ({count})', 'en': 'Mood ({count})'},
    'konselor_tab_catatan': {
      'id': 'Catatan ({count})',
      'en': 'Notes ({count})',
    },
    'konselor_diary_kosong': {
      'id': 'Klien belum memiliki catatan diary.',
      'en': 'Client has no diary entries yet.',
    },
    'konselor_mood_kosong': {
      'id': 'Belum ada riwayat check-in mood.',
      'en': 'No mood check-in history yet.',
    },
    'konselor_meet_ubah_judul': {
      'id': 'Ubah Link Meeting',
      'en': 'Edit Meeting Link',
    },
    'konselor_meet_tambah_judul': {
      'id': 'Tambah Link Meeting',
      'en': 'Add Meeting Link',
    },
    'konselor_meet_subjudul': {
      'id': 'Masukkan tautan ruang pertemuan online untuk sesi ini.',
      'en': 'Enter the online meeting link for this session.',
    },
    'konselor_meet_tersimpan': {
      'id': 'Link meeting berhasil disimpan.',
      'en': 'Meeting link saved.',
    },
    'konselor_meet_dikosongkan': {
      'id': 'Link meeting dikosongkan.',
      'en': 'Meeting link cleared.',
    },
    'konselor_catatan_tambah_judul': {
      'id': 'Tambah Catatan Konselor',
      'en': 'Add Counselor Note',
    },
    'konselor_catatan_tambah_subjudul': {
      'id': 'Ringkasan atau tindak lanjut ini akan dapat dilihat oleh klien.',
      'en': 'This summary or follow-up will be visible to the client.',
    },
    'konselor_catatan_hint': {
      'id': 'Tulis ringkasan atau tindak lanjut sesi untuk klien...',
      'en': 'Write a session summary or follow-up for the client...',
    },
    'konselor_catatan_wajib': {
      'id': 'Catatan tidak boleh kosong.',
      'en': 'Note cannot be empty.',
    },
    'konselor_catatan_tersimpan': {
      'id': 'Catatan konselor berhasil ditambahkan.',
      'en': 'Counselor note added.',
    },
    'konselor_catatan_tombol_tambah': {
      'id': 'Tambah Catatan Tindak Lanjut',
      'en': 'Add Follow-Up Note',
    },
    'konselor_catatan_kosong': {
      'id': 'Belum ada catatan sesi.',
      'en': 'No session notes yet.',
    },
    'konselor_selesai_dialog_judul': {
      'id': 'Selesaikan Sesi Konseling?',
      'en': 'Complete Counseling Session?',
    },
    'konselor_selesai_dialog_pesan': {
      'id': 'Status sesi {id} akan diubah menjadi Selesai.',
      'en': 'Session {id} status will be updated to Completed.',
    },
    'konselor_selesai_dialog_tombol': {
      'id': 'Tandai Selesai',
      'en': 'Mark Completed',
    },
    'konselor_selesai_sukses': {
      'id': 'Sesi konseling ditandai selesai.',
      'en': 'Counseling session marked as completed.',
    },
    'konselor_galat_aksi': {
      'id': 'Gagal memproses perubahan. Silakan coba lagi.',
      'en': 'Failed to process action. Please try again.',
    },
    'konselor_mood_dominan': {
      'id': 'Dominan: {label} ({score}/{max}) • Rata-rata {avg}/{maxScore}',
      'en': 'Dominant: {label} ({score}/{max}) • Avg {avg}/{maxScore}',
    },
    'konselor_mood_rata': {
      'id': 'Rata-rata keseimbangan {avg}/{maxScore}',
      'en': 'Average balance {avg}/{maxScore}',
    },

    'konselor_streak_label': {
      'id': '@{username} • Streak {days} hari',
      'en': '@{username} • {days}-day streak',
    },
    'konselor_link_belum_ada': {'id': 'Link belum ada', 'en': 'No link yet'},
    'konselor_link_ubah': {'id': 'Ubah', 'en': 'Edit'},
    'konselor_link_tambah': {'id': '+ Tambah', 'en': '+ Add'},
    'konselor_tombol_chat_klien': {'id': 'Pesan Klien', 'en': 'Message Client'},
    'konselor_tombol_selesaikan': {'id': 'Selesaikan', 'en': 'Complete'},

    // =========================================================================
    // POV COUNSELOR — BERANDA BARU & MANAJEMEN JADWAL (GROUPS & PRESETS)
    // =========================================================================
    'konselor_home_jadwal_kosong_judul': {
      'id': 'Jadwal praktik belum tersedia',
      'en': 'No open practice schedule yet',
    },
    'konselor_home_jadwal_kosong_desc': {
      'id': 'Buat jadwal sekarang agar klien dapat memesan sesi konseling bersamamu.',
      'en': 'Create a schedule now so clients can book counseling sessions with you.',
    },
    'konselor_home_jadwal_habis_judul': {
      'id': 'Jadwal praktikmu segera habis',
      'en': 'Your open schedule is running low',
    },
    'konselor_home_jadwal_habis_desc': {
      'id': 'Slot terbukamu berakhir pada {date}. Tambahkan jadwal baru agar tetap tersedia.',
      'en': 'Your open slots end on {date}. Add a new schedule to stay available.',
    },
    'konselor_home_tombol_buat_jadwal': {
      'id': 'Buat Jadwal',
      'en': 'Create Schedule',
    },
    'konselor_home_pengingat_mail_item': {
      'id': '{name} mengirim {count} pesan belum terbaca',
      'en': '{name} sent {count} unread message(s)',
    },
    'konselor_home_pengingat_catatan_item': {
      'id': 'Catatan konselor untuk {name} belum diisi',
      'en': 'Counselor notes for {name} are still pending',
    },
    'konselor_home_sesi_terdekat_judul': {
      'id': 'Sesi Terdekat (7 Hari)',
      'en': 'Upcoming Sessions (7 Days)',
    },
    'konselor_home_lihat_semua': {'id': 'Lihat Semua', 'en': 'View All'},
    'konselor_home_sesi_kosong_judul': {
      'id': 'Belum ada sesi dalam 7 hari ke depan',
      'en': 'No sessions in the next 7 days',
    },
    'konselor_home_sesi_kosong_desc': {
      'id': 'Sesi terjadwal bersama klien akan tampil otomatis di sini.',
      'en': 'Scheduled client sessions will appear automatically here.',
    },

    // Status & Pengulangan Jadwal
    'jadwal_status_terbuka': {'id': 'Terbuka', 'en': 'Open'},
    'jadwal_status_dipesan': {'id': 'Dipesan', 'en': 'Booked'},
    'jadwal_status_selesai': {'id': 'Selesai', 'en': 'Completed'},
    'jadwal_ulang_tidak': {'id': 'Tidak berulang', 'en': 'Does not repeat'},
    'jadwal_ulang_sampai': {
      'id': 'Sampai tanggal tertentu',
      'en': 'Until a specific date',
    },
    'jadwal_ulang_selamanya': {
      'id': 'Mingguan selamanya',
      'en': 'Weekly forever',
    },

    // Layar Kalender Jadwal & Week Grid
    'jadwal_judul': {'id': 'Jadwal Praktik', 'en': 'Practice Schedule'},
    'jadwal_grup_tombol': {
      'id': 'Grup Jadwal ({count})',
      'en': 'Schedule Groups ({count})',
    },
    'jadwal_tombol_buat': {'id': 'Buat Jadwal', 'en': 'Create Schedule'},
    'jadwal_grid_sesi': {'id': 'Sesi', 'en': 'Booked'},
    'jadwal_grid_buka': {'id': 'Buka', 'en': 'Open'},
    'jadwal_galat_muat': {
      'id': 'Gagal memuat jadwal praktik.',
      'en': 'Failed to load practice schedule.',
    },

    // Sheet Grup Jadwal (Schedule Groups)
    'jadwal_grup_judul': {
      'id': 'Grup Jadwal Aktif',
      'en': 'Active Schedule Groups',
    },
    'jadwal_grup_subjudul': {
      'id': 'Kelola atau ubah grup jadwal yang masih memiliki slot aktif. Menghapus grup hanya menghapus slot terbuka, sesi yang sudah dipesan tetap aman.',
      'en': 'Manage or edit schedule groups with active slots. Deleting a group only removes open slots; booked sessions remain safe.',
    },
    'jadwal_grup_kosong': {
      'id': 'Belum ada grup jadwal aktif.',
      'en': 'No active schedule groups yet.',
    },
    'jadwal_grup_ringkas_slot': {
      'id': '{open} terbuka • {booked} dipesan',
      'en': '{open} open • {booked} booked',
    },
    'jadwal_grup_edit_tooltip': {'id': 'Ubah Grup', 'en': 'Edit Group'},
    'jadwal_grup_hapus_tooltip': {'id': 'Hapus Grup', 'en': 'Delete Group'},
    'jadwal_grup_hapus_judul': {
      'id': 'Hapus Grup "{title}"?',
      'en': 'Delete Group "{title}"?',
    },
    'jadwal_grup_hapus_pesan': {
      'id': 'Semua slot terbuka pada grup ini akan dihapus. Sesi yang sudah dipesan klien tidak akan terhapus.',
      'en': 'All open slots in this group will be deleted. Client-booked sessions will remain intact.',
    },
    'jadwal_grup_hapus_tombol': {'id': 'Hapus Grup', 'en': 'Delete Group'},

    // Sheet Detail 1 Slot
    'jadwal_slot_judul': {
      'id': 'Detail Jadwal Sesi',
      'en': 'Session Slot Detail',
    },
    'jadwal_slot_jam': {'id': 'Jam Sesi', 'en': 'Session Time'},
    'jadwal_slot_harga': {'id': 'Harga Sesi Ini (Rp)', 'en': 'Slot Fee (Rp)'},
    'jadwal_slot_harga_helper': {
      'id': 'Perubahan harga hanya berlaku untuk sesi ini, bukan grup induk.',
      'en': 'Fee changes apply only to this slot, not the parent group.',
    },
    'jadwal_slot_galat_harga': {
      'id': 'Harga sesi harus lebih dari 0.',
      'en': 'Session fee must be greater than 0.',
    },
    'jadwal_slot_galat_bentrok': {
      'id': 'Jam baru bentrok dengan jadwal lain. Hapus atau geser jadwal yang bentrok terlebih dahulu.',
      'en': 'New time overlaps with another schedule. Remove or move the conflicting slot first.',
    },
    'jadwal_slot_hapus_judul': {
      'id': 'Hapus Jadwal Ini?',
      'en': 'Delete This Slot?',
    },
    'jadwal_slot_hapus_pesan': {
      'id': 'Slot terbuka pada {date} ({time}) akan dihapus dari kalender.',
      'en': 'Open slot on {date} ({time}) will be removed from the calendar.',
    },
    'jadwal_slot_hapus_tombol': {'id': 'Hapus', 'en': 'Delete'},
    'jadwal_slot_simpan_tombol': {'id': 'Simpan', 'en': 'Save'},
    'jadwal_slot_menyimpan': {'id': 'Menyimpan...', 'en': 'Saving...'},

    // Halaman Buat / Edit Jadwal & Saved Presets
    'jadwal_buat_judul': {
      'id': 'Buat Jadwal Konseling',
      'en': 'Create Counseling Schedule',
    },
    'jadwal_edit_judul': {
      'id': 'Ubah Grup Jadwal',
      'en': 'Edit Schedule Group',
    },
    'jadwal_edit_info_banner': {
      'id': 'Perubahan akan memperbarui slot terbuka di masa depan pada grup ini. Sesi yang sudah dipesan klien tetap aman.',
      'en': 'Changes will update future open slots in this group. Sessions already booked by clients remain untouched.',
    },
    'jadwal_preset_gunakan_judul': {
      'id': 'Gunakan Preset Tersimpan',
      'en': 'Use Saved Preset',
    },
    'jadwal_preset_gunakan_sub': {
      'id': 'Ketuk preset untuk mengisi cepat durasi, tarif, dan jam mingguan.',
      'en': 'Tap a preset to quickly fill duration, fee, and weekly hours.',
    },
    'jadwal_preset_diterapkan': {
      'id': 'Preset "{title}" diterapkan.',
      'en': 'Preset "{title}" applied.',
    },
    'jadwal_form_nama': {'id': 'Nama Grup Jadwal', 'en': 'Schedule Group Name'},
    'jadwal_form_nama_hint': {
      'id': 'Mis. Jadwal Reguler Weekday',
      'en': 'e.g. Regular Weekday Schedule',
    },
    'jadwal_form_harga': {
      'id': 'Harga Default per Sesi (Rp)',
      'en': 'Default Fee per Session (Rp)',
    },
    'jadwal_form_durasi': {
      'id': 'Durasi per Sesi (Kelipatan 30 Menit)',
      'en': 'Duration per Session (30-Min Steps)',
    },
    'jadwal_form_menit': {'id': '{min} menit', 'en': '{min} minutes'},
    'jadwal_form_ulang': {'id': 'Pengulangan Jadwal', 'en': 'Schedule Repeat'},
    'jadwal_form_ulang_forever_desc': {
      'id': 'Slot dibuat otomatis untuk 12 minggu ke depan.',
      'en': 'Slots are automatically generated for the next 12 weeks.',
    },
    'jadwal_form_tgl_mulai': {'id': 'Tanggal Mulai', 'en': 'Start Date'},
    'jadwal_form_tgl_sampai': {'id': 'Sampai Tanggal', 'en': 'End Date'},
    'jadwal_form_mingguan_judul': {
      'id': 'Ketersediaan Mingguan',
      'en': 'Weekly Availability',
    },
    'jadwal_form_mingguan_sub': {
      'id': 'Atur jam praktik per hari. Gunakan ikon salin untuk menyamakan ke semua hari.',
      'en':
          'Set practice hours per day. Use the copy icon to apply to all days.',
    },
    'jadwal_form_tidak_tersedia': {'id': 'Tidak tersedia', 'en': 'Unavailable'},
    'jadwal_form_aktifkan_hari': {
      'id': 'Aktifkan hari ini',
      'en': 'Enable this day',
    },
    'jadwal_form_hapus_jam': {
      'id': 'Hapus rentang jam',
      'en': 'Remove time range',
    },
    'jadwal_form_tambah_jam': {
      'id': 'Tambah sesi di hari ini',
      'en': 'Add another time range',
    },
    'jadwal_form_salin_semua': {
      'id': 'Salin ke semua hari',
      'en': 'Copy to all days',
    },
    'jadwal_form_salin_sukses': {
      'id': 'Jam hari {day} disalin ke semua hari.',
      'en': '{day} hours copied to all days.',
    },
    'jadwal_form_libur_judul': {
      'id': 'Tanggal Libur (Opsional)',
      'en': 'Excluded Dates (Optional)',
    },
    'jadwal_form_libur_tambah': {'id': 'Tambah', 'en': 'Add'},
    'jadwal_form_libur_kosong': {
      'id': 'Belum ada tanggal libur yang dikecualikan.',
      'en': 'No excluded dates selected yet.',
    },
    'jadwal_form_simpan_preset': {
      'id': 'Simpan sebagai Preset',
      'en': 'Save as Preset',
    },
    'jadwal_form_simpan_preset_sub': {
      'id':
          'Tampilkan di pilihan isi cepat saat kamu membuat jadwal baru lagi.',
      'en': 'Show in quick-fill presets when creating future schedules.',
    },
    'jadwal_form_tombol_simpan': {'id': 'Simpan Jadwal', 'en': 'Save Schedule'},
    'jadwal_form_tombol_perbarui': {
      'id': 'Simpan Perubahan',
      'en': 'Save Changes',
    },
    'jadwal_form_loading': {
      'id': 'Menyimpan jadwal...',
      'en': 'Saving schedule...',
    },
    'jadwal_form_galat_hari': {
      'id': 'Aktifkan minimal 1 hari dan rentang jam praktik.',
      'en': 'Enable at least 1 day and time range.',
    },
    'jadwal_form_galat_harga': {
      'id': 'Harga default per sesi harus lebih dari 0.',
      'en': 'Default fee per session must be greater than 0.',
    },
    'jadwal_form_sukses_buat': {
      'id': '{count} slot sesi berhasil dibuat.',
      'en': '{count} session slot(s) created.',
    },
    'jadwal_form_sukses_ubah': {
      'id': 'Grup jadwal diperbarui ({count} slot tersimpan).',
      'en': 'Schedule group updated ({count} slot(s) saved).',
    },
    'jadwal_bentrok_judul': {
      'id': 'Jadwal Bentrok Terdeteksi',
      'en': 'Schedule Overlap Detected',
    },
    'jadwal_bentrok_desc_sebagian': {
      'id': 'Jadwal yang tidak bentrok sudah disimpan. Untuk slot yang beririsan berikut, pilih tindakanmu:',
      'en': 'Non-overlapping slots were saved. Choose what to do for the conflicting slots below:',
    },
    'jadwal_bentrok_desc_semua': {
      'id': 'Ditemukan jadwal yang beririsan dengan jadwal lama. Pilih tindakanmu:',
      'en': 'Some slots overlap with existing schedules. Choose an action:',
    },
    'jadwal_bentrok_lainnya': {
      'id': '...dan {count} jadwal bentrok lainnya.',
      'en': '...and {count} more overlapping slot(s).',
    },
    'jadwal_bentrok_pertahankan': {
      'id': 'Pertahankan Lama',
      'en': 'Keep Existing',
    },
    'jadwal_bentrok_timpa': {'id': 'Timpa Data Baru', 'en': 'Overwrite'},

    'jadwal_preset_pilih_hint': {
      'id': 'Pilih preset tersimpan...',
      'en': 'Select a saved preset...',
    },
    'jadwal_preset_hapus_tooltip': {
      'id': 'Hapus dari Preset',
      'en': 'Remove Preset',
    },
    'jadwal_preset_hapus_judul': {
      'id': 'Hapus Preset "{title}"?',
      'en': 'Remove Preset "{title}"?',
    },
    'jadwal_preset_hapus_pesan': {
      'id': 'Preset ini akan dihapus dari daftar isi cepat. Jadwal yang sudah ada di kalender tidak akan terhapus.',
      'en': 'This preset will be removed from quick-fill. Existing schedules on your calendar will not be affected.',
    },
    'jadwal_preset_hapus_tombol': {'id': 'Hapus Preset', 'en': 'Remove Preset'},
    'jadwal_preset_hapus_sukses': {
      'id': 'Preset "{title}" dihapus dari daftar tersimpan.',
      'en': 'Preset "{title}" removed from saved list.',
    },
    'jadwal_preset_overwrite_hint': {
      'id': 'Nama cocok dengan preset tersimpan — menyimpan akan memperbarui preset tersebut.',
      'en': 'Matches a saved preset name — saving will overwrite that preset.',
    },

    // =========================================================================
    // POV COUNSELOR — PROFIL & PENGATURAN (GELOMBANG 3)
    // =========================================================================
    'konselor_profil_judul': {
      'id': 'Profil Konselor',
      'en': 'Counselor Profile',
    },
    'konselor_ulasan_judul': {'id': 'Ulasan Klien', 'en': 'Client Reviews'},
    'konselor_ulasan_subjudul': {
      'id': 'Masukan dari klien yang telah menyelesaikan sesi bersamamu.',
      'en': 'Feedback from clients who completed a session with you.',
    },
    'konselor_ulasan_kosong': {
      'id': 'Belum ada ulasan dari klien.',
      'en': 'No client reviews yet.',
    },
    'konselor_ulasan_ringkas': {
      'id': 'Rating {rating} • {count} ulasan',
      'en': 'Rating {rating} • {count} reviews',
    },
    'konselor_keluar_judul': {
      'id': 'Keluar dari Akun Konselor?',
      'en': 'Sign Out of Counselor Account?',
    },
    'konselor_keluar_pesan': {
      'id': 'Kamu akan keluar dari portal konselor Gaya Hidup Teduh.',
      'en': 'You will be signed out of the Gaya Hidup Teduh counselor portal.',
    },
    'konselor_pengaturan_judul': {
      'id': 'Pengaturan Konselor',
      'en': 'Counselor Settings',
    },
    'konselor_pengaturan_subjudul': {
      'id':
          'Kelola notifikasi sesi klien, komunikasi email, dan bahasa aplikasi',
      'en': 'Manage client session notifications, email updates, and app language',
    },
    'konselor_pengaturan_notif_bagian': {
      'id': 'Notifikasi Praktik',
      'en': 'Practice Notifications',
    },
    'konselor_pengaturan_notif_mail': {
      'id': 'Notifikasi Mail Klien',
      'en': 'Client Mail Notifications',
    },
    'konselor_pengaturan_notif_mail_sub': {
      'id': 'Terima pemberitahuan saat klien mengirim pesan baru di Mail',
      'en': 'Get notified when a client sends a new Mail message',
    },
    'konselor_pengaturan_notif_sesi': {
      'id': 'Pengingat Jadwal Sesi',
      'en': 'Session Schedule Reminders',
    },
    'konselor_pengaturan_notif_sesi_sub': {
      'id': 'Pengingat otomatis sebelum sesi konseling dimulai dan saat ada booking baru',
      'en': 'Automatic reminders before sessions start and for new bookings',
    },
    'konselor_pengaturan_email_bagian': {
      'id': 'Komunikasi Email',
      'en': 'Email Communication',
    },
    'konselor_pengaturan_email_info': {
      'id': 'Email Informasi & Pembaruan',
      'en': 'Updates & Announcement Emails',
    },
    'konselor_pengaturan_email_info_sub': {
      'id': 'Terima pengumuman operasional dan pembaruan fitur konselor via email',
      'en': 'Receive operational announcements and counselor feature updates via email',
    },
    'konselor_pengaturan_galat_muat': {
      'id': 'Gagal memuat pengaturan konselor.',
      'en': 'Failed to load counselor settings.',
    },

    // =========================================================================
    // VERIFIKASI KONSELOR & DOKUMEN PENDUKUNG (EDIT PROFIL)
    // =========================================================================
    'verif_dokumen_judul': {
      'id': 'Dokumen Pendukung Verifikasi (Opsional)',
      'en': 'Verification Supporting Documents (Optional)',
    },
    'verif_dokumen_info_grace': {
      'id': 'Perubahan profesi atau spesialisasi memerlukan verifikasi ulang Admin. Status terverifikasimu tetap aktif hingga {date}.',
      'en': 'Changing your profession or specialization requires Admin re-verification. Your verified status remains active until {date}.',
    },
    'verif_dokumen_info_baru': {
      'id': 'Perubahan profesi atau spesialisasi akan ditinjau oleh Admin. Unggah dokumen (STR, SIPP, atau sertifikat) jika tersedia.',
      'en': 'Changes to your profession or specialization will be reviewed by Admin. Upload supporting documents (license or certificates) if available.',
    },
    'verif_dokumen_tombol_tambah': {
      'id': 'Tambah Dokumen (PDF / Gambar)',
      'en': 'Add Document (PDF / Image)',
    },
    'verif_dokumen_batas_info': {
      'id': 'Maks. {max} file (PDF/JPG/PNG/WebP, maks. 5 MB/file) • {count}/{max}',
      'en':
          'Max. {max} files (PDF/JPG/PNG/WebP, max. 5 MB/file) • {count}/{max}',
    },
    'verif_dokumen_tersimpan': {'id': 'Tersimpan', 'en': 'Saved'},
    'verif_dokumen_baru': {'id': 'Siap diunggah', 'en': 'Ready to upload'},
    'verif_dokumen_galat_maks': {
      'id': 'Maksimal {max} dokumen verifikasi.',
      'en': 'Maximum {max} verification documents allowed.',
    },
    'verif_dokumen_galat_ukuran': {
      'id': 'Ukuran file "{name}" melebihi batas maksimal 5 MB.',
      'en': 'File "{name}" exceeds the 5 MB maximum limit.',
    },
    'verif_dokumen_galat_ambil': {
      'id': 'Gagal memilih dokumen dari perangkat.',
      'en': 'Failed to pick document from device.',
    },
    'verif_dokumen_galat_unggah': {
      'id': 'Gagal mengunggah dokumen verifikasi. Silakan coba lagi.',
      'en': 'Failed to upload verification document. Please try again.',
    },
    'verif_dokumen_galat_hapus': {
      'id': 'Gagal menghapus dokumen verifikasi.',
      'en': 'Failed to delete verification document.',
    },
    'verif_dokumen_hapus_judul': {
      'id': 'Hapus Dokumen Ini?',
      'en': 'Delete This Document?',
    },
    'verif_dokumen_hapus_pesan': {
      'id': 'Dokumen "{name}" akan dihapus dari daftar berkas verifikasimu.',
      'en': 'Document "{name}" will be removed from your verification files.',
    },
    'verif_dokumen_hapus_tombol': {'id': 'Hapus', 'en': 'Delete'},
    'profil_edit_sukses_verif': {
      'id': 'Profil diperbarui dan perubahan profesi/spesialisasi telah diajukan untuk verifikasi.',
      'en': 'Profile updated and your profession/specialization changes have been submitted for verification.',
    },

    'verif_dokumen_pilih_sumber': {
      'id': 'Pilih Sumber Dokumen',
      'en': 'Choose Document Source',
    },
    'verif_dokumen_sumber_kamera': {
      'id': 'Ambil Foto (Kamera)',
      'en': 'Take Photo (Camera)',
    },
    'verif_dokumen_sumber_galeri': {
      'id': 'Pilih dari Galeri',
      'en': 'Choose from Gallery',
    },
    'verif_dokumen_sumber_file': {
      'id': 'Pilih File (PDF / Gambar)',
      'en': 'Choose File (PDF / Image)',
    },

    // =========================================================================
    // POV ADMIN — NAVIGASI, DASHBOARD, USER, VERIFIKASI, TRANSAKSI & MASTER
    // =========================================================================
    'admin_nav_beranda': {'id': 'Beranda', 'en': 'Home'},
    'admin_nav_pengguna': {'id': 'Pengguna', 'en': 'Users'},
    'admin_nav_transaksi': {'id': 'Transaksi', 'en': 'Transactions'},
    'admin_nav_kelola': {'id': 'Kelola', 'en': 'Manage'},

    'admin_dashboard_judul': {'id': 'Panel Admin', 'en': 'Admin Panel'},
    'admin_dashboard_sapa': {'id': 'Halo, {name}', 'en': 'Hello, {name}'},
    'admin_dashboard_sub': {
      'id': 'Ringkasan operasional Gaya Hidup Teduh',
      'en': 'Gaya Hidup Teduh operational overview',
    },
    'admin_kpi_menunggu_verif': {
      'id': 'Menunggu Verifikasi',
      'en': 'Pending Verification',
    },
    'admin_kpi_total_pengguna': {'id': 'Total Pengguna', 'en': 'Total Users'},
    'admin_kpi_trx_bulan_ini': {
      'id': 'Transaksi Lunas (Bulan Ini)',
      'en': 'Paid Transactions (This Month)',
    },
    'admin_kpi_sesi_aktif': {'id': 'Sesi Aktif', 'en': 'Active Sessions'},
    'admin_kpi_trx_pending': {
      'id': '{count} transaksi menunggu pembayaran',
      'en': '{count} transactions pending payment',
    },
    'admin_kpi_rincian_user': {
      'id': '{clients} Klien • {counselors} Konselor • {admins} Admin',
      'en': '{clients} Clients • {counselors} Counselors • {admins} Admins',
    },
    'admin_antrean_verif_judul': {
      'id': 'Antrean Verifikasi Konselor',
      'en': 'Counselor Verification Queue',
    },
    'admin_antrean_verif_kosong': {
      'id': 'Tidak ada pengajuan verifikasi yang menunggu.',
      'en': 'No pending verification requests.',
    },
    'admin_lihat_semua': {'id': 'Lihat Semua', 'en': 'View All'},

    'admin_user_judul': {'id': 'Kelola Pengguna', 'en': 'Manage Users'},
    'admin_user_cari_hint': {
      'id': 'Cari nama, username, kode, atau profesi...',
      'en': 'Search name, username, code, or profession...',
    },
    'admin_user_tab_semua': {'id': 'Semua', 'en': 'All'},
    'admin_user_tab_client': {'id': 'Klien', 'en': 'Clients'},
    'admin_user_tab_counselor': {'id': 'Konselor', 'en': 'Counselors'},
    'admin_user_tab_admin': {'id': 'Admin', 'en': 'Admins'},
    'admin_user_filter_pending': {
      'id': 'Perlu Verifikasi',
      'en': 'Needs Verification',
    },
    'admin_user_kosong': {
      'id': 'Tidak ada pengguna yang cocok.',
      'en': 'No matching users found.',
    },
    'admin_user_tambah_judul': {
      'id': 'Buat Akun Baru',
      'en': 'Create New Account',
    },
    'admin_user_edit_judul': {'id': 'Ubah Data Pengguna', 'en': 'Edit User'},
    'admin_user_detail_judul': {'id': 'Detail Pengguna', 'en': 'User Details'},
    'admin_user_buat_sukses': {
      'id': 'Akun baru berhasil dibuat.',
      'en': 'New account created successfully.',
    },
    'admin_user_update_sukses': {
      'id': 'Data pengguna berhasil diperbarui.',
      'en': 'User profile updated successfully.',
    },
    'admin_user_hapus_judul': {
      'id': 'Hapus Akun Ini?',
      'en': 'Delete Account?',
    },
    'admin_user_hapus_pesan': {
      'id': 'Akun "{name}" akan dinonaktifkan dari sistem (soft-delete).',
      'en':
          'Account "{name}" will be deactivated from the system (soft-delete).',
    },
    'admin_user_hapus_sukses': {
      'id': 'Akun berhasil dihapus.',
      'en': 'Account deleted successfully.',
    },
    'admin_galat_buat_user': {
      'id': 'Gagal membuat akun baru.',
      'en': 'Failed to create new account.',
    },
    'admin_galat_hapus_diri': {
      'id': 'Kamu tidak dapat menghapus akunmu sendiri.',
      'en': 'You cannot delete your own account.',
    },
    'admin_galat_muat': {
      'id': 'Gagal memuat data admin.',
      'en': 'Failed to load admin data.',
    },

    'admin_verif_bagian': {
      'id': 'Verifikasi Konselor',
      'en': 'Counselor Verification',
    },
    'admin_verif_status_verified': {'id': 'Terverifikasi', 'en': 'Verified'},
    'admin_verif_status_pending': {'id': 'Menunggu', 'en': 'Pending'},
    'admin_verif_status_rejected': {'id': 'Ditolak', 'en': 'Rejected'},
    'admin_verif_status_unverified': {
      'id': 'Belum Diverifikasi',
      'en': 'Unverified',
    },
    'admin_verif_grace_info': {
      'id': 'Masa tenggang terverifikasi aktif hingga {date}',
      'en': 'Verified grace period active until {date}',
    },
    'admin_verif_dokumen_judul': {
      'id': 'Dokumen Pendukung',
      'en': 'Supporting Documents',
    },
    'admin_verif_dokumen_kosong': {
      'id': 'Belum ada dokumen yang diunggah konselor.',
      'en': 'No documents uploaded by this counselor.',
    },
    'admin_verif_setujui': {'id': 'Setujui Verifikasi', 'en': 'Approve'},
    'admin_verif_tolak': {'id': 'Tolak', 'en': 'Reject'},
    'admin_verif_catatan_hint': {
      'id': 'Catatan verifikasi (opsional untuk setuju, disarankan jika tolak)',
      'en': 'Verification note (optional for approval, recommended for rejection)',
    },
    'admin_verif_sukses_setuju': {
      'id': 'Konselor berhasil diverifikasi.',
      'en': 'Counselor verified successfully.',
    },
    'admin_verif_sukses_tolak': {
      'id': 'Pengajuan verifikasi konselor ditolak.',
      'en': 'Counselor verification rejected.',
    },
    'admin_verif_buka_dok': {'id': 'Lihat', 'en': 'View'},
    'admin_verif_salin_tautan': {'id': 'Salin Tautan', 'en': 'Copy Link'},
    'admin_verif_tautan_tersalin': {
      'id': 'Tautan dokumen (berlaku 15 menit) disalin ke clipboard.',
      'en': 'Document link (valid for 15 minutes) copied to clipboard.',
    },
    'admin_verif_pdf_info': {
      'id': 'Salin tautan di bawah untuk membuka dokumen PDF di browser.',
      'en': 'Copy the link below to open the PDF document in your browser.',
    },
    'admin_verif_galat_dok': {
      'id': 'Gagal memuat dokumen verifikasi.',
      'en': 'Failed to load verification document.',
    },
    'admin_verif_catatan_terakhir': {
      'id': 'Catatan terakhir: {note}',
      'en': 'Last note: {note}',
    },

    'admin_log_judul': {'id': 'Log Aktivitas', 'en': 'Activity Logs'},
    'admin_log_kosong': {
      'id': 'Belum ada catatan aktivitas untuk pengguna ini.',
      'en': 'No activity logs recorded for this user.',
    },

    'admin_trx_judul': {'id': 'Daftar Transaksi', 'en': 'Transactions'},
    'admin_trx_cari_hint': {
      'id': 'Cari ID transaksi, sesi, klien, konselor, atau voucher...',
      'en': 'Search transaction ID, session, client, counselor, or voucher...',
    },
    'admin_trx_kosong': {
      'id': 'Tidak ada transaksi yang ditemukan.',
      'en': 'No transactions found.',
    },
    'admin_trx_filter_aktif': {
      'id': 'Filter: {label}',
      'en': 'Filter: {label}',
    },
    'admin_trx_status_paid': {'id': 'Lunas', 'en': 'Paid'},
    'admin_trx_status_pending': {'id': 'Menunggu', 'en': 'Pending'},
    'admin_trx_status_cancelled': {'id': 'Dibatalkan', 'en': 'Cancelled'},
    'admin_trx_status_failed': {'id': 'Gagal', 'en': 'Failed'},
    'admin_trx_status_refunded': {'id': 'Refund', 'en': 'Refunded'},
    'admin_trx_total_bayar': {'id': 'Total Bayar', 'en': 'Total Paid'},
    'admin_trx_diskon': {'id': 'Diskon', 'en': 'Discount'},
    'admin_trx_sesi_count': {'id': '{count} Sesi', 'en': '{count} Session(s)'},
    'admin_trx_ringkasan_lunas': {'id': 'Total Lunas', 'en': 'Total Paid'},
    'admin_trx_jumlah_tampil': {
      'id': '{count} transaksi ditemukan',
      'en': '{count} transaction(s) found',
    },
    'admin_trx_detail_judul': {
      'id': 'Detail Transaksi',
      'en': 'Transaction Details',
    },
    'admin_trx_klien': {'id': 'Klien', 'en': 'Client'},
    'admin_trx_metode': {'id': 'Metode Bayar', 'en': 'Payment Method'},
    'admin_trx_waktu_buat': {'id': 'Dibuat', 'en': 'Created At'},
    'admin_trx_waktu_bayar': {'id': 'Dibayar', 'en': 'Paid At'},
    'admin_trx_rincian_sesi': {'id': 'Rincian Sesi', 'en': 'Session Breakdown'},
    'admin_trx_subtotal': {'id': 'Subtotal', 'en': 'Subtotal'},
    'admin_trx_voucher': {'id': 'Voucher Dipakai', 'en': 'Voucher Used'},

    'admin_kelola_judul': {
      'id': 'Master Data & Akun',
      'en': 'Master Data & Account',
    },
    'admin_master_bagian': {
      'id': 'Data Master Aplikasi',
      'en': 'App Master Data',
    },
    'admin_master_aspek': {'id': 'Aspek Diary', 'en': 'Diary Aspects'},
    'admin_master_aspek_sub': {
      'id': 'Kelola kategori & pertanyaan Me & My Everyday Story',
      'en': 'Manage Me & My Everyday Story categories & prompts',
    },
    'admin_master_dimensi': {'id': 'Dimensi Mood', 'en': 'Mood Dimensions'},
    'admin_master_dimensi_sub': {
      'id': 'Kelola dimensi & pertanyaan Pohon Kehidupan',
      'en': 'Manage Pohon Kehidupan dimensions & prompts',
    },
    'admin_master_voucher': {
      'id': 'Voucher Konseling',
      'en': 'Counseling Vouchers',
    },
    'admin_master_voucher_sub': {
      'id': 'Aktifkan atau nonaktifkan distribusi voucher konseling',
      'en': 'Enable or disable counseling voucher distribution',
    },
    'admin_master_tambah': {'id': 'Tambah Data', 'en': 'Add Item'},
    'admin_master_edit': {'id': 'Ubah Data', 'en': 'Edit Item'},
    'admin_master_kosong': {
      'id': 'Belum ada data master.',
      'en': 'No master data yet.',
    },
    'admin_master_simpan_sukses': {
      'id': 'Data master berhasil disimpan.',
      'en': 'Master data saved successfully.',
    },
    'admin_master_status_aktif': {'id': 'Aktif', 'en': 'Active'},
    'admin_master_status_nonaktif': {'id': 'Nonaktif', 'en': 'Inactive'},

    'admin_aspek_kategori': {'id': 'Kategori Aspek', 'en': 'Aspect Category'},
    'admin_aspek_pertanyaan': {
      'id': 'Pertanyaan Panduan',
      'en': 'Prompt Question',
    },
    'admin_aspek_deskripsi': {'id': 'Deskripsi', 'en': 'Description'},
    'admin_aspek_ikon': {'id': 'Ikon Aspek', 'en': 'Aspect Icon'},

    'admin_dimensi_nama': {'id': 'Nama Dimensi', 'en': 'Dimension Name'},
    'admin_dimensi_pertanyaan': {
      'id': 'Pertanyaan Refleksi',
      'en': 'Reflection Prompt',
    },
    'admin_dimensi_negatif': {'id': 'Emosi Negatif', 'en': 'Negative Emotion'},
    'admin_dimensi_positif': {'id': 'Emosi Positif', 'en': 'Positive Emotion'},
    'admin_dimensi_gambar': {
      'id': 'Ilustrasi Dimensi (1:1)',
      'en': 'Dimension Illustration (1:1)',
    },
    'admin_unggah_gambar': {
      'id': 'Unggah Gambar (272×272)',
      'en': 'Upload Image (272×272)',
    },
    'admin_ganti_gambar': {'id': 'Ganti Gambar', 'en': 'Change Image'},
    'admin_crop_judul': {'id': 'Potong Gambar (1:1)', 'en': 'Crop Image (1:1)'},
    'admin_crop_petunjuk': {
      'id': 'Geser dan zoom agar pas di kotak 1:1. Hasil otomatis diubah ke 272×272 px.',
      'en': 'Pan and zoom to fit the 1:1 square. Output is resized to 272×272 px.',
    },
    'admin_crop_gunakan': {'id': 'Gunakan Gambar', 'en': 'Use Image'},

    'admin_voucher_tipe_gratis': {'id': 'Gratis Sesi', 'en': 'Free Session'},
    'admin_voucher_tanpa_batas': {'id': 'Tanpa batas waktu', 'en': 'No expiry'},
    'admin_voucher_masa_label': {
      'id': 'Berlaku {days} hari',
      'en': 'Valid for {days} days',
    },
    'admin_voucher_toggle_info': {
      'id': 'Menonaktifkan voucher hanya menghentikan pembagian baru. Voucher yang sudah diterima klien tetap berlaku hingga masa berlakunya habis.',
      'en': 'Disabling a voucher only stops new distributions. Vouchers already held by clients remain valid until they expire.',
    },

    'admin_aksi_cepat': {'id': 'Aksi Cepat', 'en': 'Quick Actions'},
    'admin_buat_konselor': {
      'id': 'Buat Akun Konselor',
      'en': 'Create Counselor',
    },
    'admin_coba_lagi': {'id': 'Coba Lagi', 'en': 'Retry'},
    'admin_simpan': {'id': 'Simpan', 'en': 'Save'},
    'admin_simpan_perubahan': {'id': 'Simpan Perubahan', 'en': 'Save Changes'},
    'admin_memproses': {'id': 'Memproses...', 'en': 'Processing...'},
    'admin_hapus_akun': {'id': 'Hapus Akun', 'en': 'Delete Account'},
    'admin_tab_ringkasan': {'id': 'Ringkasan', 'en': 'Overview'},
    'admin_tab_transaksi': {'id': 'Transaksi', 'en': 'Transactions'},
    'admin_tab_log': {'id': 'Log Aktivitas', 'en': 'Activity Logs'},
    'admin_label_peran': {'id': 'Peran Akun', 'en': 'Account Role'},
    'admin_label_email': {'id': 'Email', 'en': 'Email'},
    'admin_hint_email': {'id': 'contoh@teduh.app', 'en': 'example@teduh.app'},
    'admin_label_username': {'id': 'Username', 'en': 'Username'},
    'admin_hint_username': {'id': 'contoh: dr_sarah', 'en': 'e.g. dr_sarah'},
    'admin_label_sandi': {'id': 'Kata Sandi Awal', 'en': 'Initial Password'},
    'admin_hint_sandi': {
      'id': 'Minimal 6 karakter',
      'en': 'Minimum 6 characters',
    },
    'admin_label_status_verif_awal': {
      'id': 'Status Verifikasi Awal',
      'en': 'Initial Verification Status',
    },
    'admin_galat_email': {
      'id': 'Masukkan email yang valid.',
      'en': 'Enter a valid email.',
    },
    'admin_galat_username': {
      'id': 'Username minimal 3 karakter tanpa spasi.',
      'en': 'Username must be at least 3 characters with no spaces.',
    },
    'admin_galat_sandi': {
      'id': 'Kata sandi minimal 6 karakter.',
      'en': 'Password must be at least 6 characters.',
    },

    'admin_akun_bagian': {'id': 'Akun Admin', 'en': 'Admin Account'},
    'admin_akun_edit_profil': {
      'id': 'Ubah Profil Admin',
      'en': 'Edit Admin Profile',
    },
    'admin_akun_ubah_sandi': {'id': 'Ubah Kata Sandi', 'en': 'Change Password'},
    'admin_akun_sandi_lama': {
      'id': 'Kata Sandi Lama',
      'en': 'Current Password',
    },
    'admin_akun_sandi_baru': {'id': 'Kata Sandi Baru', 'en': 'New Password'},
    'admin_akun_sandi_konfirmasi': {
      'id': 'Konfirmasi Kata Sandi Baru',
      'en': 'Confirm New Password',
    },
    'admin_akun_sandi_tidak_cocok': {
      'id': 'Konfirmasi kata sandi tidak cocok.',
      'en': 'Password confirmation does not match.',
    },
    'admin_akun_sandi_sukses': {
      'id': 'Kata sandi berhasil diperbarui.',
      'en': 'Password updated successfully.',
    },
    'admin_akun_bahasa': {'id': 'Bahasa Aplikasi', 'en': 'App Language'},
    'admin_akun_bahasa_sistem': {'id': 'Ikuti Sistem', 'en': 'Follow System'},
    'admin_akun_keluar': {'id': 'Keluar', 'en': 'Sign Out'},
    'admin_keluar_judul': {
      'id': 'Keluar dari Panel Admin?',
      'en': 'Sign Out of Admin Panel?',
    },
    'admin_keluar_pesan': {
      'id': 'Kamu akan keluar dari portal administrator Gaya Hidup Teduh.',
      'en': 'You will be signed out of the Gaya Hidup Teduh admin portal.',
    },

    'payment_memuat_instruksi': {
      'id': 'Menyiapkan instruksi pembayaran...',
      'en': 'Preparing payment instructions...',
    },
    'payment_galat_muat_instruksi': {
      'id': 'Gagal memuat instruksi pembayaran dari Midtrans.',
      'en': 'Failed to load payment instructions from Midtrans.',
    },
    'payment_status_masih_pending': {
      'id': 'Pembayaran belum diterima. Silakan selesaikan pembayaran terlebih dahulu.',
      'en': 'Payment not received yet. Please complete your payment first.',
    },
    'payment_kedaluwarsa': {
      'id': 'Waktu pembayaran telah habis. Sesi otomatis dibatalkan.',
      'en': 'Payment window expired. Session was automatically cancelled.',
    },
    'payment_salin_qris_url': {
      'id': 'Salin Tautan QRIS',
      'en': 'Copy QRIS Link',
    },
    'payment_salin_qris_label': {'id': 'Tautan QRIS', 'en': 'QRIS Link'},
    'konseling_detail_diskon': {
      'id': 'Diskon Voucher',
      'en': 'Voucher Discount',
    },
    'konseling_detail_daftar_jadwal': {
      'id': 'Jadwal Sesi',
      'en': 'Session Schedules',
    },

    'home_diary_min_aspek_info': {
      'id': 'Isi minimal 2 aspek agar ringkasan AI dapat ditampilkan.',
      'en': 'Fill at least 2 aspects to view your AI summary.',
    },
    'diary_sukses_simpan_min_aspek': {
      'id': 'Diary berhasil disimpan. Isi minimal 2 aspek untuk melihat ringkasan AI.',
      'en': 'Diary saved. Fill at least 2 aspects to generate an AI summary.',
    },
    'diary_detail_ringkasan_ai': {'id': 'Ringkasan AI', 'en': 'AI Summary'},
    'diary_detail_min_aspek_info': {
      'id': 'Isi minimal 2 aspek pada diary hari ini agar ringkasan AI dapat dibuat.',
      'en': 'Fill at least 2 aspects in today\'s diary to generate an AI summary.',
    },
    'mood_ringkasan_ai_badge': {'id': 'Ringkasan AI', 'en': 'AI Summary'},

    'ai_summary_pending': {
      'id': 'Ringkasan AI sedang dibuat...',
      'en': 'Generating AI summary...',
    },
    'ai_summary_pending_badge': {'id': 'Memproses AI', 'en': 'Processing AI'},

    'admin_verif_ditinjau_oleh': {
      'id': 'Terakhir ditinjau oleh {admin} ({date})',
      'en': 'Last reviewed by {admin} ({date})',
    },

    'home_mood_pilih_skala': {
      'id': 'Pilih salah satu skala untuk melanjutkan',
      'en': 'Select a scale value to continue',
    },

    'diary_draft_tersimpan': {
      'id': 'Draf tersimpan otomatis',
      'en': 'Draft auto-saved',
    },
    'diary_guard_min_karakter': {
      'id': 'Minimal {min} karakter (kurang {remaining} lagi)',
      'en': 'Minimum {min} characters ({remaining} more needed)',
    },
    'diary_guard_galat_simpan': {
      'id': 'Aspek "{aspect}" minimal {min} karakter sebelum disimpan.',
      'en':
          'Aspect "{aspect}" requires at least {min} characters before saving.',
    },
    'diary_guard_kosong_simpan': {
      'id': 'Isi minimal 1 aspek ({min}+ karakter) untuk menyimpan cerita.',
      'en': 'Fill at least 1 aspect ({min}+ characters) to save your story.',
    },
    'home_diary_sisa_aspek': {
      'id': 'Lengkapi {count} aspek tersisa',
      'en': 'Complete {count} remaining aspects',
    },
    'home_diary_judul_label': {
      'id': 'Judul cerita hari ini',
      'en': 'Today\'s story title',
    },
    'home_diary_aspek_sebelumnya': {
      'id': 'Aspek sebelumnya',
      'en': 'Previous aspect',
    },
    'home_diary_aspek_berikutnya': {
      'id': 'Aspek berikutnya',
      'en': 'Next aspect',
    },
    'home_diary_tombol_simpan_awal': {
      'id': 'Simpan Cerita',
      'en': 'Save Story',
    },
    'home_diary_tombol_simpan_inline': {
      'id': 'Simpan & Perbarui Ringkasan',
      'en': 'Save & Update Summary',
    },
    'home_diary_buka_penuh': {
      'id': 'Lihat semua aspek di tab Diary',
      'en': 'View all aspects in Diary tab',
    },

    'home_diary_peringatan_belum_lengkap': {
      'id': 'Diary hari ini belum lengkap ({count} aspek belum diisi).',
      'en': 'Today\'s diary is not complete yet ({count} aspects remaining).',
    },

    'diary_hint_refleksi': {
      'id': 'Tulis refleksimu di sini...',
      'en': 'Write your reflection here...',
    },
    'diary_info_panduan_tooltip': {'id': 'Panduan aspek', 'en': 'Aspect guide'},
    'diary_info_panduan_judul': {
      'id': 'Panduan Refleksi',
      'en': 'Reflection Guide',
    },
    'diary_info_mengerti': {'id': 'Mengerti', 'en': 'Got it'},
  };
}
