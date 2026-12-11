/// Modul layanan analisis psikologis dan refleksi suasana hati harian.
library;

import '../core/l10n/app_i18n.dart';
import '../models/mood/mood_detail.dart';
import '../models/mood/mood_dimension.dart';
import '../models/mood/mood_level.dart';
import '../models/mood/mood_record.dart';

/// Hasil analisis untuk satu dimensi emosi berdasarkan kelompok skor.
class MoodDimensionAnalysis {
  final MoodDimension dimension;
  final int score;
  final int bucketUpperBound;
  final String scoreRangeLabel;
  final String headline;
  final String insight;
  final String suggestion;

  const MoodDimensionAnalysis({
    required this.dimension,
    required this.score,
    required this.bucketUpperBound,
    required this.scoreRangeLabel,
    required this.headline,
    required this.insight,
    required this.suggestion,
  });
}

/// Hasil sintesis analisis menyeluruh untuk satu catatan [MoodRecord].
class MoodOverallAnalysis {
  final MoodLevel overallLevel;
  final double averageScore;
  final String headline;
  final String summary;
  final MoodDimensionAnalysis? positiveHighlight;
  final MoodDimensionAnalysis? attentionHighlight;
  final List<MoodDimensionAnalysis> dimensionAnalyses;

  const MoodOverallAnalysis({
    required this.overallLevel,
    required this.averageScore,
    required this.headline,
    required this.summary,
    this.positiveHighlight,
    this.attentionHighlight,
    required this.dimensionAnalyses,
  });
}

/// Kontrak layanan analisis suasana hati (siap diganti dengan AI/RAG di masa depan).
abstract class MoodAnalysisService {
  MoodDimensionAnalysis analyzeDimension(MoodDimension dimension, int score);
  MoodOverallAnalysis analyzeRecord(MoodRecord record);
}

/// Implementasi berbasis aturan modular (mendukung skala 1–5 maupun 1–10
/// serta ID dimensi dinamis dari Supabase).
class RuleBasedMoodAnalysisService implements MoodAnalysisService {
  const RuleBasedMoodAnalysisService();

  static int bucketUpperBoundFor(int score) {
    final clamped = score.clamp(1, 10);
    if (clamped <= 2) return 2;
    if (clamped <= 4) return 4;
    if (clamped <= 6) return 6;
    if (clamped <= 8) return 8;
    return 10;
  }

  static String _rangeLabelFor(int upperBound) {
    switch (upperBound) {
      case 2:
        return '1–2';
      case 4:
        return '3–4';
      case 6:
        return '5–6';
      case 8:
        return '7–8';
      default:
        return '9–10';
    }
  }

  static String _resolveMatrixKey(MoodDimension dimension) {
    final probe =
        '${dimension.dimensionId.toLowerCase()} ${dimension.label.toLowerCase()}';
    if (probe.contains('bahagia')) return 'bahagia';
    if (probe.contains('tenang')) return 'tenang';
    if (probe.contains('puas')) return 'puas';
    if (probe.contains('energi')) return 'energi';
    if (probe.contains('cemas') || probe.contains('stres')) return 'cemas';
    if (probe.contains('marah')) return 'marah';
    if (probe.contains('sedih')) return 'sedih';
    return dimension.dimensionId.toLowerCase();
  }

