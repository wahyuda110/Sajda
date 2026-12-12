import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tuntunan_sholat/core/services/haptic_and_reminder_service.dart';
import 'package:tuntunan_sholat/core/services/prayer_time_service.dart';
import 'package:tuntunan_sholat/core/services/quran_offline_repository.dart';
import 'package:tuntunan_sholat/core/theme/app_settings_controller.dart';
import 'package:tuntunan_sholat/core/theme/sacred_glass_theme.dart';
import 'package:tuntunan_sholat/core/widgets/sacred_icons.dart';
import 'package:tuntunan_sholat/data/daily_quotes_data.dart';
import 'package:tuntunan_sholat/data/fardhu_prayers_data.dart';
import 'package:tuntunan_sholat/data/models/islamic_content_models.dart';
import 'package:tuntunan_sholat/data/sunnah_prayers_data.dart';
import 'package:tuntunan_sholat/data/thaharah_and_daily_surahs_data.dart';
import 'package:tuntunan_sholat/features/dzikir/dzikir_screen.dart';
import 'package:tuntunan_sholat/features/sholat/sholat_screen.dart';
import 'package:tuntunan_sholat/features/splash/sajda_splash_screen.dart';
import 'package:tuntunan_sholat/main.dart';

void main() {
  testWidgets(
      'Onboarding flows into Home with next-prayer countdown, daily quote & check-in',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final controller = AppSettingsController();
    await controller.init();

    await tester.pumpWidget(BelajarSholatApp(settings: controller));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Siapa nama panggilan Anda?'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Fajar');
    final startButton = find.text('Mulai Belajar Sholat');
    await tester.ensureVisible(startButton);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(startButton);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 200));

    // Verifikasi brand Sajda, sapaan nama, estimasi sholat berikutnya tanpa minus & petikan mutiara
    expect(find.text('SAJDA'), findsOneWidget);
    expect(find.textContaining('Fajar'), findsWidgets);
    expect(find.textContaining('Berikutnya: '), findsOneWidget);
    expect(find.text('Sisa Menuju Akhir'), findsNothing);
    expect(find.textContaining('-0'), findsNothing);
    expect(find.textContaining('-1'), findsNothing);
    final todayQuote = DailyWisdomQuote.forDate(DateTime.now());
    expect(find.text(todayQuote.source), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Check-in Sholat 5 Waktu'), findsOneWidget);
  });

  test('Daily wisdom quotes do not repeat on consecutive days', () {
    final day1 = DailyWisdomQuote.forDate(DateTime(2026, 12, 11));
    final day2 = DailyWisdomQuote.forDate(DateTime(2026, 12, 12));
    final day3 = DailyWisdomQuote.forDate(DateTime(2026, 12, 13));
    expect(day1.quote, isNot(equals(day2.quote)));
    expect(day2.quote, isNot(equals(day3.quote)));
  });

  test('PrayerTimeService handles late-night Isya & positive Subuh countdown at 23:15 and 00:15',
      () {
    final lateNight = DateTime(2026, 12, 11, 23, 15);
    final sched1 = PrayerTimeService.calculateForDate(
      latitude: 3.5952,
      longitude: 98.6722,
      date: lateNight,
    );
    final active1 = sched1.activePrayerAt(lateNight);
    final next1 = sched1.nextPrayerAt(lateNight);
    expect(active1?.key, equals('isya'));
    expect(next1.key, equals('subuh'));
    expect(next1.startTime.isAfter(lateNight), isTrue);

    final pastMidnight = DateTime(2026, 12, 12, 0, 15);
    final sched2 = PrayerTimeService.calculateForDate(
      latitude: 3.5952,
      longitude: 98.6722,
      date: pastMidnight,
    );
    final active2 = sched2.activePrayerAt(pastMidnight);
    final next2 = sched2.nextPrayerAt(pastMidnight);
    expect(active2?.key, equals('isya'));
    expect(next2.key, equals('subuh'));
    expect(next2.startTime.isAfter(pastMidnight), isTrue);
  });

  test('Al-Quran progress toggle supports save & undo, and 13 HD user themes exist',
      () async {
    SharedPreferences.setMockInitialValues({});
    final controller = AppSettingsController();
    await controller.init();

    expect(controller.hasSavedQuranProgress, isFalse);
    expect(kIslamicThemeCatalog.length, equals(13));

    // Klik 1: Tandai Batas -> Tersimpan
    final saved1 = await controller.toggleQuranProgressMark(
      surahNumber: 36,
      surahName: 'Yasin',
      ayahNumber: 40,
      juzNumber: 23,
      globalAyah: 3745,
    );
    expect(saved1, isTrue);
    expect(controller.hasSavedQuranProgress, isTrue);
    expect(controller.lastReadSurah, equals(36));
    expect(controller.lastReadAyah, equals(40));
    expect(controller.khatamProgressRatio, closeTo(3745 / 6236, 0.0001));

    // Klik 2 pada ayat yang sama: UNDO -> kembali tidak tersimpan
    final saved2 = await controller.toggleQuranProgressMark(
      surahNumber: 36,
      surahName: 'Yasin',
      ayahNumber: 40,
      juzNumber: 23,
      globalAyah: 3745,
    );
    expect(saved2, isFalse);
    expect(controller.hasSavedQuranProgress, isFalse);

    // Uji undo ke tanda batas sebelumnya (Ayah 1 -> Ayah 5 -> Undo -> kembali ke Ayah 1)
    await controller.toggleQuranProgressMark(
      surahNumber: 18,
      surahName: 'Al-Kahf',
      ayahNumber: 10,
      juzNumber: 15,
      globalAyah: 2150,
    );
    await controller.toggleQuranProgressMark(
      surahNumber: 18,
      surahName: 'Al-Kahf',
      ayahNumber: 25,
      juzNumber: 15,
      globalAyah: 2165,
    );
    expect(controller.lastReadAyah, equals(25));

    final undoneToPrev = await controller.toggleQuranProgressMark(
      surahNumber: 18,
      surahName: 'Al-Kahf',
      ayahNumber: 25,
      juzNumber: 15,
      globalAyah: 2165,
    );
    expect(undoneToPrev, isFalse);
    expect(controller.hasSavedQuranProgress, isTrue);
    expect(controller.lastReadSurah, equals(18));
    expect(controller.lastReadAyah, equals(10));
  });

  test('All bundled real-human audio assets referenced across Sholat, Thaharah, Sunnah & Duas exist on disk', () {
    final referenced = <String>{};
    void collect(RecitationItem item) {
      for (final seg in item.segments) {
        final url = seg.audioUrl;
        if (url != null && url.startsWith('asset:///')) {
          referenced.add(url.substring('asset:///'.length));
        }
      }
    }

    for (final p in kFardhuPrayers) {
      for (final role in PrayerRole.values) {
        for (final step in buildFardhuPrayerSteps(
          prayer: p,
          role: role,
        )) {
          collect(step.recitation);
          for (final seg in step.recitation.segments) {
            expect(
              seg.audioUrl?.contains('vo_fatihah_') ?? false,
              isFalse,
              reason: 'Al-Fatihah in Fardhu must use Qari audio, not vo_fatihah_*',
            );
          }
        }
      }
    }
    for (final role in PrayerRole.values) {
      for (final gender in JenazahGender.values) {
        for (final g in buildSunnahAndJenazahGuides(
          jenazahGender: gender,
          role: role,
        )) {
          for (final step in g.steps) {
            collect(step.recitation);
            for (final seg in step.recitation.segments) {
              expect(
                seg.audioUrl?.contains('vo_fatihah_') ?? false,
                isFalse,
                reason: 'Al-Fatihah in Jenazah must use Qari audio, not vo_fatihah_*',
              );
            }
          }
        }
      }
    }
    for (final item in kThaharahGuides) {
      collect(item);
    }
    for (final item in kDailySurahs) {
      collect(item);
    }
    for (final item in kDailyDuas) {
      collect(item);
    }

    expect(referenced.length, greaterThanOrEqualTo(60));
    for (final assetPath in referenced) {
      final f = File(assetPath);
      expect(f.existsSync(), isTrue, reason: 'Missing audio asset: $assetPath');
      expect(f.lengthSync(), greaterThan(10000), reason: 'Audio asset too small: $assetPath');
    }
  });

  test('cleanWaqfLatin cleans all parenthesized wasl endings across all 6,236 Quran ayahs', () {
    expect(
      cleanWaqfLatin('Bismillāhir-rahmānir-rahīm(i).'),
      equals('Bismillāhir-rahmānir-rahīm.'),
    );
    expect(
      cleanWaqfLatin('Qul huwallāhu ahad(un).'),
      equals('Qul huwallāhu ahad.'),
    );
    expect(
      cleanWaqfLatin('Wasta\'īnū bish-shabri wash-shalāh(ti),'),
      equals('Wasta\'īnū bish-shabri wash-shalāh,'),
    );

    final raw = File('assets/data/quran_complete_id.json').readAsStringSync();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final surahs = decoded['surahs'] as List<dynamic>;
    int checked = 0;
    for (final s in surahs) {
      for (final v in (s as Map<String, dynamic>)['verses'] as List<dynamic>) {
        final cleaned = cleanWaqfLatin((v as Map<String, dynamic>)['tr'] as String);
        expect(cleaned.contains('('), isFalse, reason: 'Leftover "(" in: $cleaned');
        expect(cleaned.contains(')'), isFalse, reason: 'Leftover ")" in: $cleaned');
        checked++;
      }
    }
    expect(checked, equals(6236));
  });

  test(
      'Wave 8: All 13 user HD themes, distinct dynamic palettes, 18 studio 3D icons & dynamic Qari IDs',
      () {
    expect(kIslamicThemeCatalog.length, equals(13));
    for (final spec in kIslamicThemeCatalog) {
      final f = File(spec.assetPath);
      expect(f.existsSync(), isTrue, reason: 'Missing theme artwork: ${spec.assetPath}');
      expect(f.lengthSync(), greaterThan(20000),
          reason: 'Theme artwork unexpectedly small: ${spec.assetPath}');
    }

    final pMalam = SacredGlassPalette.fromPreset(
      IslamicThemePreset.masjidMalamHilal,
    );
    final pSiang = SacredGlassPalette.fromPreset(
      IslamicThemePreset.kaabahSiang,
    );
    final pMaghrib = SacredGlassPalette.fromPreset(
      IslamicThemePreset.masjidMaghribHilal,
    );

    expect(pMalam.iconPrimary, isNot(equals(pSiang.iconPrimary)));
    expect(pSiang.iconPrimary, isNot(equals(pMaghrib.iconPrimary)));
    expect(pMalam.iconSecondary, isNot(equals(pSiang.iconSecondary)));
    expect(pMalam.iconMuted, isNot(equals(pSiang.iconMuted)));

    for (final iconPath in const [
      'assets/images/icons3d/icon_3d_home_mosque.png',
      'assets/images/icons3d/icon_3d_kaabah.png',
      'assets/images/icons3d/icon_3d_quran.png',
      'assets/images/icons3d/icon_3d_calendar.png',
      'assets/images/icons3d/icon_3d_tasbih.png',
      'assets/images/icons3d/icon_3d_settings.png',
      'assets/images/icons3d/icon_3d_subuh.png',
      'assets/images/icons3d/icon_3d_dzuhur.png',
      'assets/images/icons3d/icon_3d_ashar.png',
      'assets/images/icons3d/icon_3d_maghrib.png',
      'assets/images/icons3d/icon_3d_isya.png',
      'assets/images/icons3d/icon_3d_adzan.png',
      'assets/images/icons3d/icon_3d_location.png',
      'assets/images/icons3d/icon_3d_star.png',
      'assets/images/icons3d/icon_3d_lantern.png',
      'assets/images/icons3d/icon_3d_check.png',
      'assets/images/icons3d/icon_3d_sun_mode.png',
      'assets/images/icons3d/icon_3d_moon_mode.png',
      'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png',
      'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_round.png',
      'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml',
      'android/app/src/main/res/drawable-nodpi/ic_launcher_foreground.png',
      'android/app/src/main/res/drawable/transparent_splash_icon.xml',
      'android/app/src/main/res/values-v31/styles.xml',
      'assets/images/brand/sajda_emblem_hd.png',
      'assets/images/tasbih3d/bead_zamrud.png',
      'assets/images/tasbih3d/bead_kokka.png',
      'assets/images/tasbih3d/bead_mutiara.png',
      'assets/images/tasbih3d/bead_safir.png',
      'assets/images/tasbih3d/bead_onyx.png',
      'assets/images/tasbih3d/bead_ambar.png',
    ]) {
      final f = File(iconPath);
      expect(f.existsSync(), isTrue, reason: 'Missing icon asset: $iconPath');
      if (iconPath.endsWith('.png')) {
        expect(f.lengthSync(), greaterThan(4000),
            reason: 'Icon PNG unexpectedly small: $iconPath');
      }
    }
    expect(
      File('android/app/src/main/res/drawable/ic_launcher_foreground.png')
          .existsSync(),
      isFalse,
      reason: 'Old blurry mdpi drawable/ic_launcher_foreground.png must be removed',
    );
    expect(
      File('android/app/src/main/res/drawable-nodpi/splash_emblem_hd.png')
          .existsSync(),
      isFalse,
      reason: 'Static pre-splash emblem PNG must be removed so animated splash runs immediately',
    );

    // Verify dynamic Qari ID changes so VoLyricPlayerCard reloads audio immediately
    final q05 = QuranOfflineRepository.recitationForQari(
      kSurahAlFatihah,
      qariCode: '05',
      surahNumber: 1,
    );
    final q03 = QuranOfflineRepository.recitationForQari(
      kSurahAlFatihah,
      qariCode: '03',
      surahNumber: 1,
    );
    expect(q05.id, isNot(equals(q03.id)));
    expect(q05.segments.first.audioUrl, contains('001001.mp3'));
    expect(q03.segments.first.audioUrl, contains('Abdurrahmaan_As-Sudais_192kbps'));
  });

  testWidgets(
      'SholatScreen replaces 2R/3R/4R boxes with celestial sun/moon icons for all 5 prayers',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({'onboarding_done': true});
    final controller = AppSettingsController();
    await controller.init();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SholatScreen(
            settings: controller,
            palette: controller.palette,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(PrayerTimeCelestialIcon), findsNWidgets(5));
    expect(find.text('2R'), findsNothing);
    expect(find.text('3R'), findsNothing);
    expect(find.text('4R'), findsNothing);
  });

  test(
      'All 6 Adzan voices exist in assets & Android res/raw, and selectedAdzanId persists',
      () async {
    expect(kAdzanVoiceCatalog.length, equals(6));
    for (final v in kAdzanVoiceCatalog) {
      final assetFile = File(v.assetPath);
      final rawFile = File('android/app/src/main/res/raw/${v.rawResourceName}.mp3');
      expect(assetFile.existsSync(), isTrue, reason: 'Missing Adzan asset: ${v.assetPath}');
      expect(assetFile.lengthSync(), greaterThan(200000),
          reason: 'Adzan asset too small: ${v.assetPath}');
      expect(rawFile.existsSync(), isTrue, reason: 'Missing Android raw Adzan: ${rawFile.path}');
    }

    SharedPreferences.setMockInitialValues({});
    final controller = AppSettingsController();
    await controller.init();
    expect(controller.selectedAdzanId, equals('adzan_makkah'));

    await controller.setSelectedAdzanId('adzan_mishary');
    expect(controller.selectedAdzanId, equals('adzan_mishary'));

    // Verify sliced user VO files (Sendiri, Makmum, Imam) + restored authentic Shaikh clips exist
    for (final voFile in const [
      'assets/audio/human/niat_subuh.mp3',
      'assets/audio/human/niat_subuh_makmum.mp3',
      'assets/audio/human/niat_subuh_imam.mp3',
      'assets/audio/human/niat_isya_makmum.mp3',
      'assets/audio/human/niat_isya_imam.mp3',
      'assets/audio/human/niat_tahajud_makmum.mp3',
      'assets/audio/human/niat_witir_1_imam.mp3',
      'assets/audio/human/jenazah_niat_laki_makmum.mp3',
      'assets/audio/human/jenazah_niat_perempuan_imam.mp3',
      'assets/audio/human/iftitah_s2.mp3',
      'assets/audio/human/itidal_1.mp3',
      'assets/audio/human/itidal_2.mp3',
      'assets/audio/human/qunut_s1.mp3',
      'assets/audio/human/qunut_s9.mp3',
      'assets/audio/human/tahiyyat_s1.mp3',
      'assets/audio/human/tahiyyat_s2.mp3',
      'assets/audio/human/tahiyyat_s3.mp3',
      'assets/audio/human/tahiyyat_s4.mp3',
      'assets/audio/human/tahiyyat_awal_s1.mp3',
      'assets/audio/human/tahiyyat_awal_s2.mp3',
      'assets/audio/human/tahiyyat_awal_s3.mp3',
      'assets/audio/human/tahiyyat_awal_s4.mp3',
      'assets/audio/human/tahiyyat_awal_s5.mp3',
      'assets/audio/human/shalawat_1.mp3',
      'assets/audio/human/shalawat_2.mp3',
      'assets/audio/human/doa_dhuha_1.mp3',
      'assets/audio/human/jenazah_3_p_s1.mp3',
      'assets/audio/human/jenazah_4_p.mp3',
    ]) {
      final f = File(voFile);
      expect(f.existsSync(), isTrue, reason: 'Missing audio clip: $voFile');
      if (voFile.contains('tahiyyat_') ||
          voFile.contains('shalawat_') ||
          voFile.contains('itidal_')) {
        expect(
          f.lengthSync(),
          greaterThan(20000),
          reason: 'Re-mastered audio clip unexpectedly small: $voFile',
        );
      }
    }
  });

  testWidgets(
      'Wave 9: Animated HD launch splash & customizable 3D Tasbih beads work cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({'onboarding_done': true});
    final controller = AppSettingsController();
    await controller.init();
    expect(controller.tasbihBeadStyle, equals('zamrud'));
    await controller.setTasbihBeadStyle('kokka');
    expect(controller.tasbihBeadStyle, equals('kokka'));
    expect(kTasbihBeadStyles.length, equals(6));

    bool completed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: SajdaLaunchSplash(
          settings: controller,
          onCompleted: () => completed = true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('SAJDA'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2250));
    await tester.pump(const Duration(milliseconds: 200));
    expect(completed, isTrue);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DzikirScreen(
            settings: controller,
            palette: controller.palette,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Dzikir & Tasbih 3D'), findsOneWidget);
    expect(find.text('Model Bola Dzikir 3D'), findsOneWidget);
    expect(find.text('Kayu Kokka'), findsOneWidget);
  });
}
