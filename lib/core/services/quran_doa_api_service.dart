import 'dart:convert';

import 'package:flutter/services.dart';

import '../../data/models/islamic_content_models.dart';
import '../utils/latin_normalizer.dart';

/// Katalog Qari Asli & Pemutar 124 Doa Hisnul Muslim Offline (100% bersuara asli Syaikh Hamad Al-Duraihim).
class QuranDoaApiService {
  static List<RecitationItem>? _cachedHisnulMuslimDuas;

  static const Map<String, String> qariNames = {
    '05': 'Syaikh Misyari Rasyid Al-Afasi',
    '03': 'Syaikh Abdurrahman As-Sudais',
    '06': 'Syaikh Yasser Al-Dosari',
    '01': 'Syaikh Abdullah Al-Juhany',
  };

  /// Memuat 124 Doa Hisnul Muslim berbahasa Indonesia dari aset offline lokal
  /// yang setiap doanya tersambung ke rekaman suara studio manusia asli Syaikh (`hisnmuslim.com`).
  static Future<List<RecitationItem>> fetchLiveDuas() async {
    if (_cachedHisnulMuslimDuas != null) return _cachedHisnulMuslimDuas!;
    try {
      final raw =
          await rootBundle.loadString('assets/data/hisnul_muslim_duas_id.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final list = decoded['duas'] as List<dynamic>;
      _cachedHisnulMuslimDuas = list.map((entry) {
        final m = entry as Map<String, dynamic>;
        final id = (m['id'] ?? '').toString();
        final grup = (m['grup'] ?? 'Hisnul Muslim').toString().trim();
        final nama = (m['nama'] ?? 'Doa Pilihan').toString().trim();
        final ar = (m['ar'] ?? '').toString().trim();
        final tr = LatinNormalizer.toIndonesianStandard(
          (m['tr'] ?? '').toString(),
        );
        final idn = (m['idn'] ?? '').toString().trim();
        final tentang = (m['tentang'] ?? '').toString().trim();
        final audio = (m['audio'] ?? '').toString().trim();

        return RecitationItem(
          id: 'hm_doa_$id',
          title: nama,
          subtitle: grup,
          category: 'doa',
          sourceNote: tentang.isNotEmpty
              ? '$tentang • Audio Asli Syaikh Hamad Al-Duraihim'
              : '$grup • Audio Asli Syaikh Hamad Al-Duraihim',
          segments: [
            RecitationSegment(
              index: 1,
              startMs: 0,
              endMs: 8000,
              arabic: ar,
              latin: tr,
              meaning: idn,
              audioUrl: audio.isNotEmpty ? audio : null,
            ),
          ],
        );
      }).toList();
      return _cachedHisnulMuslimDuas!;
    } catch (_) {
      return const [];
    }
  }
}