  static const Map<String, Map<int, _BucketCopy>> _analysisMatrix = {
    'bahagia': {
      2: _BucketCopy(
        headline: 'Ruang Hati Sedang Redup',
        insight: 'Kegembiraan terasa sangat tipis hari ini. Tidak apa-apa memberi ruang bagi diri sendiri untuk berjalan pelan tanpa memaksakan senyum.',
        suggestion: 'Lakukan satu aktivitas ringan yang menenangkan tanpa tekanan target.',
      ),
      4: _BucketCopy(
        headline: 'Percikan Hangat yang Masih Malu',
        insight: 'Ada sedikit rasa nyaman yang hadir, meski belum sepenuhnya mekar sepanjang hari.',
        suggestion: 'Sadari dan catat satu hal sederhana yang tetap berjalan baik hari ini.',
      ),
      6: _BucketCopy(
        headline: 'Keseimbangan yang Tenang',
        insight: 'Suasana hatimu berada di titik stabil—cukup hangat untuk menjalani rutinitas dengan wajar dan realistis.',
        suggestion: 'Pertahankan ritme harianmu dan sisihkan waktu untuk beristirahat cukup.',
      ),
      8: _BucketCopy(
        headline: 'Hati yang Cerah dan Bersyukur',
        insight: 'Kegembiraan mengalir cukup kuat hari ini dan membantu menjaga pandangan tetap positif.',
        suggestion: 'Bagikan sapaan hangat atau apresiasi kecil kepada orang di sekitarmu.',
      ),
      10: _BucketCopy(
        headline: 'Sukacita Penuh yang Meluap',
        insight: 'Hari ini dipenuhi rasa syukur dan keceriaan yang tinggi. Momen ini menjadi penguat batin yang berharga.',
        suggestion: 'Abadikan cerita hari ini di halaman diary sebagai pengingat di masa depan.',
      ),
    },
    'puas': {
      2: _BucketCopy(
        headline: 'Merasa Belum Cukup',
        insight: 'Ada rasa hampa atau kurang puas terhadap hasil hari ini. Ingat bahwa nilai dirimu tidak hanya diukur dari pencapaian instan.',
        suggestion: 'Evaluasi satu langkah kecil saja yang bisa diperbaiki besok tanpa menghakimi diri.',
      ),
      4: _BucketCopy(
        headline: 'Langkah Awal yang Masih Mengganjal',
        insight: 'Beberapa hal terasa belum berjalan sesuai harapan, sehingga hati masih menyisakan tanda tanya.',
        suggestion: 'Apresiasi usaha yang sudah kamu keluarkan hari ini meski hasilnya belum sempurna.',
      ),
      6: _BucketCopy(
        headline: 'Cukup dan Bertumbuh',
        insight: 'Kamu menerima proses hari ini dengan cukup lapang sambil tetap melihat ruang untuk bertumbuh.',
        suggestion: 'Tutup daftar tugas hari ini dengan rasa syukur atas hal yang sudah selesai.',
      ),
      8: _BucketCopy(
        headline: 'Rasa Utuh atas Proses Hari Ini',
        insight: 'Kamu mampu menghargai usaha dan progresmu dengan sehat. Rasa cukup ini menopang ketenangan batin.',
        suggestion: 'Gunakan momentum ini untuk menyusun prioritas esok hari secara terukur.',
      ),
      10: _BucketCopy(
        headline: 'Kepenuhan Hati yang Mendalam',
        insight: 'Rasa syukur dan kepuasan atas perjalanan hari ini sangat utuh dan bermakna.',
        suggestion: 'Nikmati fase tenang ini sejenak sebelum terburu-buru mengejar target berikutnya.',
      ),
    },
    'energi': {
      2: _BucketCopy(
        headline: 'Daya Tubuh dan Batin Sangat Rendah',
        insight: 'Energimu berada di titik sangat rendah dan tubuh memberi sinyal kuat untuk segera memulihkan diri.',
        suggestion: 'Prioritaskan tidur lebih awal, perbanyak minum air putih, dan tunda agenda non-esensial.',
      ),
      4: _BucketCopy(
        headline: 'Ritme Melambat dan Butuh Jeda',
        insight: 'Stamina mulai menurun di tengah padatnya aktivitas sehingga konsentrasi lebih mudah terpecah.',
        suggestion:
            'Ambil jeda istirahat singkat 15–20 menit jauh dari layar gawai.',
      ),
      6: _BucketCopy(
        headline: 'Stamina Terjaga Secukupnya',
        insight: 'Energimu cukup memadai untuk menuntaskan kebutuhan utama hari ini tanpa kelelahan berlebih.',
        suggestion:
            'Jaga jam tidur malam ini agar kebugaran esok hari tetap stabil.',
      ),
      8: _BucketCopy(
        headline: 'Vitalitas Segar dan Siap Bergerak',
        insight: 'Tubuh dan pikiran terasa bertenaga serta responsif menghadapi tantangan hari ini.',
        suggestion: 'Arahkan energi baik ini pada pekerjaan atau karya yang paling bermakna.',
      ),
      10: _BucketCopy(
        headline: 'Daya Hidup Penuh dan Prima',
        insight: 'Kamu berada dalam kondisi fisik dan mental yang sangat bersemangat dan produktif.',
        suggestion: 'Tetap sisakan ruang pendinginan di malam hari agar tubuh tidak kelelahan.',
      ),
    },
    'cemas': {
      2: _BucketCopy(
        headline: 'Pikiran Jernih dan Terkendali',
        insight: 'Kekhawatiran berada di titik minimal sehingga pikiranmu cukup lapang untuk fokus pada saat ini.',
        suggestion:
            'Pertahankan kebiasaan baik yang membuat pikiranmu tetap teratur.',
      ),
      4: _BucketCopy(
        headline: 'Riak Kecil yang Mudah Ditenangkan',
        insight: 'Ada sedikit hal yang sempat terlintas di pikiran, namun masih dapat kamu kelola dengan tenang.',
        suggestion: 'Tarik napas perlahan saat mulai merasa terburu-buru.',
      ),
      6: _BucketCopy(
        headline: 'Pikiran Mulai Ramai',
        insight: 'Sejumlah kekhawatiran mulai meminta perhatian lebih besar di dalam pikiranmu hari ini.',
        suggestion: 'Tuliskan hal-hal yang bisa kamu kendalikan hari ini dan lepaskan sisanya sementara.',
      ),
      8: _BucketCopy(
        headline: 'Beban Pikiran Cukup Intens',
        insight: 'Kecemasan terasa cukup kuat menyita ruang batin dan membuat tubuh ikut terasa tegang.',
        suggestion: 'Perlambat tempo aktivitas dan pecah masalah menjadi satu langkah kecil yang nyata.',
      ),
      10: _BucketCopy(
        headline: 'Pikiran Sangat Penuh dan Tegang',
        insight: 'Tingkat kecemasan berada di puncak sehingga batin membutuhkan ruang aman untuk ditenangkan.',
        suggestion: 'Jauhkan diri sejenak dari pemicu stres dan pertimbangkan bercerita kepada konselor atau orang tepercaya.',
      ),
    },
    'marah': {
      2: _BucketCopy(
        headline: 'Hati Teduh dan Lapang',
        insight: 'Emosimu sangat stabil dan tidak mudah terpancing oleh situasi yang kurang nyaman.',
        suggestion: 'Terus rawat kesabaran dan kejernihan dalam berkomunikasi.',
      ),
      4: _BucketCopy(
        headline: 'Gesekan Ringan yang Cepat Reda',
        insight: 'Sempat muncul rasa kurang nyaman sesaat, namun kamu mampu mengendalikannya sebelum meluap.',
        suggestion:
            'Beri jeda sejenak sebelum menanggapi hal yang memicu rasa kesal.',
      ),
      6: _BucketCopy(
        headline: 'Mulai Ada Ketegangan Emosi',
        insight: 'Sesuatu mengusik batas kenyamananmu hari ini sehingga emosi terasa lebih sensitif.',
        suggestion: 'Ambil jarak beberapa menit dari situasi pemicu sebelum mengambil keputusan.',
      ),
      8: _BucketCopy(
        headline: 'Emosi Menghangat dan Butuh Ruang',
        insight: 'Rasa kesal atau frustrasi terasa cukup kuat dan perlu disalurkan secara sehat agar tidak menumpuk.',
        suggestion: 'Lakukan peregangan fisik ringan atau tuangkan isi hatimu secara jujur di diary.',
      ),
      10: _BucketCopy(
        headline: 'Amarah di Titik Puncak',
        insight: 'Emosi terasa sangat panas dan menekan sehingga berisiko memicu reaksi impulsif.',
        suggestion: 'Menjauhlah sementara dari sumber pemicu, atur napas perlahan, dan tenangkan diri terlebih dahulu.',
      ),
    },
    'sedih': {
      2: _BucketCopy(
        headline: 'Hati Ringan Tanpa Awan Berat',
        insight: 'Kesedihan hampir tidak terasa hari ini; ruang batinmu cukup lega untuk menikmati keseharian.',
        suggestion: 'Syukuri kelegaan hati ini dan jaga ritme keseharianmu.',
      ),
      4: _BucketCopy(
        headline: 'Sendu Tipis yang Wajar',
        insight: 'Ada sedikit nuansa melankolis yang singgah sebentar, namun tidak menghalangi langkahmu.',
        suggestion: 'Dengarkan musik yang menenangkan atau berbincang ringan dengan orang terdekat.',
      ),
      6: _BucketCopy(
        headline: 'Hati Sedang Melunak',
        insight: 'Rasa sedih hadir di tingkat menengah dan mengajakmu untuk lebih peka terhadap kebutuhan batin.',
        suggestion: 'Akui perasaan sedih tersebut dengan lembut tanpa menyalahkan diri sendiri.',
      ),
      8: _BucketCopy(
        headline: 'Beban Emosional Terasa Berat',
        insight: 'Kesedihan menyelimuti harimu cukup dalam sehingga batin terasa lebih rapuh dari biasanya.',
        suggestion: 'Izinkan dirimu beristirahat emosional dan cari kehangatan dari doa atau sahabat dekat.',
      ),
      10: _BucketCopy(
        headline: 'Duka dan Kelelahan Batin Mendalam',
        insight: 'Hati terasa sangat berat hari ini. Kamu tidak harus memikul seluruh beban ini sendirian.',
        suggestion: 'Pertimbangkan menjadwalkan sesi bersama konselor jika membutuhkan ruang aman untuk didengarkan.',
      ),
    },
    'tenang': {
      2: _BucketCopy(
        headline: 'Batin Terasa Gelisah dan Tergesa',
        insight: 'Ketenangan sulit ditemukan hari ini karena pikiran bergerak terlalu cepat ke banyak arah.',
        suggestion: 'Luangkan 5–10 menit hening tanpa layar ponsel untuk menurunkan ritme pikiran.',
      ),
      4: _BucketCopy(
        headline: 'Hening yang Masih Terpecah',
        insight: 'Kamu mulai mencari jeda, meski ketenangan masih mudah terganggu oleh kesibukan sekitar.',
        suggestion: 'Fokus pada pernapasan dan selesaikan satu aktivitas pada satu waktu.',
      ),
      6: _BucketCopy(
        headline: 'Damai yang Cukup Stabil',
        insight: 'Ketenangan batin terjaga di titik seimbang sehingga kamu mampu melewati dinamika hari ini.',
        suggestion:
            'Pertahankan kebiasaan jeda singkat di sela aktivitas harianmu.',
      ),
      8: _BucketCopy(
        headline: 'Teduh dan Selaras',
        insight: 'Rasa damai hadir cukup kuat menemani aktivitasmu dan membuatmu lebih jernih mengambil sikap.',
        suggestion: 'Syukuri ruang teduh ini dalam doa atau refleksi singkat malam ini.',
      ),
      10: _BucketCopy(
        headline: 'Keteduhan Batin yang Mendalam',
        insight: 'Kamu merasakan kedamaian dan keutuhan batin yang sangat dalam sepanjang hari ini.',
        suggestion: 'Catat hal-hal yang membantumu menjaga keteduhan ini sebagai bekal hari berikutnya.',
      ),
    },
  };

