import 'package:adhan/adhan.dart';

class PrayerWindow {
  final String key; // subuh | dzuhur | ashar | maghrib | isya
  final String name;
  final String arabicName;
  final DateTime startTime;
  final DateTime endTime;
  final String endTimeLabel;
  final String? cautionNote;

  const PrayerWindow({
    required this.key,
    required this.name,
    required this.arabicName,
    required this.startTime,
    required this.endTime,
    required this.endTimeLabel,
    this.cautionNote,
  });

  bool isActiveAt(DateTime now) {
    return !now.isBefore(startTime) && now.isBefore(endTime);
  }
}

class DailySyafiiSchedule {
  final DateTime date;
  final List<PrayerWindow> prayers;
  final PrayerWindow lateNightIsyaWindow; // Isya kemarin malam hingga fajar Subuh hari ini
  final PrayerWindow tomorrowSubuhWindow; // Subuh esok pagi setelah Isya hari ini
  final DateTime sunrise; // Syuruq (Matahari Terbit)
  final DateTime sunset; // Ghurub (Matahari Terbenam / Maghrib)
  final DateTime middleOfNight; // Nishful Lail
  final DateTime lastThirdOfNight; // Sepertiga Malam Terakhir (Tahajud)

  const DailySyafiiSchedule({
    required this.date,
    required this.prayers,
    required this.lateNightIsyaWindow,
    required this.tomorrowSubuhWindow,
    required this.sunrise,
    required this.sunset,
    required this.middleOfNight,
    required this.lastThirdOfNight,
  });

  /// Mengembalikan sholat yang sedang berjalan (termasuk Isya dini hari 00:00–Subuh).
  PrayerWindow? activePrayerAt(DateTime now) {
    if (lateNightIsyaWindow.isActiveAt(now)) {
      return lateNightIsyaWindow;
    }
    for (final p in prayers) {
      if (p.isActiveAt(now)) return p;
    }
    return null;
  }

  /// Selalu mengembalikan sholat wajib berikutnya di masa depan (`startTime > now`),
  /// termasuk Subuh esok pagi saat Isya sudah masuk di malam hari.
  PrayerWindow nextPrayerAt(DateTime now) {
    for (final p in prayers) {
      if (p.startTime.isAfter(now)) return p;
    }
    return tomorrowSubuhWindow;
  }

  bool isDaylightAt(DateTime now) {
    return !now.isBefore(sunrise) && now.isBefore(sunset);
  }
}

