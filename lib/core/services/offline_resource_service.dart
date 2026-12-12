import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../data/models/islamic_content_models.dart';
import 'quran_offline_repository.dart';

/// Layanan Unduhan Sumber Daya Offline:
/// Mengunduh & menyimpan permanen audio asli Qari Al-Qur'an (per Surah / Juz 'Amma / Populer / Juz 1-30),
/// audio asli Syaikh untuk 124+ Doa Hisnul Muslim, dan cache Kalender Islam 1 Tahun
/// agar aplikasi dapat berjalan 100% offline tanpa koneksi internet.
class OfflineResourceService extends ChangeNotifier {
  OfflineResourceService._();
  static final OfflineResourceService instance = OfflineResourceService._();

  Directory? _rootDir;
  bool _initialized = false;

  bool _isDownloading = false;
  bool _cancelRequested = false;
  String _activeTaskLabel = '';
  int _completedItems = 0;
  int _totalItems = 0;
  String? _lastStatusMessage;

  int _totalDownloadedBytes = 0;
  int _totalDownloadedFiles = 0;

  bool get isInitialized => _initialized;
  bool get isDownloading => _isDownloading;
  String get activeTaskLabel => _activeTaskLabel;
  int get completedItems => _completedItems;
  int get totalItems => _totalItems;
  double get progress =>
      _totalItems > 0 ? (_completedItems / _totalItems).clamp(0.0, 1.0) : 0.0;
  String? get lastStatusMessage => _lastStatusMessage;
  int get totalDownloadedFiles => _totalDownloadedFiles;
  double get totalDownloadedMb => _totalDownloadedBytes / (1024 * 1024);

  Future<void> init() async {
    if (_initialized) return;
    try {
      final base = await getApplicationSupportDirectory();
      _rootDir = Directory('${base.path}${Platform.pathSeparator}offline_resources');
      if (!_rootDir!.existsSync()) {
        _rootDir!.createSync(recursive: true);
      }
      _initialized = true;
      await refreshStorageStats();
    } catch (_) {
      _initialized = true;
    }
  }

  Future<void> refreshStorageStats() async {
    final root = _rootDir;
    if (root == null || !root.existsSync()) {
      _totalDownloadedBytes = 0;
      _totalDownloadedFiles = 0;
      notifyListeners();
      return;
    }
    int bytes = 0;
    int files = 0;
    try {
      await for (final entity in root.list(recursive: true, followLinks: false)) {
        if (entity is File) {
          files++;
          bytes += await entity.length();
        }
      }
    } catch (_) {}
    _totalDownloadedBytes = bytes;
    _totalDownloadedFiles = files;
    notifyListeners();
  }

  /// Mengembalikan File lokal untuk 1 ayat Al-Qur'an bila sudah diunduh offline.
  File? localFileForAyahSync(String qariCode, int surahNo, int ayahNo) {
    final root = _rootDir;
    if (root == null) return null;
    final s = surahNo.toString().padLeft(3, '0');
    final a = ayahNo.toString().padLeft(3, '0');
    final f = File(
      '${root.path}${Platform.pathSeparator}quran${Platform.pathSeparator}$qariCode${Platform.pathSeparator}$s$a.mp3',
    );
    if (f.existsSync() && f.lengthSync() > 512) return f;
    return null;
  }

  /// Mengembalikan File lokal untuk URL audio remote (EveryAyah atau HisnMuslim) bila sudah diunduh.
  File? localFileForUrlSync(String url) {
    final root = _rootDir;
    if (root == null || !url.startsWith('http')) return null;

    // 1. Cek format EveryAyah: .../data/<folder>/SSSAAA.mp3
    final everyMatch = RegExp(r'/data/([^/]+)/(\d{6})\.mp3$').firstMatch(url);
    if (everyMatch != null) {
      final folder = everyMatch.group(1)!;
      final code = _qariCodeFromFolder(folder);
      final fileId = everyMatch.group(2)!;
      final f = File(
        '${root.path}${Platform.pathSeparator}quran${Platform.pathSeparator}$code${Platform.pathSeparator}$fileId.mp3',
      );
      if (f.existsSync() && f.lengthSync() > 512) return f;
    }

    // 2. Cek format HisnMuslim: .../audio/ar/<id>.mp3
    final hmMatch = RegExp(r'/audio/ar/(\d+)\.mp3$').firstMatch(url);
    if (hmMatch != null) {
      final id = hmMatch.group(1)!;
      final f = File(
        '${root.path}${Platform.pathSeparator}duas${Platform.pathSeparator}hm_$id.mp3',
      );
      if (f.existsSync() && f.lengthSync() > 512) return f;
    }
    return null;
  }

