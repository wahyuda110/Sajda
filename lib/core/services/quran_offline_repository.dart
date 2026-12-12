import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../data/models/islamic_content_models.dart';

class QuranVerse {
  final int surahNumber;
  final int ayahNumber;
  final int globalAyah;
  final int juz;
  final String arabic;
  final String latin;
  final String translationId;

  const QuranVerse({
    required this.surahNumber,
    required this.ayahNumber,
    required this.globalAyah,
    required this.juz,
    required this.arabic,
    required this.latin,
    required this.translationId,
  });

  String audioUrlForQari(String qariCode) {
    final folder = QuranOfflineRepository.everyAyahFolderForQari(qariCode);
    final s = surahNumber.toString().padLeft(3, '0');
    final a = ayahNumber.toString().padLeft(3, '0');
    return 'https://everyayah.com/data/$folder/$s$a.mp3';
  }
}

class QuranSurah {
  final int number;
  final String name;
  final String arabicName;
  final String meaning;
  final String revelationPlace;
  final int verseCount;
  final int firstJuz;
  final List<QuranVerse> verses;

  const QuranSurah({
    required this.number,
    required this.name,
    required this.arabicName,
    required this.meaning,
    required this.revelationPlace,
    required this.verseCount,
    required this.firstJuz,
    required this.verses,
  });

  RecitationItem toRecitationItem({String qariCode = '05'}) {
    int cursorMs = 0;
    const bundledOffline = {1, 112, 113, 114};
    final useBundled = qariCode == '05' && bundledOffline.contains(number);
    final segments = verses.map((v) {
      final start = cursorMs;
      cursorMs += 4500;
      final s = v.surahNumber.toString().padLeft(3, '0');
      final a = v.ayahNumber.toString().padLeft(3, '0');
      return RecitationSegment(
        index: v.ayahNumber,
        startMs: start,
        endMs: cursorMs,
        arabic: v.arabic,
        latin: v.latin,
        meaning: v.translationId,
        audioUrl: useBundled
            ? 'asset:///assets/audio/human/$s$a.mp3'
            : v.audioUrlForQari(qariCode),
      );
    }).toList();

    final qariName = QuranOfflineRepository.qariNameForCode(qariCode);
    return RecitationItem(
      id: 'quran_surah_${number}_$qariCode',
      title: 'Surah $name',
      subtitle: '$verseCount Ayat • $revelationPlace • $meaning',
      category: 'surah',
      sourceNote: 'QS. $name ($meaning) • Juz $firstJuz • Qari: $qariName',
      segments: segments,
    );
  }
}

class QuranJuzSummary {
  final int juzNumber;
  final int startSurah;
  final String startSurahName;
  final int startAyah;
  final int endSurah;
  final String endSurahName;
  final int endAyah;

  const QuranJuzSummary({
    required this.juzNumber,
    required this.startSurah,
    required this.startSurahName,
    required this.startAyah,
    required this.endSurah,
    required this.endSurahName,
    required this.endAyah,
  });
}

final RegExp _kWaqfCaseEndingRegex = RegExp(
  r'\(+(?:a|i|u|ī|ū|ā|n|in|un|an|um|uw|ta|tan|ti|tin|tu|tun)\)',
);

/// Membersihkan akhiran harakat washal dalam tanda kurung dari transliterasi Kemenag
/// (misal `Bismillāhir-rahmānir-rahīm(i).` -> `Bismillāhir-rahmānir-rahīm.`,
/// `Qul huwallāhu ahad(un).` -> `Qul huwallāhu ahad.`) agar bacaan Latin selaras 100%
/// dengan pelafalan waqaf per ayat oleh Qari asli.
String cleanWaqfLatin(String raw) {
  if (raw.isEmpty) return raw;
  final fixedTypo = raw.replaceAll('rasūlah(ūwallāhu', 'rasūlah, wallāhu');
  return fixedTypo.replaceAll(_kWaqfCaseEndingRegex, '');
}

List<QuranSurah> _parseQuranPayload(String rawJson) {
  final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
  final rawSurahs = decoded['surahs'] as List<dynamic>;
  return rawSurahs.map((raw) {
    final m = raw as Map<String, dynamic>;
    final surahNo = (m['no'] as num).toInt();
    final rawVerses = m['verses'] as List<dynamic>;
    final verses = rawVerses.map((rv) {
      final vm = rv as Map<String, dynamic>;
      return QuranVerse(
        surahNumber: surahNo,
        ayahNumber: (vm['n'] as num).toInt(),
        globalAyah: (vm['g'] as num).toInt(),
        juz: (vm['j'] as num).toInt(),
        arabic: (vm['ar'] ?? '').toString(),
        latin: cleanWaqfLatin((vm['tr'] ?? '').toString()),
        translationId: (vm['id'] ?? '').toString(),
      );
    }).toList();
    return QuranSurah(
      number: surahNo,
      name: (m['name'] ?? '').toString(),
      arabicName: (m['ar'] ?? '').toString(),
      meaning: (m['meaning'] ?? '').toString(),
      revelationPlace: (m['place'] ?? '').toString(),
      verseCount: (m['count'] as num).toInt(),
      firstJuz: (m['juz'] as num).toInt(),
      verses: verses,
    );
  }).toList();
}

