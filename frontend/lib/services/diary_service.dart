/// Kontrak layanan dan implementasi mock untuk pengelolaan data Diary.
library;

import '../models/diary/diary.dart';
import '../models/diary/diary_aspect.dart';
import '../models/diary/diary_detail.dart';

/// Kontrak layanan CRUD untuk halaman [Diary], relasi [DiaryDetail],
/// serta pengambilan daftar aspek aktif dari master [DiaryAspect].
abstract class DiaryService {
  /// Mengambil daftar aspek yang aktif untuk pembuatan halaman baru berdasarkan
  /// daftar [DiaryAspect.activeAspectIds] yang dicocokkan ke master aspek.
  Future<List<DiaryAspect>> getFormAspects();

  /// Mengambil seluruh halaman diary aktif milik [userId] terurut dari yang terbaru.
  Future<List<Diary>> getDiaries(String userId);

  /// Membuat halaman diary baru beserta isi refleksi per aspek ([aspectContents]).
  Future<Diary> createDiary({
    required String userId,
    required String title,
    required List<DiaryAspect> aspects,
    required Map<String, String> aspectContents,
  });

  /// Memperbarui judul dan isi refleksi pada halaman [diary] yang masih berada
  /// di hari pembuatannya (sebelum pukul 23:59 waktu lokal).
  Future<Diary> updateDiary(Diary diary);

  /// Menghapus halaman diary berdasarkan [diaryId].
  Future<void> deleteDiary(String diaryId);
}

class _SeedDiaryTemplate {
  final String title;
  final List<String?> contents;

  const _SeedDiaryTemplate({required this.title, required this.contents});
}

/// Implementasi mock [DiaryService] untuk kebutuhan pengembangan lokal.
class MockDiaryService implements DiaryService {
  /// Master aspek yang tersedia di sistem (simulasi tabel `diary_aspects`).
  final List<DiaryAspect> _masterAspects = List<DiaryAspect>.from(
    DiaryAspect.defaultMasterAspects,
  );

  static final List<Diary> _diaries = _buildSeedDiaries();

