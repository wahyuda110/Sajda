import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/islamic_content_models.dart';
import '../services/haptic_and_reminder_service.dart';
import '../services/prayer_time_service.dart';
import '../services/quran_offline_repository.dart';
import '../utils/hijri_date.dart';
import 'sacred_glass_theme.dart';

enum ReadingDisplayMode {
  arabicOnly,
  latinOnly,
  arabicAndLatin,
  all,
}

enum HapticLevel { soft, medium, strong, off }

class AppSettingsController extends ChangeNotifier {
  SharedPreferences? _prefs;

  String _userName = '';
  bool _hasCompletedOnboarding = false;

  IslamicThemePreset _themePreset = IslamicThemePreset.masjidMalamHilal;
  SacredGlassPalette _cachedPalette =
      SacredGlassPalette.fromPreset(IslamicThemePreset.masjidMalamHilal);
  String _cachedScheduleKey = '';
  DailySyafiiSchedule? _cachedSchedule;
  double _glassBlur = 18.0;
  double _glassOpacity = 0.44;
  double _arabicFontSize = 31.0;
  double _latinFontSize = 15.0;

  ReadingDisplayMode _readingMode = ReadingDisplayMode.arabicAndLatin;
  HapticLevel _hapticLevel = HapticLevel.medium;
  String _selectedQariCode = '05'; // 05 = Misyari Rasyid Al-Afasi
  String _selectedAdzanId = 'adzan_makkah';
  String _tasbihBeadStyle = 'zamrud';

  // Pengingat Adzan per Waktu Sholat
  bool _adzanMasterEnabled = true;
  Map<String, bool> _adzanPerPrayer = {
    'subuh': true,
    'dzuhur': true,
    'ashar': true,
    'maghrib': true,
    'isya': true,
  };

  // Lokasi & Jadwal Mazhab Syafi'i
  double _latitude = -6.1865;
  double _longitude = 106.8341;
  String _regionName = 'Jakarta Pusat, DKI Jakarta';
  bool _isDetectingLocation = false;
  String? _locationError;

  // Check-in & Poin Istiqomah
  Map<String, List<String>> _checkinsByDate = {};
  int _totalPoints = 0;

  // Progress Bacaan Al-Qur'an 30 Juz & Bookmark Ayat
  int _lastReadSurah = 1;
  String _lastReadSurahName = 'Al-Fatihah';
  int _lastReadAyah = 1;
  int _lastReadJuz = 1;
  int _lastReadGlobalAyah = 1;
  String? _lastReadUpdatedAt;
  bool _hasSavedQuranProgress = false;
  Map<String, dynamic>? _prevQuranMark;
  List<String> _bookmarkedAyahKeys = []; // format "surah:ayah"

  // Getters
  String get userName => _userName;
  String get displayName => _userName.trim().isEmpty ? 'Sahabat' : _userName.trim();
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;

  IslamicThemePreset get themePreset => _themePreset;
  SacredGlassPalette get palette => _cachedPalette;
  bool get isDarkActive => _cachedPalette.isDark;

  double get glassBlur => _glassBlur;
  double get glassOpacity => _glassOpacity;
  double get arabicFontSize => _arabicFontSize;
  double get latinFontSize => _latinFontSize;

  ReadingDisplayMode get readingMode => _readingMode;
  HapticLevel get hapticLevel => _hapticLevel;
  String get selectedQariCode => _selectedQariCode;
  String get selectedAdzanId => _selectedAdzanId;
  String get tasbihBeadStyle => _tasbihBeadStyle;

  bool get adzanMasterEnabled => _adzanMasterEnabled;
  bool isAdzanEnabledFor(String prayerKey) =>
      _adzanMasterEnabled && (_adzanPerPrayer[prayerKey] ?? true);
  Map<String, bool> get adzanPerPrayer => Map.unmodifiable(_adzanPerPrayer);

  double get latitude => _latitude;
  double get longitude => _longitude;
  String get regionName => _regionName;
  bool get isDetectingLocation => _isDetectingLocation;
  String? get locationError => _locationError;