/// Repositori Al-Qur'an Lengkap 114 Surah / 30 Juz / 6.236 Ayat (Offline Instan dari aset JSON).
class QuranOfflineRepository {
  QuranOfflineRepository._();
  static final QuranOfflineRepository instance = QuranOfflineRepository._();

  static const int totalAyahsInQuran = 6236;
  static const List<int> popularSurahNumbers = [1, 18, 36, 55, 56, 67, 32, 44, 78, 87, 93, 94, 97, 112, 113, 114];

  static String everyAyahFolderForQari(String qariCode) {
    switch (qariCode) {
      case '03':
        return 'Abdurrahmaan_As-Sudais_192kbps';
      case '06':
        return 'Yasser_Ad-Dussary_128kbps';
      case '01':
        return 'Abdullaah_3awwaad_Al-Juhaynee_128kbps';
      case '05':
      default:
        return 'Alafasy_128kbps';
    }
  }

  static String qariNameForCode(String qariCode) {
    switch (qariCode) {
      case '03':
        return 'Syaikh Abdurrahman As-Sudais';
      case '06':
        return 'Syaikh Yasser Al-Dosari';
      case '01':
        return 'Syaikh Abdullah Al-Juhany';
      case '05':
      default:
        return 'Syaikh Misyari Rasyid Al-Afasi';
    }
  }

  /// Menyelaraskan `RecitationItem` surah fallback dengan Qari pilihan pengguna
  /// sekaligus menyertakan `qariCode` pada `id` agar pemutar otomatis memuat ulang.
  static RecitationItem recitationForQari(
    RecitationItem base, {
    required String qariCode,
    required int surahNumber,
  }) {
    const bundledOffline = {1, 112, 113, 114};
    final useBundled = qariCode == '05' && bundledOffline.contains(surahNumber);
    final folder = everyAyahFolderForQari(qariCode);
    final s = surahNumber.toString().padLeft(3, '0');
    final qariName = qariNameForCode(qariCode);
    final updatedSegments = base.segments.map((seg) {
      final a = seg.index.toString().padLeft(3, '0');
      return RecitationSegment(
        index: seg.index,
        startMs: seg.startMs,
        endMs: seg.endMs,
        arabic: seg.arabic,
        latin: seg.latin,
        meaning: seg.meaning,
        audioUrl: useBundled
            ? 'asset:///assets/audio/human/$s$a.mp3'
            : 'https://everyayah.com/data/$folder/$s$a.mp3',
      );
    }).toList();
    return RecitationItem(
      id: '${base.id}_qari_$qariCode',
      title: base.title,
      subtitle: base.subtitle,
      category: base.category,
      sourceNote: 'Qari: $qariName',
      segments: updatedSegments,
    );
  }

  List<QuranSurah>? _surahs;
  List<QuranJuzSummary>? _juzSummaries;
  Future<List<QuranSurah>>? _inFlight;

  bool get isLoaded => _surahs != null;
  List<QuranSurah> get cachedSurahs => _surahs ?? const [];

  Future<List<QuranSurah>> loadAllSurahs() {
    if (_surahs != null) return Future.value(_surahs!);
    _inFlight ??= _loadInternal();
    return _inFlight!;
  }

  Future<List<QuranSurah>> _loadInternal() async {
    final raw = await rootBundle.loadString('assets/data/quran_complete_id.json');
    final parsed = await compute(_parseQuranPayload, raw);
    _surahs = parsed;
    _juzSummaries = _buildJuzSummaries(parsed);
    return parsed;
  }

  QuranSurah? getSurah(int number) {
    final list = _surahs;
    if (list == null || number < 1 || number > list.length) return null;
    return list[number - 1];
  }

  /// Seluruh 37 Surah Juz 'Amma (An-Naba' s/d An-Nas).
  List<QuranSurah> get juzAmmaSurahs {
    final list = _surahs;
    if (list == null || list.length < 114) return const [];
    return list.sublist(77, 114);
  }

  /// Surah-surah pilihan populer harian (Al-Fatihah, Al-Kahfi, Yasin, Ar-Rahman, Al-Waqi'ah, Al-Mulk, dll.).
  List<QuranSurah> get popularSurahs {
    final list = _surahs;
    if (list == null) return const [];
    return popularSurahNumbers
        .where((n) => n >= 1 && n <= list.length)
        .map((n) => list[n - 1])
        .toList();
  }

  List<QuranJuzSummary> get juzSummaries => _juzSummaries ?? const [];

  List<QuranJuzSummary> _buildJuzSummaries(List<QuranSurah> surahs) {
    final Map<int, List<QuranVerse>> byJuz = {};
    final Map<int, String> nameBySurah = {
      for (final s in surahs) s.number: s.name,
    };
    for (final s in surahs) {
      for (final v in s.verses) {
        byJuz.putIfAbsent(v.juz, () => []).add(v);
      }
    }
    final result = <QuranJuzSummary>[];
    for (int j = 1; j <= 30; j++) {
      final list = byJuz[j];
      if (list == null || list.isEmpty) continue;
      final first = list.first;
      final last = list.last;
      result.add(
        QuranJuzSummary(
          juzNumber: j,
          startSurah: first.surahNumber,
          startSurahName: nameBySurah[first.surahNumber] ?? '',
          startAyah: first.ayahNumber,
          endSurah: last.surahNumber,
          endSurahName: nameBySurah[last.surahNumber] ?? '',
          endAyah: last.ayahNumber,
        ),
      );
    }
    return result;
  }
}
