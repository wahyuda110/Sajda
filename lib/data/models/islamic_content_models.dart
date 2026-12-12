enum PrayerRole {
  munfarid,
  makmum,
  imam,
}

enum JenazahGender {
  lakiLaki,
  perempuan,
}

class RecitationSegment {
  final int index;
  final int startMs;
  final int endMs;
  final String arabic;
  final String latin;
  final String meaning;
  final String? audioUrl;

  const RecitationSegment({
    required this.index,
    required this.startMs,
    required this.endMs,
    required this.arabic,
    required this.latin,
    required this.meaning,
    this.audioUrl,
  });
}

class RecitationItem {
  final String id;
  final String title;
  final String subtitle;
  final String category; // sholat | surah | thaharah | doa | sunnah | dzikir
  final String? sourceNote;
  final List<RecitationSegment> segments;

  const RecitationItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    this.sourceNote,
    required this.segments,
  });
}

class PrayerStepGuide {
  final int stepNumber;
  final String title;
  final String rukunLabel;
  final String instruction;
  final RecitationItem recitation;
  final bool allowSurahPicker;

  const PrayerStepGuide({
    required this.stepNumber,
    required this.title,
    required this.rukunLabel,
    required this.instruction,
    required this.recitation,
    this.allowSurahPicker = false,
  });
}

class FardhuPrayerGuide {
  final String key; // subuh | dzuhur | ashar | maghrib | isya
  final String name;
  final String arabicName;
  final int rakaatCount;
  final String timeWindowSummary;
  final String syafiiNote;
  final bool hasQunutSubuh;
  final bool hasTasyahudAwal;

  const FardhuPrayerGuide({
    required this.key,
    required this.name,
    required this.arabicName,
    required this.rakaatCount,
    required this.timeWindowSummary,
    required this.syafiiNote,
    this.hasQunutSubuh = false,
    this.hasTasyahudAwal = true,
  });
}

class SunnahPrayerGuide {
  final String id;
  final String name;
  final String arabicName;
  final String rulingLabel;
  final String rakaatSummary;
  final String bestTime;
  final String overview;
  final bool isJenazah;
  final List<PrayerStepGuide> steps;

  const SunnahPrayerGuide({
    required this.id,
    required this.name,
    required this.arabicName,
    required this.rulingLabel,
    required this.rakaatSummary,
    required this.bestTime,
    required this.overview,
    this.isJenazah = false,
    required this.steps,
  });
}

class DzikirItem {
  final String id;
  final String title;
  final String subtitle;
  final int targetCount;
  final bool isBadaSholat;
  final RecitationItem recitation;

  const DzikirItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.targetCount,
    required this.isBadaSholat,
    required this.recitation,
  });
}

class IndonesianCity {
  final String name;
  final String province;
  final double latitude;
  final double longitude;
  final String timezoneLabel;

  const IndonesianCity({
    required this.name,
    required this.province,
    required this.latitude,
    required this.longitude,
    required this.timezoneLabel,
  });

  String get displayLabel => '$name, $province';
}

const List<IndonesianCity> kIndonesianCities = [
  IndonesianCity(name: 'Jakarta Pusat', province: 'DKI Jakarta', latitude: -6.1865, longitude: 106.8341, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Bandung', province: 'Jawa Barat', latitude: -6.9175, longitude: 107.6191, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Bogor', province: 'Jawa Barat', latitude: -6.5971, longitude: 106.8060, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Bekasi', province: 'Jawa Barat', latitude: -6.2383, longitude: 106.9756, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Depok', province: 'Jawa Barat', latitude: -6.4025, longitude: 106.7942, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Tangerang', province: 'Banten', latitude: -6.1783, longitude: 106.6319, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Serang', province: 'Banten', latitude: -6.1200, longitude: 106.1503, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Cirebon', province: 'Jawa Barat', latitude: -6.7320, longitude: 108.5523, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Semarang', province: 'Jawa Tengah', latitude: -6.9667, longitude: 110.4167, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Surakarta (Solo)', province: 'Jawa Tengah', latitude: -7.5755, longitude: 110.8243, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Yogyakarta', province: 'DI Yogyakarta', latitude: -7.7956, longitude: 110.3695, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Surabaya', province: 'Jawa Timur', latitude: -7.2575, longitude: 112.7521, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Malang', province: 'Jawa Timur', latitude: -7.9666, longitude: 112.6326, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Kediri', province: 'Jawa Timur', latitude: -7.8480, longitude: 112.0178, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Banda Aceh', province: 'Aceh', latitude: 5.5483, longitude: 95.3238, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Medan', province: 'Sumatera Utara', latitude: 3.5952, longitude: 98.6722, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Padang', province: 'Sumatera Barat', latitude: -0.9471, longitude: 100.4172, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Pekanbaru', province: 'Riau', latitude: 0.5071, longitude: 101.4478, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Batam', province: 'Kepulauan Riau', latitude: 1.0456, longitude: 104.0305, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Palembang', province: 'Sumatera Selatan', latitude: -2.9761, longitude: 104.7754, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Bandar Lampung', province: 'Lampung', latitude: -5.4292, longitude: 105.2610, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Pontianak', province: 'Kalimantan Barat', latitude: -0.0263, longitude: 109.3425, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Palangka Raya', province: 'Kalimantan Tengah', latitude: -2.2136, longitude: 113.9108, timezoneLabel: 'WIB'),
  IndonesianCity(name: 'Banjarmasin', province: 'Kalimantan Selatan', latitude: -3.3186, longitude: 114.5944, timezoneLabel: 'WITA'),
  IndonesianCity(name: 'Balikpapan', province: 'Kalimantan Timur', latitude: -1.2379, longitude: 116.8529, timezoneLabel: 'WITA'),
  IndonesianCity(name: 'Samarinda', province: 'Kalimantan Timur', latitude: -0.5022, longitude: 117.1536, timezoneLabel: 'WITA'),
  IndonesianCity(name: 'Denpasar', province: 'Bali', latitude: -8.6705, longitude: 115.2126, timezoneLabel: 'WITA'),
  IndonesianCity(name: 'Mataram', province: 'NTB', latitude: -8.5833, longitude: 116.1167, timezoneLabel: 'WITA'),
  IndonesianCity(name: 'Kupang', province: 'NTT', latitude: -10.1772, longitude: 123.6070, timezoneLabel: 'WITA'),
  IndonesianCity(name: 'Makassar', province: 'Sulawesi Selatan', latitude: -5.1477, longitude: 119.4327, timezoneLabel: 'WITA'),
  IndonesianCity(name: 'Manado', province: 'Sulawesi Utara', latitude: 1.4748, longitude: 124.8421, timezoneLabel: 'WITA'),
  IndonesianCity(name: 'Palu', province: 'Sulawesi Tengah', latitude: -0.8917, longitude: 119.8707, timezoneLabel: 'WITA'),
  IndonesianCity(name: 'Kendari', province: 'Sulawesi Tenggara', latitude: -3.9985, longitude: 122.5129, timezoneLabel: 'WITA'),
  IndonesianCity(name: 'Ambon', province: 'Maluku', latitude: -3.6954, longitude: 128.1814, timezoneLabel: 'WIT'),
  IndonesianCity(name: 'Ternate', province: 'Maluku Utara', latitude: 0.7893, longitude: 127.3878, timezoneLabel: 'WIT'),
  IndonesianCity(name: 'Jayapura', province: 'Papua', latitude: -2.5916, longitude: 140.6690, timezoneLabel: 'WIT'),
];