  String _qariCodeFromFolder(String folder) {
    if (folder.contains('Sudais')) return '03';
    if (folder.contains('Dussary')) return '06';
    if (folder.contains('Juhaynee')) return '01';
    return '05';
  }

  bool isSurahDownloaded(String qariCode, QuranSurah surah) {
    if (surah.verses.isEmpty) return false;
    final first = localFileForAyahSync(qariCode, surah.number, 1);
    final last = localFileForAyahSync(qariCode, surah.number, surah.verses.length);
    return first != null && last != null;
  }

  bool isJuzAmmaDownloaded(String qariCode) {
    final juzAmma = QuranOfflineRepository.instance.juzAmmaSurahs;
    if (juzAmma.isEmpty) return false;
    return isSurahDownloaded(qariCode, juzAmma.first) &&
        isSurahDownloaded(qariCode, juzAmma.last);
  }

  bool isPopularSurahsDownloaded(String qariCode) {
    final pop = QuranOfflineRepository.instance.popularSurahs;
    if (pop.isEmpty) return false;
    return pop.every((sr) => isSurahDownloaded(qariCode, sr));
  }

  int countDownloadedDuas() {
    final root = _rootDir;
    if (root == null) return 0;
    final dir = Directory('${root.path}${Platform.pathSeparator}duas');
    if (!dir.existsSync()) return 0;
    return dir.listSync().whereType<File>().where((f) => f.lengthSync() > 512).length;
  }

  static const Set<int> _bundledOfflineSurahs = {1, 112, 113, 114};

  /// Menghitung total ayat Al-Qur'an yang sudah siap diputar offline untuk Qari tertentu
  /// (termasuk 22 ayat bawaan Al-Fatihah & 3 Qul pada Qari Al-Afasy '05').
  int countDownloadedQuranAyahs(String qariCode) {
    final root = _rootDir;
    int count = qariCode == '05' ? 22 : 0;
    if (root == null) return count;
    final dir = Directory(
      '${root.path}${Platform.pathSeparator}quran${Platform.pathSeparator}$qariCode',
    );
    if (!dir.existsSync()) return count;
    for (final entity in dir.listSync()) {
      if (entity is File && entity.lengthSync() > 512) {
        final name = entity.uri.pathSegments.last;
        if (qariCode == '05' && name.length >= 3) {
          final surahNo = int.tryParse(name.substring(0, 3)) ?? -1;
          if (_bundledOfflineSurahs.contains(surahNo)) continue;
        }
        count++;
      }
    }
    return count.clamp(0, QuranOfflineRepository.totalAyahsInQuran);
  }

  bool isAllOfflineDownloaded(String qariCode) {
    return countDownloadedQuranAyahs(qariCode) >=
            QuranOfflineRepository.totalAyahsInQuran &&
        countDownloadedDuas() >= 80;
  }

  /// Membaca cache JSON kalender Hijriyah offline bila tersedia.
  Future<String?> readCachedCalendarJson(int year, int month) async {
    await init();
    final root = _rootDir;
    if (root == null) return null;
    final f = File(
      '${root.path}${Platform.pathSeparator}calendar${Platform.pathSeparator}${year}_$month.json',
    );
    if (f.existsSync() && f.lengthSync() > 20) {
      return f.readAsString();
    }
    return null;
  }

  Future<void> saveCachedCalendarJson(int year, int month, String body) async {
    await init();
    final root = _rootDir;
    if (root == null) return;
    final f = File(
      '${root.path}${Platform.pathSeparator}calendar${Platform.pathSeparator}${year}_$month.json',
    );
    f.parent.createSync(recursive: true);
    await f.writeAsString(body);
  }

  void cancelActiveDownload() {
    if (_isDownloading) {
      _cancelRequested = true;
      _lastStatusMessage = 'Membatalkan unduhan...';
      notifyListeners();
    }
  }