class PrayerTimeService {
  /// Kalkulasi jadwal sholat akurat menggunakan standar Kemenag RI & Mazhab Syafi'i
  /// (Sudut Fajar 20°, Isya 18°, Ashar Syafi'i = bayangan 1x tinggi benda).
  static DailySyafiiSchedule calculateForDate({
    required double latitude,
    required double longitude,
    required DateTime date,
  }) {
    final coordinates = Coordinates(latitude, longitude);
    final params = CalculationParameters(
      fajrAngle: 20.0,
      ishaAngle: 18.0,
    )..madhab = Madhab.shafi;

    // Ihtiyat (kehati-hatian Kemenag RI: +2 menit untuk masuk waktu sholat)
    params.adjustments.fajr = 2;
    params.adjustments.dhuhr = 2;
    params.adjustments.asr = 2;
    params.adjustments.maghrib = 2;
    params.adjustments.isha = 2;

    final yesterday = date.subtract(const Duration(days: 1));
    final tomorrow = date.add(const Duration(days: 1));

    final yesterdayTimes = PrayerTimes(
      coordinates,
      DateComponents(yesterday.year, yesterday.month, yesterday.day),
      params,
    );
    final todayTimes = PrayerTimes(
      coordinates,
      DateComponents(date.year, date.month, date.day),
      params,
    );
    final tomorrowTimes = PrayerTimes(
      coordinates,
      DateComponents(tomorrow.year, tomorrow.month, tomorrow.day),
      params,
    );
    final sunnahTimes = SunnahTimes(todayTimes);
    final prevSunnahTimes = SunnahTimes(yesterdayTimes);

    final karahahStart =
        todayTimes.maghrib.subtract(const Duration(minutes: 20));

    final prayers = <PrayerWindow>[
      PrayerWindow(
        key: 'subuh',
        name: 'Subuh',
        arabicName: 'الفجر',
        startTime: todayTimes.fajr,
        endTime: todayTimes.sunrise,
        endTimeLabel: 'Batas Akhir: Matahari Terbit (Syuruq)',
        cautionNote:
            'Waktu Subuh berakhir tepat saat Matahari Terbit pukul ${formatTime(todayTimes.sunrise)}.',
      ),
      PrayerWindow(
        key: 'dzuhur',
        name: 'Dzuhur',
        arabicName: 'الظهر',
        startTime: todayTimes.dhuhr,
        endTime: todayTimes.asr,
        endTimeLabel: 'Batas Akhir: Masuk Waktu Ashar',
        cautionNote:
            'Dimulai setelah matahari tergelincir (Zawal) hingga bayangan menyamai tinggi benda.',
      ),
      PrayerWindow(
        key: 'ashar',
        name: 'Ashar',
        arabicName: 'العصر',
        startTime: todayTimes.asr,
        endTime: todayTimes.maghrib,
        endTimeLabel: 'Batas Akhir: Matahari Terbenam (Ghurub)',
        cautionNote:
            'Mazhab Syafi\'i (bayangan 1x benda). Hindari menunda hingga matahari menguning (${formatTime(karahahStart)}).',
      ),
      PrayerWindow(
        key: 'maghrib',
        name: 'Maghrib',
        arabicName: 'المغرب',
        startTime: todayTimes.maghrib,
        endTime: todayTimes.isha,
        endTimeLabel: 'Batas Akhir: Hilang Mega Merah (Isya)',
        cautionNote:
            'Masuk tepat saat Matahari Terbenam (${formatTime(todayTimes.maghrib)}). Segera tunaikan karena waktunya singkat.',
      ),
      PrayerWindow(
        key: 'isya',
        name: 'Isya',
        arabicName: 'العشاء',
        startTime: todayTimes.isha,
        endTime: tomorrowTimes.fajr,
        endTimeLabel: 'Batas Akhir: Terbit Fajar Subuh',
        cautionNote:
            'Waktu ikhtiyar utama hingga Nishful Lail (${formatTime(sunnahTimes.middleOfTheNight)}); batas akhir hingga Subuh.',
      ),
    ];

    final lateNightIsya = PrayerWindow(
      key: 'isya',
      name: 'Isya',
      arabicName: 'العشاء',
      startTime: yesterdayTimes.isha,
      endTime: todayTimes.fajr,
      endTimeLabel: 'Batas Akhir: Terbit Fajar Subuh (${formatTime(todayTimes.fajr)})',
      cautionNote:
          'Waktu ikhtiyar utama hingga Nishful Lail (${formatTime(prevSunnahTimes.middleOfTheNight)}); batas akhir hingga Subuh.',
    );

    final tomorrowSubuh = PrayerWindow(
      key: 'subuh',
      name: 'Subuh',
      arabicName: 'الفجر',
      startTime: tomorrowTimes.fajr,
      endTime: tomorrowTimes.sunrise,
      endTimeLabel: 'Batas Akhir: Matahari Terbit (Syuruq)',
      cautionNote:
          'Waktu Subuh berakhir tepat saat Matahari Terbit pukul ${formatTime(tomorrowTimes.sunrise)}.',
    );

    return DailySyafiiSchedule(
      date: date,
      prayers: prayers,
      lateNightIsyaWindow: lateNightIsya,
      tomorrowSubuhWindow: tomorrowSubuh,
      sunrise: todayTimes.sunrise,
      sunset: todayTimes.maghrib,
      middleOfNight: sunnahTimes.middleOfTheNight,
      lastThirdOfNight: sunnahTimes.lastThirdOfTheNight,
    );
  }

  static String formatTime(DateTime time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String formatCountdown(Duration d) {
    if (d.isNegative) return '00:00:00';
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  static String formatHumanEstimate(Duration d) {
    if (d.isNegative) return 'Tiba sekarang';
    final hours = d.inHours;
    final mins = d.inMinutes % 60;
    if (hours > 0 && mins > 0) return '$hours jam $mins menit lagi';
    if (hours > 0) return '$hours jam lagi';
    if (mins > 0) return '$mins menit lagi';
    return '${d.inSeconds} detik lagi';
  }
}