  static List<Diary> _buildSeedDiaries() {
    final aspects = DiaryAspect.defaultMasterAspects;
    final now = DateTime.now();
    const userId = '278392';

    const currentMonthTemplates = <_SeedDiaryTemplate>[
      _SeedDiaryTemplate(
        title: 'Kedamaian Hari Ini',
        contents: [
          'Bersyukur pagi ini bisa memulai hari dengan doa yang tenang sebelum beraktivitas.',
          null,
          'Hati terasa lebih ringan setelah mencatat hal-hal kecil yang berjalan baik.',
          'Tidur cukup 7 jam dan menyempatkan jalan kaki sore 20 menit.',
          'Menyelesaikan perancangan tampilan baru untuk aplikasi tugas akhir.',
        ],
      ),
      _SeedDiaryTemplate(
        title: 'Belajar Mengatur Ritme',
        contents: [
          'Mengambil jeda 10 menit di siang hari untuk mengucap syukur atas kekuatan yang diberikan.',
          'Membantu adik mengecek tugas kuliahnya dan berbincang santai saat makan malam.',
          'Sempat merasa terburu-buru di pagi hari, tetapi kembali tenang setelah menyusun prioritas.',
          'Membawa botol minum sendiri dan mengurangi minuman manis sepanjang hari.',
          null,
        ],
      ),
      _SeedDiaryTemplate(
        title: 'Menemukan Tenang di Tengah Padat',
        contents: [
          'Belajar berserah saat jadwal kegiatan kampus terasa sangat padat.',
          'Menemani teman berdiskusi dan mendengarkan ceritanya dengan penuh perhatian.',
          null,
          'Peregangan ringan selama 15 menit sebelum tidur membantu tubuh lebih rileks.',
          'Merapikan struktur komponen UI agar lebih konsisten dan mudah dipelihara.',
        ],
      ),
      _SeedDiaryTemplate(
        title: 'Syukur Atas Pertolongan Kecil',
        contents: [
          'Merasakan penyertaan Tuhan lewat kelancaran urusan administrasi hari ini.',
          'Menyapa dan menanyakan kabar sahabat lama yang sudah jarang bertemu.',
          'Merasa hangat dan dihargai setelah mendapat masukan membangun dari dosen pembimbing.',
          null,
          'Membaca dokumentasi Flutter tentang manajemen scroll dan sliver layout.',
        ],
      ),
      _SeedDiaryTemplate(
        title: 'Langkah Awal Minggu Ini',
        contents: [
          'Menyerahkan rencana minggu ini dalam doa agar setiap keputusan bijaksana.',
          null,
          'Pikiran cukup jernih dan bersemangat menyambut target baru.',
          'Sarapan tepat waktu dan berolahraga ringan di pagi hari.',
          'Menyusun daftar target mingguan untuk pengerjaan skripsi dan kegiatan organisasi.',
        ],
      ),
    ];

    const archiveMonth1Templates = <_SeedDiaryTemplate>[
      _SeedDiaryTemplate(
        title: 'Perjalanan yang Sulit Namun Bermakna',
        contents: [
          'Mengingat kembali bahwa setiap proses bertumbuh membutuhkan kesabaran.',
          'Berterima kasih kepada keluarga yang selalu mendukung dari rumah.',
          'Sempat lelah di siang hari, namun perlahan membaik setelah beristirahat sejenak.',
          null,
          null,
        ],
      ),
      _SeedDiaryTemplate(
        title: 'Menghargai Proses Belajar',
        contents: [
          'Bersyukur atas ketekunan yang Tuhan berikan saat memecahkan bug yang rumit.',
          null,
          'Puas dan lega ketika solusi akhirnya berjalan sesuai harapan.',
          'Menjaga jam tidur agar tidak begadang melewati tengah malam.',
          'Berhasil menyelesaikan integrasi layanan data mock untuk modul diary.',
        ],
      ),
      _SeedDiaryTemplate(
        title: 'Waktu Berkualitas Bersama Keluarga',
        contents: [
          'Mengucap syukur atas kesehatan orang tua dan suasana rumah yang hangat.',
          'Makan malam bersama dan berbagi cerita tentang kesibukan masing-masing.',
          'Hati terasa penuh sukacita dan damai.',
          'Berjalan santai di sekitar komplek pada sore hari.',
          null,
        ],
      ),
      _SeedDiaryTemplate(
        title: 'Menata Ulang Fokus',
        contents: [
          'Meminta hikmat agar tidak mudah terdistraksi oleh hal-hal yang kurang penting.',
          'Mengucapkan terima kasih kepada rekan tim yang membantu menyiapkan acara.',
          'Sedikit cemas memikirkan tenggat waktu, namun terbantu setelah memecah tugas menjadi bagian kecil.',
          null,
          'Menyusun kerangka presentasi sidang dengan alur yang lebih ringkas.',
        ],
      ),
      _SeedDiaryTemplate(
        title: 'Jeda Sejenak di Akhir Pekan',
        contents: [
          'Menikmati waktu saat teduh pagi tanpa terburu-buru.',
          'Menghubungi kerabat untuk sekadar menyapa dan mendoakan.',
          'Merasa segar kembali setelah beristirahat penuh dari layar laptop.',
          'Tidur siang singkat dan memperbanyak konsumsi sayur serta buah.',
          null,
        ],
      ),
    ];

    const archiveMonth2Templates = <_SeedDiaryTemplate>[
      _SeedDiaryTemplate(
        title: 'Langkah Kecil di Tengah Hujan',
        contents: [
          'Bersyukur tetap diberi ketenangan saat menghadapi perubahan jadwal mendadak.',
          null,
          'Sedikit lelah namun merasa lega setelah menuliskan isi pikiran.',
          null,
          'Membaca kembali catatan perancangan sistem dan skema basis data.',
        ],
      ),
      _SeedDiaryTemplate(
        title: 'Belajar Mendengarkan Lebih Dalam',
        contents: [
          'Belajar menahan diri untuk tidak terburu-buru menghakimi situasi.',
          'Hadir mendampingi teman yang sedang menghadapi masa sulit.',
          'Merasa bersyukur bisa menjadi pendengar yang baik hari ini.',
          'Minum air putih lebih banyak dan membatasi kafein di sore hari.',
          null,
        ],
      ),
      _SeedDiaryTemplate(
        title: 'Keberanian Mencoba Hal Baru',
        contents: [
          'Berdoa memohon keberanian saat mempresentasikan ide di depan banyak orang.',
          null,
          'Awalnya gugup, namun berubah menjadi percaya diri seiring berjalannya diskusi.',
          null,
          'Mengeksplorasi desain antarmuka yang lebih bersih dan ramah pembaca.',
        ],
      ),
      _SeedDiaryTemplate(
        title: 'Menjaga Konsistensi Harian',
        contents: [
          'Mengucap syukur untuk kesempatan baru yang terbuka hari ini.',
          'Berbagi catatan kuliah dengan teman sekelas yang berhalangan hadir.',
          null,
          'Berolahraga bulu tangkis bersama teman kampus untuk menjaga kebugaran.',
          'Menyelesaikan latihan algoritma dan struktur data tepat waktu.',
        ],
      ),
      _SeedDiaryTemplate(
        title: 'Refleksi Pertengahan Semester',
        contents: [
          'Melihat ke belakang dan menyadari betapa banyak pertolongan Tuhan sejauh ini.',
          'Berdiskusi hangat dengan mentor mengenai rencana karier setelah lulus.',
          'Merasa lebih terarah dan tenang menghadapi sisa semester.',
          'Merapikan jadwal tidur agar bangun lebih pagi.',
          null,
        ],
      ),
    ];

    const archiveMonth3Templates = <_SeedDiaryTemplate>[
      _SeedDiaryTemplate(
        title: 'Memulai Kebiasaan Menulis',
        contents: [
          'Bersyukur menemukan cara sederhana untuk mengevaluasi hari di hadapan Tuhan.',
          'Mengapresiasi dukungan sahabat yang selalu mengingatkan untuk menjaga kesehatan.',
          'Merasa lega karena beban pikiran dapat dituangkan lewat tulisan.',
          null,
          'Mulai merancang konsep fitur refleksi 5 aspek kehidupan.',
        ],
      ),
      _SeedDiaryTemplate(
        title: 'Sore yang Tenang di Kampus',
        contents: [
          'Menikmati langit sore sambil mengucap syukur atas hari yang produktif.',
          'Bekerja sama dengan panitia acara mahasiswa dengan suasana yang akrab.',
          null,
          'Jalan kaki dari gedung kuliah menuju tempat makan daripada naik kendaraan.',
          'Menyusun aset visual dan jadwal kegiatan dengan rapi.',
        ],
      ),
      _SeedDiaryTemplate(
        title: 'Belajar Menerima Keterbatasan',
        contents: [
          'Menyadari bahwa tidak semua hal harus selesai sempurna dalam satu hari.',
          null,
          'Sempat kecewa karena rencana tertunda, tetapi belajar berdamai dengan keadaan.',
          'Istirahat lebih awal agar energi pulih untuk esok hari.',
          null,
        ],
      ),
      _SeedDiaryTemplate(
        title: 'Sukacita dalam Hal Sederhana',
        contents: [
          'Bersyukur atas makanan hangat dan percakapan ringan bersama teman.',
          'Membantu mengarahkan mahasiswa baru saat kegiatan pengenalan kampus.',
          'Hati terasa gembira melihat antusiasme peserta acara.',
          null,
          'Melatih kemampuan komunikasi dan koordinasi tim di lapangan.',
        ],
      ),
      _SeedDiaryTemplate(
        title: 'Menutup Bulan dengan Syukur',
        contents: [
          'Mengucap syukur atas seluruh pelajaran yang didapat sepanjang bulan ini.',
          'Mengirim pesan terima kasih kepada orang-orang yang banyak membantu.',
          'Damai dan siap melangkah ke bulan berikutnya.',
          'Menjaga pola makan teratur dan peregangan rutin.',
          'Mengevaluasi pencapaian belajar dan menuliskan target bulan depan.',
        ],
      ),
    ];

    final result = <Diary>[];
    var sequence = 1;

    Diary buildDiaryFromTemplate({
      required DateTime date,
      required _SeedDiaryTemplate template,
    }) {
      final diaryId = Diary.generateDiaryId(
        userId: userId,
        date: date,
        dailyIndex: sequence++,
      );
      final details = List.generate(aspects.length, (i) {
        final aspect = aspects[i];
        final content = i < template.contents.length
            ? template.contents[i]
            : null;
        return DiaryDetail(
          detailId: '${diaryId}_${aspect.aspectId}',
          diaryId: diaryId,
          aspectId: aspect.aspectId,
          aspect: aspect,
          content: content,
          updatedAt: date,
        );
      });

      return Diary(
        diaryId: diaryId,
        userId: userId,
        title: template.title,
        details: details,
        createdAt: date,
        updatedAt: date,
      );
    }

    // 1. 5 Diary pada bulan berjalan (hari ini hingga 4 hari ke belakang)
    for (var i = 0; i < currentMonthTemplates.length; i++) {
      final targetDay = (now.day - i).clamp(1, 28);
      final resolvedDay = now.day >= 5 ? now.day - i : targetDay;
      final date = DateTime(
        now.year,
        now.month,
        resolvedDay,
        i == 0 ? 8 : 20 - i,
        15 + (i * 5),
      );
      result.add(
        buildDiaryFromTemplate(date: date, template: currentMonthTemplates[i]),
      );
    }

    // 2. Masing-masing 5 Diary untuk 3 bulan sebelumnya (total 15 arsip)
    final archiveGroups = <List<_SeedDiaryTemplate>>[
      archiveMonth1Templates,
      archiveMonth2Templates,
      archiveMonth3Templates,
    ];
    const archiveDays = [26, 21, 16, 11, 5];

    for (var m = 0; m < archiveGroups.length; m++) {
      final templates = archiveGroups[m];
      final monthOffset = m + 1; // 1, 2, dan 3 bulan lalu
      for (var i = 0; i < templates.length; i++) {
        final date = DateTime(
          now.year,
          now.month - monthOffset,
          archiveDays[i],
          19,
          10 + (i * 8),
        );
        result.add(buildDiaryFromTemplate(date: date, template: templates[i]));
      }
    }

    return result;
  }