  Future<void> downloadSurah(String qariCode, QuranSurah surah) async {
    final tasks = surah.verses.map((v) {
      final s = v.surahNumber.toString().padLeft(3, '0');
      final a = v.ayahNumber.toString().padLeft(3, '0');
      return _DownloadTarget(
        url: v.audioUrlForQari(qariCode),
        relativePath: 'quran/$qariCode/$s$a.mp3',
      );
    }).toList();
    await _runDownloadBatch(
      label: 'Murottal QS. ${surah.name} (${surah.verseCount} ayat)',
      targets: tasks,
    );
  }

  Future<void> downloadJuzAmmaPack(String qariCode) async {
    await QuranOfflineRepository.instance.loadAllSurahs();
    final surahs = QuranOfflineRepository.instance.juzAmmaSurahs;
    final tasks = <_DownloadTarget>[];
    for (final sr in surahs) {
      for (final v in sr.verses) {
        final s = v.surahNumber.toString().padLeft(3, '0');
        final a = v.ayahNumber.toString().padLeft(3, '0');
        tasks.add(
          _DownloadTarget(
            url: v.audioUrlForQari(qariCode),
            relativePath: 'quran/$qariCode/$s$a.mp3',
          ),
        );
      }
    }
    await _runDownloadBatch(
      label: 'Paket Murottal Juz \'Amma (37 Surah)',
      targets: tasks,
    );
  }

  Future<void> downloadPopularSurahsPack(String qariCode) async {
    await QuranOfflineRepository.instance.loadAllSurahs();
    final surahs = QuranOfflineRepository.instance.popularSurahs;
    final tasks = <_DownloadTarget>[];
    for (final sr in surahs) {
      for (final v in sr.verses) {
        final s = v.surahNumber.toString().padLeft(3, '0');
        final a = v.ayahNumber.toString().padLeft(3, '0');
        tasks.add(
          _DownloadTarget(
            url: v.audioUrlForQari(qariCode),
            relativePath: 'quran/$qariCode/$s$a.mp3',
          ),
        );
      }
    }
    await _runDownloadBatch(
      label: 'Surah Populer (Al-Kahfi, Yasin, Ar-Rahman, Al-Mulk, dll.)',
      targets: tasks,
    );
  }

  Future<void> downloadSpecificJuz(String qariCode, int juzNumber) async {
    final all = await QuranOfflineRepository.instance.loadAllSurahs();
    final tasks = <_DownloadTarget>[];
    for (final sr in all) {
      for (final v in sr.verses) {
        if (v.juz == juzNumber) {
          final s = v.surahNumber.toString().padLeft(3, '0');
          final a = v.ayahNumber.toString().padLeft(3, '0');
          tasks.add(
            _DownloadTarget(
              url: v.audioUrlForQari(qariCode),
              relativePath: 'quran/$qariCode/$s$a.mp3',
            ),
          );
        }
      }
    }
    await _runDownloadBatch(
      label: 'Murottal Al-Qur\'an Juz $juzNumber',
      targets: tasks,
    );
  }

  Future<void> downloadDuasAudioPack(List<RecitationItem> duas) async {
    final seen = <String>{};
    final tasks = <_DownloadTarget>[];
    for (final d in duas) {
      for (final seg in d.segments) {
        final u = seg.audioUrl;
        if (u == null || !u.startsWith('http')) continue;
        final hmMatch = RegExp(r'/audio/ar/(\d+)\.mp3$').firstMatch(u);
        if (hmMatch != null && seen.add(u)) {
          tasks.add(
            _DownloadTarget(
              url: u,
              relativePath: 'duas/hm_${hmMatch.group(1)!}.mp3',
            ),
          );
        }
      }
    }
    await _runDownloadBatch(
      label: 'Audio Asli Syaikh — Doa Hisnul Muslim (${tasks.length} audio)',
      targets: tasks,
    );
  }

