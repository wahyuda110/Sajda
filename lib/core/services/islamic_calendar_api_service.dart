import 'dart:convert';

import 'package:http/http.dart' as http;

import '../utils/hijri_date.dart';
import 'offline_resource_service.dart';

class IslamicCalendarDay {
  final DateTime gregorianDate;
  final int hijriDay;
  final int hijriMonth;
  final String hijriMonthNameId;
  final String hijriMonthArabic;
  final int hijriYear;
  final List<String> events;
  final bool isAyyamulBidh;

  const IslamicCalendarDay({
    required this.gregorianDate,
    required this.hijriDay,
    required this.hijriMonth,
    required this.hijriMonthNameId,
    required this.hijriMonthArabic,
    required this.hijriYear,
    required this.events,
    required this.isAyyamulBidh,
  });

  String get hijriFormatted => '$hijriDay $hijriMonthNameId $hijriYear H';
}

class IslamicCalendarMonthResult {
  final int year;
  final int month;
  final bool isFromLiveApi;
  final List<IslamicCalendarDay> days;

  const IslamicCalendarMonthResult({
    required this.year,
    required this.month,
    required this.isFromLiveApi,
    required this.days,
  });
}

/// Layanan Kalender Islam Live (API AlAdhan) dengan 100% label, nama bulan,
/// hari besar Islam, dan amalan sunnah dalam Bahasa Indonesia.
class IslamicCalendarApiService {
  static final Map<String, IslamicCalendarMonthResult> _memoryCache = {};

  static Future<IslamicCalendarMonthResult> fetchMonth({
    required int year,
    required int month,
  }) async {
    final cacheKey = '$year-$month';
    if (_memoryCache.containsKey(cacheKey)) {
      return _memoryCache[cacheKey]!;
    }

    try {
      final uri = Uri.parse(
        'https://api.aladhan.com/v1/gToHCalendar/$month/$year',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 9));
      if (response.statusCode == 200) {
        await OfflineResourceService.instance
            .saveCachedCalendarJson(year, month, response.body);
        final parsed = _parseAlAdhanMonthBody(
          body: response.body,
          year: year,
          month: month,
          isFromLiveApi: true,
        );
        _memoryCache[cacheKey] = parsed;
        return parsed;
      }
    } catch (_) {}

    // Cek cache kalender offline hasil unduhan sebelum fallback rumus lokal
    try {
      final cachedBody =
          await OfflineResourceService.instance.readCachedCalendarJson(year, month);
      if (cachedBody != null) {
        final parsed = _parseAlAdhanMonthBody(
          body: cachedBody,
          year: year,
          month: month,
          isFromLiveApi: false,
        );
        _memoryCache[cacheKey] = parsed;
        return parsed;
      }
    } catch (_) {}

