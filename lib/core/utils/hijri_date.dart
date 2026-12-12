class HijriDateInfo {
  final int day;
  final int month;
  final int year;

  const HijriDateInfo({
    required this.day,
    required this.month,
    required this.year,
  });

  static const List<String> monthNames = [
    'Muharram',
    'Safar',
    'Rabiul Awal',
    'Rabiul Akhir',
    'Jumadil Awal',
    'Jumadil Akhir',
    'Rajab',
    'Sya\'ban',
    'Ramadhan',
    'Syawal',
    'Dzulqa\'dah',
    'Dzulhijjah',
  ];

  static const List<String> indonesianDays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Ahad',
  ];

  static const List<String> indonesianMonths = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  String get monthName => monthNames[(month - 1).clamp(0, 11)];

  String get formatted => '$day $monthName $year H';

  /// Kuwaiti / Tabular astronomical Hijri calendar algorithm.
  static HijriDateInfo fromGregorian(DateTime date, {int dayAdjustment = 0}) {
    final adjusted = date.add(Duration(days: dayAdjustment));
    int d = adjusted.day;
    int m = adjusted.month;
    int y = adjusted.year;

    if (m < 3) {
      y -= 1;
      m += 12;
    }

    final int a = y ~/ 100;
    final int b = 2 - a + (a ~/ 4);
    final int jd = (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        d +
        b -
        1524;

    int l = jd - 1948440 + 10632;
    final int n = (l - 1) ~/ 10631;
    l = l - 10631 * n + 354;
    final int j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
        (l ~/ 5670) * ((43 * l) ~/ 15238);
    l = l -
        ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
        (j ~/ 16) * ((15238 * j) ~/ 43) +
        29;

    final int hMonth = (24 * l) ~/ 709;
    final int hDay = l - ((709 * hMonth) ~/ 24);
    final int hYear = 30 * n + j - 30;

    return HijriDateInfo(day: hDay, month: hMonth, year: hYear);
  }

  static String formatGregorianIndonesian(DateTime date) {
    final dayName = indonesianDays[(date.weekday - 1).clamp(0, 6)];
    final monthName = indonesianMonths[(date.month - 1).clamp(0, 11)];
    return '$dayName, ${date.day} $monthName ${date.year}';
  }

  static String dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