  Future<void> downloadOneYearCalendarCache(int year) async {
    await init();
    if (_isDownloading) return;
    _isDownloading = true;
    _cancelRequested = false;
    _activeTaskLabel = 'Kalender Islam Indonesia $year (12 Bulan)';
    _completedItems = 0;
    _totalItems = 12;
    _lastStatusMessage = null;
    notifyListeners();

    int saved = 0;
    for (int m = 1; m <= 12; m++) {
      if (_cancelRequested) break;
      try {
        final res = await http
            .get(Uri.parse('https://api.aladhan.com/v1/gToHCalendar/$m/$year'))
            .timeout(const Duration(seconds: 10));
        if (res.statusCode == 200) {
          // Validasi JSON sebelum simpan
          jsonDecode(res.body);
          await saveCachedCalendarJson(year, m, res.body);
          saved++;
        }
      } catch (_) {}
      _completedItems = m;
      notifyListeners();
    }

    _isDownloading = false;
    _lastStatusMessage = _cancelRequested
        ? 'Unduhan kalender dibatalkan.'
        : 'Kalender Hijriyah $year tersimpan offline ($saved/12 bulan).';
    await refreshStorageStats();
  }

  /// Mengunduh SEMUA data & audio asli sekaligus dalam 1 ketukan:
  /// 1. Kalender Hijriyah Indonesia 12 Bulan
  /// 2. Seluruh Audio Asli Syaikh untuk Doa Hisnul Muslim (124 doa)
  /// 3. Seluruh Murottal Al-Qur'an 30 Juz Lengkap (114 Surah / 6.236 Ayat)
  /// File yang sudah tersimpan otomatis dilewati sehingga jeda & lanjutkan berjalan mulus.
  Future<void> downloadAllOfflineResources({
    required String qariCode,
    required List<RecitationItem> duas,
    required int calendarYear,
  }) async {
    await init();
    final root = _rootDir;
    if (_isDownloading || root == null) return;

    final allSurahs = await QuranOfflineRepository.instance.loadAllSurahs();
    final targets = <_DownloadTarget>[];
    final seenUrls = <String>{};

    // 1. Seluruh Audio Doa Hisnul Muslim
    for (final d in duas) {
      for (final seg in d.segments) {
        final u = seg.audioUrl;
        if (u == null || !u.startsWith('http')) continue;
        final hmMatch = RegExp(r'/audio/ar/(\d+)\.mp3$').firstMatch(u);
        if (hmMatch != null && seenUrls.add(u)) {
          targets.add(
            _DownloadTarget(
              url: u,
              relativePath: 'duas/hm_${hmMatch.group(1)!}.mp3',
            ),
          );
        }
      }
    }

    // 2. Urutkan surah: Juz 'Amma & Surah Populer dahulu, lalu sisa 114 Surah
    final priorityOrder = <QuranSurah>[
      ...QuranOfflineRepository.instance.juzAmmaSurahs,
      ...QuranOfflineRepository.instance.popularSurahs,
      ...allSurahs,
    ];
    final addedSurahs = <int>{};
    for (final sr in priorityOrder) {
      if (!addedSurahs.add(sr.number)) continue;
      if (qariCode == '05' && _bundledOfflineSurahs.contains(sr.number)) {
        continue; // Sudah tertanam 100% offline di dalam APK
      }
      for (final v in sr.verses) {
        final s = v.surahNumber.toString().padLeft(3, '0');
        final a = v.ayahNumber.toString().padLeft(3, '0');
        final u = v.audioUrlForQari(qariCode);
        if (seenUrls.add(u)) {
          targets.add(
            _DownloadTarget(
              url: u,
              relativePath: 'quran/$qariCode/$s$a.mp3',
            ),
          );
        }
      }
    }

    _isDownloading = true;
    _cancelRequested = false;
    _activeTaskLabel = 'Mengunduh Semua Data Offline (Kalender, Doa & 30 Juz)';
    _completedItems = 0;
    _totalItems = 12 + targets.length;
    _lastStatusMessage = null;
    notifyListeners();

    int failed = 0;
    final client = http.Client();

    try {
      // Tahap 1: Cache Kalender Hijriyah 12 Bulan
      for (int m = 1; m <= 12; m++) {
        if (_cancelRequested) break;
        final existing = await readCachedCalendarJson(calendarYear, m);
        if (existing == null) {
          try {
            final res = await client
                .get(Uri.parse(
                    'https://api.aladhan.com/v1/gToHCalendar/$m/$calendarYear'))
                .timeout(const Duration(seconds: 10));
            if (res.statusCode == 200) {
              jsonDecode(res.body);
              await saveCachedCalendarJson(calendarYear, m, res.body);
            } else {
              failed++;
            }
          } catch (_) {
            failed++;
          }
        }
        _completedItems++;
        if (m % 3 == 0 || m == 12) notifyListeners();
      }

      // Tahap 2: Semua Audio Doa Syaikh & Murottal Al-Qur'an 30 Juz (8 paralel)
      const concurrency = 8;
      for (int i = 0; i < targets.length; i += concurrency) {
        if (_cancelRequested) break;
        final chunk = targets.skip(i).take(concurrency).toList();
        await Future.wait(chunk.map((t) async {
          if (_cancelRequested) return;
          final dest = File(
            '${root.path}${Platform.pathSeparator}${t.relativePath.replaceAll('/', Platform.pathSeparator)}',
          );
          if (dest.existsSync() && dest.lengthSync() > 512) {
            _completedItems++;
            return;
          }
          try {
            final res = await client
                .get(Uri.parse(t.url))
                .timeout(const Duration(seconds: 15));
            if (res.statusCode == 200 && res.bodyBytes.length > 512) {
              dest.parent.createSync(recursive: true);
              await dest.writeAsBytes(res.bodyBytes);
            } else {
              failed++;
            }
          } catch (_) {
            failed++;
          }
          _completedItems++;
        }));
        notifyListeners();
      }
    } finally {
      client.close();
    }

    _isDownloading = false;
    if (_cancelRequested) {
      _lastStatusMessage =
          'Unduhan dijeda ($_completedItems/$_totalItems tersimpan). Ketuk "Lanjutkan Unduh Semua" kapan saja.';
    } else if (failed == 0) {
      _lastStatusMessage =
          'Seluruh data (Al-Qur\'an 30 Juz, Doa Syaikh & Kalender) berhasil disimpan 100% offline!';
    } else {
      _lastStatusMessage =
          'Unduh Semua selesai (${_totalItems - failed}/$_totalItems tersimpan, $failed terlewat karena jaringan).';
    }
    await refreshStorageStats();
  }