  @override
  Future<List<DiaryAspect>> getFormAspects() async {
    await Future.delayed(const Duration(milliseconds: 120));
    final aspectById = {
      for (final aspect in _masterAspects)
        if (aspect.isActive) aspect.aspectId: aspect,
    };

    final resolved = <DiaryAspect>[];
    for (final id in DiaryAspect.activeAspectIds) {
      final matched = aspectById[id];
      if (matched != null) {
        resolved.add(matched);
      }
    }
    return resolved;
  }

  @override
  Future<List<Diary>> getDiaries(String userId) async {
    await Future.delayed(const Duration(milliseconds: 220));
    final active =
        _diaries.where((d) => !d.isDeleted && d.userId == userId).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return active;
  }

  @override
  Future<Diary> createDiary({
    required String userId,
    required String title,
    required List<DiaryAspect> aspects,
    required Map<String, String> aspectContents,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final now = DateTime.now();
    final newId = Diary.generateDiaryId(
      userId: userId,
      date: now,
      dailyIndex: _diaries.length + 1,
    );

    final details = aspects.map((aspect) {
      final rawText = aspectContents[aspect.aspectId]?.trim();
      return DiaryDetail(
        detailId: '${newId}_${aspect.aspectId}',
        diaryId: newId,
        aspectId: aspect.aspectId,
        aspect: aspect,
        content: (rawText == null || rawText.isEmpty) ? null : rawText,
        updatedAt: now,
      );
    }).toList();

    final created = Diary(
      diaryId: newId,
      userId: userId,
      title: title.trim(),
      details: details,
      createdAt: now,
      updatedAt: now,
    );

    _diaries.add(created);
    return created;
  }

  @override
  Future<Diary> updateDiary(Diary diary) async {
    if (!diary.canEdit) {
      throw StateError(
        'Batas waktu penyuntingan diary (23:59 di hari yang sama) telah berakhir.',
      );
    }

    await Future.delayed(const Duration(milliseconds: 250));
    final now = DateTime.now();
    final updated = diary.copyWith(updatedAt: now);
    final index = _diaries.indexWhere((d) => d.diaryId == diary.diaryId);
    if (index != -1) {
      _diaries[index] = updated;
    }
    return updated;
  }

  @override
  Future<void> deleteDiary(String diaryId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _diaries.indexWhere((d) => d.diaryId == diaryId);
    if (index != -1) {
      _diaries[index] = _diaries[index].copyWith(deletedAt: DateTime.now());
    }
  }
}
