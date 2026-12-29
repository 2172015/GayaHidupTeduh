# Konteks Laporan Tugas Akhir: Gaya Hidup Teduh

## Identitas & Judul
- **Judul:** IMPLEMENTASI GAMIFIKASI PADA APLIKASI CATATAN EMOSI DAN REFLEKTIF HARIAN
- **Mitra/Studi Kasus:** Program "Gaya Hidup Teduh" di bawah layanan konseling "Teman Berteduh" (pengelola: Ibu Vonny Evelyn Jingga).
- **Platform Realisasi:** Aplikasi Mobile Android berbasis **Flutter** (`supabase_flutter`) dengan backend **100% Supabase-native** (PostgreSQL 28 tabel public + `auth.users`, Auth, Storage, Realtime, Edge Functions).

## Aturan Terminologi & Batasan (Wajib Dipatuhi)
1. **Istilah Fitur:** Selalu gunakan **Catatan Reflektif** (bukan *jurnal* / *journal*) untuk fitur *Me & My Everyday Story*. Fitur mood tracker bernama **Pohon Kehidupan**.
2. **Lingkup Gamifikasi (Final):**
   - Menggunakan **Daily Streak** (dengan visualisasi pertumbuhan *Pohon Kehidupan*), **Achievements** (lencana pencapaian), dan **Voucher Konseling** (insentif nyata berbasis konsistensi/streak bulanan, misal `monthly_streak`, serta `new_client`).
   - **Dihapus:** *Profile Picture Frame*, tema latar belakang, dan *Leaderboard* (tidak ada elemen kompetitif).
3. **Analitik & AI (Final):**
   - **Tanpa K-Means Clustering.** Digantikan oleh integrasi **LLM (Gemini via Edge Function `ai-summary`)** untuk menghasilkan ringkasan otomatis berbahasa Indonesia pada Catatan Reflektif (minimal 2 aspek terisi) dan Mood Tracker (menyoroti dimensi emosi yang perlu perhatian, dengan *fallback* rule-based).
4. **Pembayaran & Peran Admin (Final):**
   - Pembayaran otomatis via **Midtrans Core API** (BCA Virtual Account & QRIS v2, batas waktu 15 menit, auto-expire, status *realtime* via webhook) — bukan lagi unggah bukti transfer manual.
   - Admin tidak memverifikasi pembayaran manual (transaksi *read-only*), melainkan mengelola pengguna (CRUD & *soft-delete*), **Verifikasi Konselor** (dokumen & *grace period*), serta **Master Data** (Aspek Catatan Reflektif, Dimensi Mood, Toggle Voucher).

## Catatan Revisi Dosen yang Wajib Terjawab di Laporan
1. **Justifikasi Elemen Gamifikasi (Bab 2):** Jelaskan secara teoretis mengapa elemen yang dipilih adalah *Daily Streak* (visual *Pohon Kehidupan*), *Achievements*, dan *Voucher* (bukan *leaderboard*/kompetisi) berdasarkan teori psikologi (misal *Self-Determination Theory* — *Autonomy, Competence, Relatedness*, serta *Loss Aversion* & *Intrinsic/Extrinsic Motivation*).
2. **Sumber Rasa Bangga & Kompetensi Tanpa Kompetisi (Bab 2 & 3):** Tekankan konsep *self-referenced competence* (pencapaian terhadap diri sendiri/pertumbuhan *Pohon Kehidupan*), *mastery* melalui *milestone* *Achievements*, serta *tangible reward* berupa *Voucher* konseling yang mendukung pemulihan, bukan perbandingan sosial yang justru berisiko memicu kecemasan pada konteks kesehatan mental.
3. **Pembuktian Rumusan Masalah (Bab 1, 5, 6):** Siapkan metrik pembuktian yang jelas untuk:
   - RM 1 (Digitalisasi & Efisiensi): Pengujian Black Box (100% fungsional berjalan) + perbandingan waktu/kemudahan alur manual vs digital (UAT/SUS).
   - RM 2 (Gamifikasi terhadap Motivasi & Retensi): Pengujian UAT/Kuesioner berbasis *User Engagement* / *Intrinsic Motivation* kepada responden komunitas dan/atau simulasi uji coba pemakaian harian.
4. **Pendekatan *Worst-Case Scenario* pada Activity Diagram (Bab 3):** Setiap diagram harus mencakup skenario gagal/pengecualian (validasi gagal, koneksi/timeout, jadwal sudah dipesan, pembayaran kedaluwarsa 15 menit, AI summary gagal/fallback, dsb.).
5. **Struktur Perancangan Bab 3:** Gabungkan Use Case Diagram, Skenario Use Case, Activity Diagram, dan Rancangan Antarmuka (UI) secara terstruktur dalam satu kesatuan subbab perancangan sistem.
6. **Aturan Daftar Pustaka:** Referensi utama wajib terbitan **2021–2026**. Referensi klasik/fondasi yang sangat krusial diperbolehkan maksimal tahun **2017**.