  Future<void> _runDownloadBatch({
    required String label,
    required List<_DownloadTarget> targets,
  }) async {
    await init();
    final root = _rootDir;
    if (_isDownloading || root == null || targets.isEmpty) return;

    _isDownloading = true;
    _cancelRequested = false;
    _activeTaskLabel = label;
    _completedItems = 0;
    _totalItems = targets.length;
    _lastStatusMessage = null;
    notifyListeners();

    int failed = 0;
    const concurrency = 5;
    final client = http.Client();

    try {
      for (int i = 0; i < targets.length; i += concurrency) {
        if (_cancelRequested) break;
        final chunk = targets.skip(i).take(concurrency).toList();
        await Future.wait(chunk.map((t) async {
          if (_cancelRequested) return;
          final dest = File(
            '${root.path}${Platform.pathSeparator}${t.relativePath.replaceAll('/', Platform.pathSeparator)}',
          );
          if (dest.existsSync() && dest.lengthSync() > 512) {
            _completedItems++;
            return;
          }
          try {
            final res = await client
                .get(Uri.parse(t.url))
                .timeout(const Duration(seconds: 15));
            if (res.statusCode == 200 && res.bodyBytes.length > 512) {
              dest.parent.createSync(recursive: true);
              await dest.writeAsBytes(res.bodyBytes);
            } else {
              failed++;
            }
          } catch (_) {
            failed++;
          }
          _completedItems++;
        }));
        notifyListeners();
      }
    } finally {
      client.close();
    }

    _isDownloading = false;
    if (_cancelRequested) {
      _lastStatusMessage = 'Unduhan dijeda/dibatalkan ($_completedItems/$_totalItems tersimpan).';
    } else if (failed == 0) {
      _lastStatusMessage = '$label berhasil disimpan 100% offline!';
    } else {
      _lastStatusMessage =
          '$label selesai (${_totalItems - failed}/$_totalItems tersimpan, $failed gagal karena jaringan).';
    }
    await refreshStorageStats();
  }

  Future<void> clearAllDownloads() async {
    await init();
    if (_isDownloading) return;
    final root = _rootDir;
    if (root != null && root.existsSync()) {
      try {
        await root.delete(recursive: true);
        root.createSync(recursive: true);
      } catch (_) {}
    }
    _lastStatusMessage = 'Cache audio unduhan telah dibersihkan.';
    await refreshStorageStats();
  }
}

class _DownloadTarget {
  final String url;
  final String relativePath;
  const _DownloadTarget({required this.url, required this.relativePath});
}