    return _buildOfflineFallback(year: year, month: month);
  }

  static IslamicCalendarMonthResult _parseAlAdhanMonthBody({
    required String body,
    required int year,
    required int month,
    required bool isFromLiveApi,
  }) {
    final decoded = jsonDecode(body) as Map<String, dynamic>;
    final rawList = decoded['data'] as List<dynamic>;
    final days = <IslamicCalendarDay>[];

    for (final entry in rawList) {
      final item = entry as Map<String, dynamic>;
      final greg = item['gregorian'] as Map<String, dynamic>;
      final hijri = item['hijri'] as Map<String, dynamic>;
      final hMonthObj = hijri['month'] as Map<String, dynamic>;

      final gDay = int.tryParse(greg['day'].toString()) ?? 1;
      final gDate = DateTime(year, month, gDay);

      final hDay = int.tryParse(hijri['day'].toString()) ?? 1;
      final hMonthNum = (hMonthObj['number'] as num?)?.toInt() ?? 1;
      final hYear = int.tryParse(hijri['year'].toString()) ?? 1448;
      final hArabic = (hMonthObj['ar'] ?? '').toString();
      final hMonthId =
          HijriDateInfo.monthNames[(hMonthNum - 1).clamp(0, 11)];

      final apiHolidays = ((hijri['holidays'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final events = _indonesianIslamicEvents(
        hijriMonth: hMonthNum,
        hijriDay: hDay,
        apiHolidays: apiHolidays,
      );

      days.add(
        IslamicCalendarDay(
          gregorianDate: gDate,
          hijriDay: hDay,
          hijriMonth: hMonthNum,
          hijriMonthNameId: hMonthId,
          hijriMonthArabic: hArabic,
          hijriYear: hYear,
          events: events,
          isAyyamulBidh: hDay >= 13 && hDay <= 15 && !(hMonthNum == 12 && hDay == 13),
        ),
      );
    }

    return IslamicCalendarMonthResult(
      year: year,
      month: month,
      isFromLiveApi: isFromLiveApi,
      days: days,
    );
  }

  static IslamicCalendarMonthResult _buildOfflineFallback({
    required int year,
    required int month,
  }) {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final days = <IslamicCalendarDay>[];
    for (int d = 1; d <= daysInMonth; d++) {
      final gDate = DateTime(year, month, d);
      final h = HijriDateInfo.fromGregorian(gDate);
      final events = _indonesianIslamicEvents(
        hijriMonth: h.month,
        hijriDay: h.day,
        apiHolidays: const [],
      );
      days.add(
        IslamicCalendarDay(
          gregorianDate: gDate,
          hijriDay: h.day,
          hijriMonth: h.month,
          hijriMonthNameId: h.monthName,
          hijriMonthArabic: '',
          hijriYear: h.year,
          events: events,
          isAyyamulBidh: h.day >= 13 && h.day <= 15 && !(h.month == 12 && h.day == 13),
        ),
      );
    }
    return IslamicCalendarMonthResult(
      year: year,
      month: month,
      isFromLiveApi: false,
      days: days,
    );
  }

  /// Seluruh daftar hari besar Islam & terjemahan API dipastikan 100% Bahasa Indonesia.
  static List<String> _indonesianIslamicEvents({
    required int hijriMonth,
    required int hijriDay,
    required List<String> apiHolidays,
  }) {
    final set = <String>{};

    if (hijriMonth == 1 && hijriDay == 1) set.add('Tahun Baru Islam (1 Muharram)');
    if (hijriMonth == 1 && hijriDay == 9) set.add('Puasa Sunnah Tasu\'a');
    if (hijriMonth == 1 && hijriDay == 10) set.add('Puasa Sunnah Asyura');
    if (hijriMonth == 3 && hijriDay == 12) set.add('Maulid Nabi Muhammad SAW');
    if (hijriMonth == 7 && hijriDay == 1) set.add('Awal Bulan Mulia Rajab');
    if (hijriMonth == 7 && hijriDay == 27) set.add('Isra\' Mi\'raj Nabi Muhammad SAW');
    if (hijriMonth == 8 && hijriDay == 15) set.add('Malam Nisfu Sya\'ban');
    if (hijriMonth == 9 && hijriDay == 1) set.add('Awal Ramadhan (Puasa Wajib)');
    if (hijriMonth == 9 && hijriDay == 17) set.add('Peringatan Nuzulul Qur\'an');
    if (hijriMonth == 9 &&
        (hijriDay == 21 || hijriDay == 23 || hijriDay == 25 || hijriDay == 27 || hijriDay == 29)) {
      set.add('Malam Ganjil Lailatul Qadr (10 Hari Terakhir)');
    }
    if (hijriMonth == 10 && hijriDay == 1) set.add('Hari Raya Idul Fitri');
    if (hijriMonth == 10 && hijriDay == 2) set.add('Mulai Puasa Sunnah 6 Hari Syawal');
    if (hijriMonth == 11 && hijriDay == 1) set.add('Awal Bulan Mulia Dzulqa\'dah');
    if (hijriMonth == 12 && hijriDay == 1) set.add('Awal 10 Hari Pertama Dzulhijjah');
    if (hijriMonth == 12 && hijriDay == 8) set.add('Puasa Sunnah Tarwiyah');
    if (hijriMonth == 12 && hijriDay == 9) set.add('Puasa Sunnah Arafah');
    if (hijriMonth == 12 && hijriDay == 10) set.add('Hari Raya Idul Adha');
    if (hijriMonth == 12 && hijriDay >= 11 && hijriDay <= 13) {
      set.add('Hari Tasyrik (Dilarang Berpuasa)');
    }

    if (hijriDay >= 13 &&
        hijriDay <= 15 &&
        hijriMonth != 9 &&
        !(hijriMonth == 12 && hijriDay == 13)) {
      set.add('Puasa Sunnah Ayyamul Bidh');
    }

    // Terjemahkan tag populer dari API ke Bahasa Indonesia jika belum tercakup
    for (final raw in apiHolidays) {
      final lower = raw.toLowerCase();
      if (lower.contains('miraj') || lower.contains('mi\'raj')) {
        set.add('Isra\' Mi\'raj Nabi Muhammad SAW');
      } else if (lower.contains('ramadan') || lower.contains('ramadhan')) {
        set.add('Bulan Suci Ramadhan');
      } else if (lower.contains('fitr')) {
        set.add('Hari Raya Idul Fitri');
      } else if (lower.contains('adha')) {
        set.add('Hari Raya Idul Adha');
      } else if (lower.contains('arafa')) {
        set.add('Hari Arafah (Puasa Sunnah)');
      } else if (lower.contains('ashura')) {
        set.add('Hari Asyura (Puasa Sunnah)');
      } else if (lower.contains('mawlid')) {
        set.add('Maulid Nabi Muhammad SAW');
      } else if (lower.contains('qadr')) {
        set.add('Malam Lailatul Qadr');
      } else if (lower.contains('holy months')) {
        set.add('Awal Bulan-Bulan Haram');
      }
    }

    return set.toList();
  }
}