  @override
  MoodDimensionAnalysis analyzeDimension(MoodDimension dimension, int score) {
    final clamped = score.clamp(1, dimension.maxScore);
    final normalizedToTen = dimension.maxScore <= 5 ? (clamped * 2) : clamped;
    final upperBound = bucketUpperBoundFor(normalizedToTen);
    final rangeLabel = dimension.maxScore <= 5
        ? '$clamped/${dimension.maxScore}'
        : _rangeLabelFor(upperBound);
    final dimensionBuckets = _analysisMatrix[_resolveMatrixKey(dimension)];
    final copy =
        dimensionBuckets?[upperBound] ??
        _fallbackCopy(dimension: dimension, upperBound: upperBound);

    return MoodDimensionAnalysis(
      dimension: dimension,
      score: clamped,
      bucketUpperBound: upperBound,
      scoreRangeLabel: rangeLabel,
      headline: copy.headline,
      insight: copy.insight,
      suggestion: copy.suggestion,
    );
  }

  @override
  MoodOverallAnalysis analyzeRecord(MoodRecord record) {
    final ordered = record.orderedDetails;
    final analyses = ordered
        .map((detail) => analyzeDimension(detail.dimension, detail.score))
        .toList();

    final avg = record.overallAverage;
    final level = record.overallLevel;

    MoodDetail? strongestPositive;
    MoodDetail? highestNegative;

    for (final detail in ordered) {
      if (detail.dimension.isNegative) {
        if (highestNegative == null || detail.score > highestNegative.score) {
          highestNegative = detail;
        }
      } else {
        if (strongestPositive == null ||
            detail.score > strongestPositive.score) {
          strongestPositive = detail;
        }
      }
    }

    final positiveHighlight = strongestPositive != null
        ? analyzeDimension(strongestPositive.dimension, strongestPositive.score)
        : null;

    final negativeThreshold =
        (highestNegative != null && highestNegative.dimension.maxScore <= 5)
        ? 4
        : 5;
    final attentionHighlight =
        (highestNegative != null && highestNegative.score >= negativeThreshold)
        ? analyzeDimension(highestNegative.dimension, highestNegative.score)
        : null;

    return MoodOverallAnalysis(
      overallLevel: level,
      averageScore: avg,
      headline: _overallHeadline(level),
      summary: _composeOverallSummary(
        level: level,
        positiveHighlight: positiveHighlight,
        attentionHighlight: attentionHighlight,
      ),
      positiveHighlight: positiveHighlight,
      attentionHighlight: attentionHighlight,
      dimensionAnalyses: analyses,
    );
  }