  int get totalPoints => _totalPoints;

  // Getters Progress Al-Qur'an
  int get lastReadSurah => _lastReadSurah;
  String get lastReadSurahName => _lastReadSurahName;
  int get lastReadAyah => _lastReadAyah;
  int get lastReadJuz => _lastReadJuz;
  int get lastReadGlobalAyah => _lastReadGlobalAyah;
  String? get lastReadUpdatedAt => _lastReadUpdatedAt;
  bool get hasSavedQuranProgress => _hasSavedQuranProgress;
  double get khatamProgressRatio =>
      (_lastReadGlobalAyah / QuranOfflineRepository.totalAyahsInQuran)
          .clamp(0.0, 1.0);
  List<String> get bookmarkedAyahKeys => List.unmodifiable(_bookmarkedAyahKeys);

  bool isAyahBookmarked(int surahNo, int ayahNo) =>
      _bookmarkedAyahKeys.contains('$surahNo:$ayahNo');

  DailySyafiiSchedule get todaySchedule {
    final now = DateTime.now();
    final key = '${now.year}-${now.month}-${now.day}_${_latitude}_$_longitude';
    if (_cachedSchedule != null && _cachedScheduleKey == key) {
      return _cachedSchedule!;
    }
    _cachedScheduleKey = key;
    _cachedSchedule = PrayerTimeService.calculateForDate(
      latitude: _latitude,
      longitude: _longitude,
      date: now,
    );
    return _cachedSchedule!;
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _userName = _prefs?.getString('user_name') ?? '';
    _hasCompletedOnboarding = _prefs?.getBool('onboarding_done') ?? false;

    final presetIdx = _prefs?.getInt('islamic_theme_preset_v4') ?? 0;
    _themePreset = IslamicThemePreset
        .values[presetIdx.clamp(0, IslamicThemePreset.values.length - 1)];
    _cachedPalette = SacredGlassPalette.fromPreset(_themePreset);

    _glassBlur = (_prefs?.getDouble('glass_blur') ?? 18.0).clamp(12.0, 24.0);
    _glassOpacity = _prefs?.getDouble('glass_opacity') ?? 0.44;
    _arabicFontSize = _prefs?.getDouble('arabic_font_size') ?? 31.0;
    _latinFontSize = _prefs?.getDouble('latin_font_size') ?? 15.0;

    final readIdx = _prefs?.getInt('reading_mode') ?? 2;
    _readingMode = ReadingDisplayMode
        .values[readIdx.clamp(0, ReadingDisplayMode.values.length - 1)];

    final hapticIdx = _prefs?.getInt('haptic_level') ?? 1;
    _hapticLevel =
        HapticLevel.values[hapticIdx.clamp(0, HapticLevel.values.length - 1)];

    _selectedQariCode = _prefs?.getString('qari_code') ?? '05';
    _selectedAdzanId = _prefs?.getString('selected_adzan_id') ?? 'adzan_makkah';
    _tasbihBeadStyle = _prefs?.getString('tasbih_bead_style') ?? 'zamrud';
    _adzanMasterEnabled = _prefs?.getBool('adzan_master_enabled') ?? true;

    final rawAdzanMap = _prefs?.getString('adzan_per_prayer');
    if (rawAdzanMap != null && rawAdzanMap.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawAdzanMap) as Map<String, dynamic>;
        _adzanPerPrayer = {
          'subuh': decoded['subuh'] != false,
          'dzuhur': decoded['dzuhur'] != false,
          'ashar': decoded['ashar'] != false,
          'maghrib': decoded['maghrib'] != false,
          'isya': decoded['isya'] != false,
        };
      } catch (_) {}
    }

    _latitude = _prefs?.getDouble('lat') ?? -6.1865;
    _longitude = _prefs?.getDouble('lng') ?? 106.8341;
    _regionName = _prefs?.getString('region_name') ?? 'Jakarta Pusat, DKI Jakarta';

    final rawCheckins = _prefs?.getString('checkins_by_date');
    if (rawCheckins != null && rawCheckins.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawCheckins) as Map<String, dynamic>;
        _checkinsByDate = decoded.map(
          (key, value) => MapEntry(
            key,
            (value as List<dynamic>).map((e) => e.toString()).toList(),
          ),
        );
      } catch (_) {
        _checkinsByDate = {};
      }
    }
    _recalculateTotalPoints();

    // Muat Progress Bacaan Al-Qur'an
    _hasSavedQuranProgress = _prefs?.getBool('quran_has_progress') ?? false;
    _lastReadSurah = _prefs?.getInt('quran_last_surah') ?? 1;
    _lastReadSurahName = _prefs?.getString('quran_last_surah_name') ?? 'Al-Fatihah';
    _lastReadAyah = _prefs?.getInt('quran_last_ayah') ?? 1;
    _lastReadJuz = _prefs?.getInt('quran_last_juz') ?? 1;
    _lastReadGlobalAyah = _prefs?.getInt('quran_last_global_ayah') ?? 1;
    _lastReadUpdatedAt = _prefs?.getString('quran_last_updated');
    final rawPrevMark = _prefs?.getString('quran_prev_mark_json');
    if (rawPrevMark != null && rawPrevMark.isNotEmpty) {
      try {
        _prevQuranMark = jsonDecode(rawPrevMark) as Map<String, dynamic>;
      } catch (_) {
        _prevQuranMark = null;
      }
    }
    _bookmarkedAyahKeys = _prefs?.getStringList('quran_bookmarks') ?? [];

    notifyListeners();
    if (_hasCompletedOnboarding && _adzanMasterEnabled) {
      _rescheduleAdzanSilently();
    }
  }

  Future<void> completeOnboarding({
    required String name,
    IslamicThemePreset? preset,
  }) async {
    _userName = name.trim();
    _hasCompletedOnboarding = true;
    if (preset != null) {
      _themePreset = preset;
      _cachedPalette = SacredGlassPalette.fromPreset(preset);
      await _prefs?.setInt('islamic_theme_preset_v4', preset.index);
    }
    await _prefs?.setString('user_name', _userName);
    await _prefs?.setBool('onboarding_done', true);
    notifyListeners();
    if (_adzanMasterEnabled) {
      await _rescheduleAdzanSilently();
    }
  }

  Future<void> updateUserName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _userName = trimmed;
    await _prefs?.setString('user_name', _userName);
    notifyListeners();
    if (_adzanMasterEnabled) {
      await _rescheduleAdzanSilently();
    }
  }

  Future<void> setThemePreset(IslamicThemePreset preset) async {
    _themePreset = preset;
    _cachedPalette = SacredGlassPalette.fromPreset(preset);
    await _prefs?.setInt('islamic_theme_preset_v4', preset.index);
    notifyListeners();
  }

  Future<void> toggleLightDarkQuick() async {
    final next = isDarkActive
        ? IslamicThemePreset.kaabahSiang
        : IslamicThemePreset.masjidMalamHilal;
    await setThemePreset(next);
  }

  Future<void> setGlassBlur(double value) async {
    _glassBlur = value.clamp(12.0, 36.0);
    await _prefs?.setDouble('glass_blur', _glassBlur);
    notifyListeners();
  }

  Future<void> setGlassOpacity(double value) async {
    _glassOpacity = value.clamp(0.32, 0.78);
    await _prefs?.setDouble('glass_opacity', _glassOpacity);
    notifyListeners();
  }

  Future<void> setArabicFontSize(double value) async {
    _arabicFontSize = value.clamp(24.0, 44.0);
    await _prefs?.setDouble('arabic_font_size', _arabicFontSize);
    notifyListeners();
  }

  Future<void> setLatinFontSize(double value) async {
    _latinFontSize = value.clamp(13.0, 20.0);
    await _prefs?.setDouble('latin_font_size', _latinFontSize);
    notifyListeners();
  }

  Future<void> setReadingMode(ReadingDisplayMode mode) async {
    _readingMode = mode;
    await _prefs?.setInt('reading_mode', mode.index);
    notifyListeners();
  }

  Future<void> setHapticLevel(HapticLevel level) async {
    _hapticLevel = level;
    await _prefs?.setInt('haptic_level', level.index);
    notifyListeners();
  }

  Future<void> setTasbihBeadStyle(String styleId) async {
    _tasbihBeadStyle = styleId;
    await _prefs?.setString('tasbih_bead_style', styleId);
    notifyListeners();
  }

  Future<void> setSelectedQari(String code) async {
    _selectedQariCode = code;
    await _prefs?.setString('qari_code', code);
    notifyListeners();
  }

  Future<void> setSelectedAdzanId(String id) async {
    _selectedAdzanId = HapticAndReminderService.voiceById(id).id;
    await _prefs?.setString('selected_adzan_id', _selectedAdzanId);
    notifyListeners();
    if (_adzanMasterEnabled) {
      await _rescheduleAdzanSilently();
    }
  }

  Future<void> setAdzanMasterEnabled(bool enabled) async {
    _adzanMasterEnabled = enabled;
    await _prefs?.setBool('adzan_master_enabled', enabled);
    notifyListeners();
    if (enabled) {
      await _rescheduleAdzanSilently();
    } else {
      await HapticAndReminderService.instance.cancelAllReminders();
    }
  }

  Future<void> setAdzanEnabledForPrayer(String prayerKey, bool enabled) async {
    _adzanPerPrayer[prayerKey] = enabled;
    await _prefs?.setString('adzan_per_prayer', jsonEncode(_adzanPerPrayer));
    notifyListeners();
    if (_adzanMasterEnabled) {
      await _rescheduleAdzanSilently();
    }
  }

  // --- Simpan & Undo Progress Bacaan Al-Qur'an + Bookmark Ayat ---
  /// Mengembalikan `true` jika ayat berhasil disimpan sebagai batas baca,
  /// atau `false` jika pengguna mengetuk ulang ayat yang sudah tersimpan (UNDO -> kembali ke batas sebelumnya / reset).
  Future<bool> toggleQuranProgressMark({
    required int surahNumber,
    required String surahName,
    required int ayahNumber,
    required int juzNumber,
    required int globalAyah,
  }) async {
    final isAlreadyMarkedHere = _hasSavedQuranProgress &&
        _lastReadSurah == surahNumber &&
        _lastReadAyah == ayahNumber;

    if (isAlreadyMarkedHere) {
      // UNDO: kembalikan ke tanda batas sebelumnya (atau kosongkan jika belum ada)
      final prev = _prevQuranMark;
      if (prev != null && prev['has'] == true) {
        _hasSavedQuranProgress = true;
        _lastReadSurah = (prev['surah'] as num?)?.toInt() ?? 1;
        _lastReadSurahName = (prev['surahName'] ?? 'Al-Fatihah').toString();
        _lastReadAyah = (prev['ayah'] as num?)?.toInt() ?? 1;
        _lastReadJuz = (prev['juz'] as num?)?.toInt() ?? 1;
        _lastReadGlobalAyah = (prev['global'] as num?)?.toInt() ?? 1;
        _lastReadUpdatedAt = prev['updated']?.toString();
      } else {
        _hasSavedQuranProgress = false;
        _lastReadSurah = 1;
        _lastReadSurahName = 'Al-Fatihah';
        _lastReadAyah = 1;
        _lastReadJuz = 1;
        _lastReadGlobalAyah = 1;
        _lastReadUpdatedAt = null;
      }
      _prevQuranMark = null;
      await _persistQuranProgressState();
      notifyListeners();
      return false;
    }

    // Simpan snapshot sebelum mengubah agar bisa di-undo jika diklik lagi
    _prevQuranMark = {
      'has': _hasSavedQuranProgress,
      'surah': _lastReadSurah,
      'surahName': _lastReadSurahName,
      'ayah': _lastReadAyah,
      'juz': _lastReadJuz,
      'global': _lastReadGlobalAyah,
      'updated': _lastReadUpdatedAt,
    };

    await saveQuranProgress(
      surahNumber: surahNumber,
      surahName: surahName,
      ayahNumber: ayahNumber,
      juzNumber: juzNumber,
      globalAyah: globalAyah,
    );
    return true;
  }

  Future<void> saveQuranProgress({
    required int surahNumber,
    required String surahName,
    required int ayahNumber,
    required int juzNumber,
    required int globalAyah,
  }) async {
    final now = DateTime.now();
    final timeStr =
        '${HijriDateInfo.formatGregorianIndonesian(now)} • ${PrayerTimeService.formatTime(now)}';
    _hasSavedQuranProgress = true;
    _lastReadSurah = surahNumber;
    _lastReadSurahName = surahName;
    _lastReadAyah = ayahNumber;
    _lastReadJuz = juzNumber;
    _lastReadGlobalAyah = globalAyah;
    _lastReadUpdatedAt = timeStr;

    await _persistQuranProgressState();
    notifyListeners();
  }

  Future<void> _persistQuranProgressState() async {
    await _prefs?.setBool('quran_has_progress', _hasSavedQuranProgress);
    await _prefs?.setInt('quran_last_surah', _lastReadSurah);
    await _prefs?.setString('quran_last_surah_name', _lastReadSurahName);
    await _prefs?.setInt('quran_last_ayah', _lastReadAyah);
    await _prefs?.setInt('quran_last_juz', _lastReadJuz);
    await _prefs?.setInt('quran_last_global_ayah', _lastReadGlobalAyah);
    if (_lastReadUpdatedAt != null) {
      await _prefs?.setString('quran_last_updated', _lastReadUpdatedAt!);
    } else {
      await _prefs?.remove('quran_last_updated');
    }
    if (_prevQuranMark != null) {
      await _prefs?.setString('quran_prev_mark_json', jsonEncode(_prevQuranMark));
    } else {
      await _prefs?.remove('quran_prev_mark_json');
    }
  }

  Future<bool> toggleAyahBookmark(int surahNo, int ayahNo) async {
    final key = '$surahNo:$ayahNo';
    final added = !_bookmarkedAyahKeys.contains(key);
    if (added) {
      _bookmarkedAyahKeys = [key, ..._bookmarkedAyahKeys];
    } else {
      _bookmarkedAyahKeys =
          _bookmarkedAyahKeys.where((k) => k != key).toList();
    }
    await _prefs?.setStringList('quran_bookmarks', _bookmarkedAyahKeys);
    notifyListeners();
    return added;
  }

  // --- Pelacakan Wilayah GPS & Pilih Kota Manual ---
  Future<void> selectManualCity(IndonesianCity city) async {
    _latitude = city.latitude;
    _longitude = city.longitude;
    _regionName = city.displayLabel;
    _locationError = null;
    await _prefs?.setDouble('lat', _latitude);
    await _prefs?.setDouble('lng', _longitude);
    await _prefs?.setString('region_name', _regionName);
    notifyListeners();
    if (_adzanMasterEnabled) {
      await _rescheduleAdzanSilently();
    }
  }

  Future<bool> detectGpsLocation() async {
    _isDetectingLocation = true;
    _locationError = null;
    notifyListeners();

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _locationError = 'Layanan GPS nonaktif. Silakan pilih kota manual.';
        _isDetectingLocation = false;
        notifyListeners();
        return false;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _locationError = 'Izin lokasi ditolak. Gunakan pilihan kota manual.';
        _isDetectingLocation = false;
        notifyListeners();
        return false;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );

      _latitude = pos.latitude;
      _longitude = pos.longitude;

      String resolvedName =
          '${pos.latitude.toStringAsFixed(3)}, ${pos.longitude.toStringAsFixed(3)}';
      try {
        final placemarks = await Geocoding()
            .placemarkFromCoordinates(pos.latitude, pos.longitude);
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          final parts = <String>[
            if ((p.subAdministrativeArea ?? '').trim().isNotEmpty)
              p.subAdministrativeArea!.trim()
            else if ((p.locality ?? '').trim().isNotEmpty)
              p.locality!.trim(),
            if ((p.administrativeArea ?? '').trim().isNotEmpty)
              p.administrativeArea!.trim(),
          ];
          if (parts.isNotEmpty) {
            resolvedName = parts.join(', ');
          }
        }
      } catch (_) {
        resolvedName = _nearestCityLabel(pos.latitude, pos.longitude);
      }

      _regionName = resolvedName;
      await _prefs?.setDouble('lat', _latitude);
      await _prefs?.setDouble('lng', _longitude);
      await _prefs?.setString('region_name', _regionName);

      _isDetectingLocation = false;
      notifyListeners();
      if (_adzanMasterEnabled) {
        await _rescheduleAdzanSilently();
      }
      return true;
    } catch (_) {
      _locationError =
          'Tidak dapat membaca sinyal GPS saat ini. Pilih wilayah manual tersedia.';
      _isDetectingLocation = false;
      notifyListeners();
      return false;
    }
  }

  String _nearestCityLabel(double lat, double lng) {
    IndonesianCity best = kIndonesianCities.first;
    double bestDist = double.infinity;
    for (final c in kIndonesianCities) {
      final dLat = c.latitude - lat;
      final dLng = c.longitude - lng;
      final dist = dLat * dLat + dLng * dLng;
      if (dist < bestDist) {
        bestDist = dist;
        best = c;
      }
    }
    return best.displayLabel;
  }

  // --- Check-in Sholat 5 Waktu & Poin ---
  List<String> checkinsForDate(DateTime date) {
    final key = HijriDateInfo.dateKey(date);
    return List<String>.unmodifiable(_checkinsByDate[key] ?? const []);
  }

  bool isPrayerCheckedInToday(String prayerKey) {
    final todayKey = HijriDateInfo.dateKey(DateTime.now());
    return (_checkinsByDate[todayKey] ?? const []).contains(prayerKey);
  }

  int get todayCheckinCount => checkinsForDate(DateTime.now()).length;

  int get todayPoints {
    final count = todayCheckinCount;
    return count * 20 + (count >= 5 ? 50 : 0);
  }

  int get currentStreakDays {
    int streak = 0;
    final now = DateTime.now();
    for (int i = 0; i < 365; i++) {
      final date = now.subtract(Duration(days: i));
      final count = checkinsForDate(date).length;
      if (count >= 5) {
        streak++;
      } else if (i == 0 && count > 0) {
        continue;
      } else {
        break;
      }
    }
    return streak;
  }

  List<MapEntry<DateTime, int>> get last7DaysCheckins {
    final now = DateTime.now();
    return List.generate(7, (idx) {
      final day = now.subtract(Duration(days: 6 - idx));
      return MapEntry(day, checkinsForDate(day).length);
    });
  }

  Future<bool> togglePrayerCheckIn(String prayerKey) async {
    final todayKey = HijriDateInfo.dateKey(DateTime.now());
    final list = List<String>.from(_checkinsByDate[todayKey] ?? const []);
    final bool added;
    if (list.contains(prayerKey)) {
      list.remove(prayerKey);
      added = false;
    } else {
      list.add(prayerKey);
      added = true;
    }
    _checkinsByDate[todayKey] = list;
    _recalculateTotalPoints();
    await _prefs?.setString('checkins_by_date', jsonEncode(_checkinsByDate));
    notifyListeners();
    return added;
  }

  void _recalculateTotalPoints() {
    int sum = 0;
    for (final list in _checkinsByDate.values) {
      final uniqueCount = list.toSet().length;
      sum += uniqueCount * 20;
      if (uniqueCount >= 5) {
        sum += 50;
      }
    }
    _totalPoints = sum;
  }

  Future<void> _rescheduleAdzanSilently() async {
    try {
      await HapticAndReminderService.instance.scheduleAdzanPrayerReminders(
        userName: displayName,
        regionName: _regionName,
        schedule: todaySchedule,
        enabledMap: _adzanPerPrayer,
        adzanId: _selectedAdzanId,
      );
    } catch (_) {}
  }
}