```

---

## 2. Kerangka Laporan Revisi (BAB 1 – BAB 6)

Berikut usulan struktur bab dan subbab yang sudah disesuaikan dengan realisasi sistem dan masukan dosen:

### Bagian Awal

* LEMBAR PENGESAHAN, PERNYATAAN ORISINALITAS, PERNYATAAN PUBLIKASI, PRAKATA
* ABSTRAK & ABSTRACT
* DAFTAR ISI, DAFTAR GAMBAR, DAFTAR TABEL, DAFTAR NOTASI/LAMBANG, DAFTAR SINGKATAN, DAFTAR ISTILAH

### BAB 1 PENDAHULUAN

* **1.1 Latar Belakang** *(Diperbarui: fokus aplikasi mobile Android Flutter, istilah "Catatan Reflektif", gamifikasi Streak Pohon Kehidupan + Achievements + Voucher, serta ringkasan AI berbasis LLM)*
* **1.2 Rumusan Masalah** *(Tetap 2 poin: Digitalisasi/Efisiensi & Gamifikasi/Motivasi-Retensi, selaras dengan pembuktian di Bab 5)*
* **1.3 Tujuan Pembahasan**
* **1.4 Ruang Lingkup** *(Diperbarui: Flutter Android, batasan gamifikasi non-kompetitif [Streak, Achievements, Voucher], AI Summary sebagai ringkasan pendukung bukan diagnosis medis)*
* **1.5 Sumber Data** *(Data Primer: Wawancara & Kuesioner/UAT; Data Sekunder: Literatur 2021–2026 & Dokumentasi Teman Berteduh)*
* **1.6 Sistematika Penyajian**

### BAB 2 KAJIAN TEORI

* **2.1 Pencatatan Reflektif Digital**
* 2.1.1 Manfaat Pencatatan Reflektif (*Expressive Writing*)
* 2.1.2 Pemantauan Suasana Hati (*Mood Tracking*)
* 2.1.3 Pemanfaatan *Large Language Model* (LLM) untuk Ringkasan Reflektif


* **2.2 Retensi Pengguna**
* 2.2.1 Konsep Retensi dan Pembentukan Kebiasaan (*Habit Formation*)
* 2.2.2 Faktor Pemicu Kejenuhan pada Aplikasi Pemantauan Mandiri


* **2.3 Gamifikasi dalam Kesehatan Mental**
* 2.3.1 Konsep Gamifikasi Non-Kompetitif (*Self-Referenced Competence* & *Self-Determination Theory*) *(Menjawab dosen: dari mana rasa bangga & kompetensi muncul tanpa leaderboard)*
* 2.3.2 Rasionalisasi Pemilihan Elemen Gamifikasi (*Daily Streak*, *Achievements*, dan *Voucher*) *(Menjawab dosen: alasan spesifik pemilihan ketiga elemen ini)*


* **2.4 Penelitian Terkait** *(Kajian literatur 2021–2026; menghapus paragraf K-Means dan menggantinya dengan integrasi Gamifikasi + Ringkasan AI + Konseling)*
* **2.5 Tinjauan Aplikasi Sejenis**
* 2.5.1 Daylio
* 2.5.2 SuperBetter
* 2.5.3 Riliv
* 2.5.4 Matriks Komparasi dan Celah Penelitian *(Ditambah kriteria: Ringkasan AI & Insentif Voucher)*



### BAB 3 ANALISIS DAN RANCANGAN SISTEM

* **3.1 Analisis Sistem Berjalan**
* 3.1.1 Deskripsi Proses Bisnis Saat Ini
* 3.1.2 *Business Process Model and Notation* (BPMN)


* **3.2 Analisis Kebutuhan Sistem**
* 3.2.1 Kebutuhan Fungsional *(Diperbarui sesuai 3 peran: Klien, Konselor, Admin — termasuk Midtrans, AI Summary, Verifikasi Konselor, Master Data, Gamifikasi Streak/Achievement/Voucher)*
* 3.2.2 Kebutuhan Non-Fungsional *(Keamanan RLS 28 tabel, Privasi data, Reliabilitas AI Fallback, Lokalisasi ID/EN)*


* **3.3 Perancangan Fungsional dan Antarmuka Sistem** *(Digabung sesuai saran agar tidak repetitif dan lebih padat)*
* 3.3.1 *Use Case Diagram*
* 3.3.2 Spesifikasi *Use Case*, *Activity Diagram* (*Worst-Case Scenario*), dan Rancangan Antarmuka (UI) *(Dikelompokkan per modul agar rapi, tidak terpecah 22 subbab terpisah)*:
* 3.3.2.1 Modul Autentikasi & Profil (Login, Registrasi, Edit Profil & Verifikasi Konselor)
* 3.3.2.2 Modul Catatan Reflektif & Ringkasan AI
* 3.3.2.3 Modul *Mood Tracker* (*Pohon Kehidupan*) & Ringkasan AI
* 3.3.2.4 Modul Gamifikasi (*Daily Streak*, *Achievements*, dan Klaim *Voucher*)
* 3.3.2.5 Modul Pemesanan Jadwal & Pembayaran Midtrans (BCA VA / QRIS v2, Auto-Expire 15 Menit)
* 3.3.2.6 Modul Sesi Konseling, Riwayat Klien, Catatan Konselor & *Mailbox*
* 3.3.2.7 Modul Administrasi (Kelola Pengguna, Verifikasi Konselor, Pantau Transaksi, Master Data)




* **3.4 Perancangan Basis Data**
* 3.4.1 Aturan Bisnis dan Arsitektur Basis Data *(Zero Nullable FK, Unified `user_data`, RLS, Trigger Notifikasi & Gamifikasi)*
* 3.4.2 *Entity Relationship Diagram* (ERD) *(Diperbarui ke skema realisasi 28 tabel public)*
* 3.4.3 Spesifikasi Tabel (Kamus Data) *(Dikelompokkan per modul: User & Verifikasi, Catatan Reflektif & Mood, Gamifikasi & Voucher, Konseling & Transaksi, Komunikasi & Sistem)*



### BAB 4 IMPLEMENTASI

* **4.1 Lingkungan Pengembangan dan Arsitektur Sistem** *(Flutter Android, Supabase PostgreSQL, Storage, Realtime, Edge Functions, Midtrans Sandbox, Gemini API)*
* **4.2 Implementasi Basis Data, Keamanan (RLS), dan Otomasi** *(Skema 28 tabel, RLS, Trigger Gamifikasi & Notifikasi, RPC `claim_eligible_monthly_vouchers`, `expire_overdue_pending_transactions`)*
* **4.3 Implementasi Integrasi Pihak Ketiga (*Edge Functions*)**
* 4.3.1 Integrasi Pembayaran Midtrans (`midtrans-payment` & `midtrans-webhook`)
* 4.3.2 Integrasi Ringkasan AI Gemini (`ai-summary` dengan strategi *timeout fallback*)


* **4.4 Implementasi Antarmuka dan Fungsionalitas Aplikasi**
* 4.4.1 Implementasi Sisi Klien (Beranda & *Pohon Kehidupan*, Catatan Reflektif, *Mood Tracker*, *Achievements* & *Voucher*, Booking & Pembayaran, *Mailbox*)
* 4.4.2 Implementasi Sisi Konselor (Dasbor, Manajemen Jadwal & Preset, Detail Klien & Catatan)
* 4.4.3 Implementasi Sisi Admin (Dasbor KPI, Kelola Pengguna & Verifikasi Konselor, Transaksi *Read-Only*, Master Data)



### BAB 5 PENGUJIAN

* **5.1 Skenario dan Metode Pengujian** *(Menjelaskan kaitan metode uji dengan pembuktian Rumusan Masalah 1 & 2)*
* **5.2 Pengujian Fungsional (*Black Box Testing*)** *(Mencakup skenario normal dan *worst-case* pada 3 peran, Midtrans, Gamifikasi, dan AI Summary)*
* **5.3 Pengujian Penerimaan Pengguna (*User Acceptance Test* / Evaluasi Gamifikasi)** *(Mengukur efisiensi pencatatan digital vs manual serta dampak gamifikasi terhadap motivasi & retensi pengguna)*
* **5.4 Analisis Hasil Pengujian** *(Pembahasan langsung yang membuktikan Rumusan Masalah 1 & 2 terjawab)*

### BAB 6 SIMPULAN DAN SARAN

* **6.1 Simpulan** *(2 butir utama yang menjawab langsung Rumusan Masalah 1 & 2)*
* **6.2 Saran** *(Pengembangan lanjutan seperti RAG `pgvector` untuk AI Summary, dukungan iOS, dan evaluasi retensi jangka panjang)*

### DAFTAR PUSTAKA

* Seluruh referensi diperbarui ke rentang **2021–2026** (maksimal **2017** hanya jika teori fondasi sangat krusial).