  String _overallHeadline(MoodLevel level) {
    return switch (level) {
      MoodLevel.veryLow => AppI18n.t('mood_ai_very_low_judul'),
      MoodLevel.low => AppI18n.t('mood_ai_low_judul'),
      MoodLevel.balance => AppI18n.t('mood_ai_balance_judul'),
      MoodLevel.high => AppI18n.t('mood_ai_high_judul'),
      MoodLevel.veryHigh => AppI18n.t('mood_ai_very_high_judul'),
    };
  }

  String _composeOverallSummary({
    required MoodLevel level,
    required MoodDimensionAnalysis? positiveHighlight,
    required MoodDimensionAnalysis? attentionHighlight,
  }) {
    final buffer = StringBuffer();

    switch (level) {
      case MoodLevel.veryLow:
        buffer.write(
          'Secara keseluruhan, beban emosional hari ini terasa cukup berat dan menguras energi batinmu. ',
        );
        break;
      case MoodLevel.low:
        buffer.write(
          'Secara keseluruhan, suasana hatimu cenderung menurun dan membutuhkan ruang jeda yang lebih ramah. ',
        );
        break;
      case MoodLevel.balance:
        buffer.write(
          'Secara keseluruhan, dinamika emosimu berada dalam rentang yang stabil dan terkendali. ',
        );
        break;
      case MoodLevel.high:
        buffer.write(
          'Secara keseluruhan, kamu mampu merawat keseimbangan emosi dengan baik sepanjang hari ini. ',
        );
        break;
      case MoodLevel.veryHigh:
        buffer.write(
          'Secara keseluruhan, kondisi batinmu berada pada tingkat harmoni dan keteduhan yang sangat tinggi. ',
        );
        break;
    }

    if (positiveHighlight != null) {
      buffer.write(
        'Aspek ${positiveHighlight.dimension.label} (${positiveHighlight.score}/${positiveHighlight.dimension.maxScore} — ${positiveHighlight.headline}) menjadi penopang utama hari ini. ',
      );
    }

    if (attentionHighlight != null) {
      buffer.write(
        'Di sisi lain, ${attentionHighlight.dimension.label} (${attentionHighlight.score}/${attentionHighlight.dimension.maxScore} — ${attentionHighlight.headline}) perlu disadari dengan lembut. ${attentionHighlight.suggestion}',
      );
    } else if (positiveHighlight != null) {
      buffer.write(positiveHighlight.suggestion);
    }

    return buffer.toString().trim();
  }

  _BucketCopy _fallbackCopy({
    required MoodDimension dimension,
    required int upperBound,
  }) {
    final range = _rangeLabelFor(upperBound);
    return _BucketCopy(
      headline: '${dimension.label} pada Rentang $range',
      insight:
          'Intensitas ${dimension.label.toLowerCase()} berada pada kategori skor $range dari ${dimension.maxScore}.',
      suggestion: 'Amati pemicu utama emosi ini dan berikan respons yang selaras dengan kebutuhan dirimu.',
    );
  }
}

class _BucketCopy {
  final String headline;
  final String insight;
  final String suggestion;

  const _BucketCopy({
    required this.headline,
    required this.insight,
    required this.suggestion,
  });
}
