import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/services/haptic_and_reminder_service.dart';
import '../../core/services/prayer_time_service.dart';
import '../../core/services/quran_offline_repository.dart';
import '../../core/theme/app_settings_controller.dart';
import '../../core/theme/sacred_glass_theme.dart';
import '../../core/utils/hijri_date.dart';
import '../../core/widgets/liquid_glass_widgets.dart';
import '../../core/widgets/sacred_icons.dart';
import '../../data/daily_quotes_data.dart';
import '../../data/models/islamic_content_models.dart';
import '../surah/surah_doa_screen.dart';

class HomeScreen extends StatefulWidget {
  final AppSettingsController settings;
  final SacredGlassPalette palette;
  final bool isVisible;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onOpenSettings;

  const HomeScreen({
    super.key,
    required this.settings,
    required this.palette,
    this.isVisible = true,
    required this.onNavigateTab,
    required this.onOpenSettings,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _clockTimer;
  final ValueNotifier<DateTime> _clockNotifier = ValueNotifier<DateTime>(
    DateTime.now(),
  );
  DateTime _lastStructuralTick = DateTime.now();
  String? _lastActivePrayerKey;

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !widget.isVisible) return;
      final now = DateTime.now();
      _clockNotifier.value = now;
      // Hanya rebuild penuh jika hari berganti, jam sapaan berubah, atau waktu sholat berganti
      final sched = widget.settings.todaySchedule;
      final curActiveKey = sched.activePrayerAt(now)?.key;
      if (now.day != _lastStructuralTick.day ||
          now.hour != _lastStructuralTick.hour ||
          curActiveKey != _lastActivePrayerKey) {
        _lastStructuralTick = now;
        _lastActivePrayerKey = curActiveKey;
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _clockNotifier.dispose();
    super.dispose();
  }

  String _greetingForHour(int hour) {
    if (hour < 11) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  void _openCitySelector() {
    final p = widget.palette;
    final s = widget.settings;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          maxChildSize: 0.90,
          minChildSize: 0.45,
          builder: (_, scrollCtrl) {
            return LiquidGlassCard(
              palette: p,
              blurSigma: s.glassBlur,
              opacity: 0.92,
              borderRadius: 28,
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        color: p.inkSecondary.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Pelacakan Wilayah (Mazhab Syafi\'i)',
                          style: p.uiStyle(fontSize: 15.5, weight: FontWeight.w700),
                        ),
                      ),
                      LiquidGlassPillButton(
                        label: s.isDetectingLocation ? 'Mencari...' : 'Deteksi GPS',
                        sacredIcon: SacredIconType.qiblaPin,
                        palette: p,
                        selected: true,
                        onTap: () async {
                          final ok = await s.detectGpsLocation();
                          if (ctx.mounted && ok) Navigator.pop(ctx);
                        },
                      ),
                    ],
                  ),
                  if (s.locationError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      s.locationError!,
                      style: p.uiStyle(fontSize: 12, color: p.warning),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollCtrl,
                      itemCount: kIndonesianCities.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 1,
                        color: p.inkSecondary.withValues(alpha: 0.14),
                      ),
                      itemBuilder: (_, idx) {
                        final city = kIndonesianCities[idx];
                        final selected = s.regionName == city.displayLabel;
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                          title: Text(
                            city.name,
                            style: p.uiStyle(
                              fontSize: 14,
                              weight: selected ? FontWeight.w700 : FontWeight.w600,
                              color: selected ? p.accent : p.inkPrimary,
                            ),
                          ),
                          subtitle: Text(
                            '${city.province} • ${city.timezoneLabel}',
                            style: p.uiStyle(fontSize: 12, color: p.inkSecondary),
                          ),
                          trailing: Icon(
                            selected
                                ? Icons.check_circle_rounded
                                : Icons.chevron_right_rounded,
                            color: selected ? p.accent : p.inkSecondary,
                          ),
                          onTap: () async {
                            await s.selectManualCity(city);
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = widget.settings;
    final now = _clockNotifier.value;
    final schedule = s.todaySchedule;
    final activePrayer = schedule.activePrayerAt(now);
    final nextPrayer = schedule.nextPrayerAt(now);
    _lastActivePrayerKey = activePrayer?.key;
    final hijri = HijriDateInfo.fromGregorian(now);
    final dailyQuote = DailyWisdomQuote.forDate(now);

    final heroTarget = activePrayer ?? nextPrayer;

    final shortMonth =
        HijriDateInfo.indonesianMonths[(now.month - 1).clamp(0, 11)].substring(0, 3);
    final shortDay = HijriDateInfo.indonesianDays[(now.weekday - 1).clamp(0, 6)];
    final compactDate = '$shortDay, ${now.day} $shortMonth ${now.year} • ${hijri.formatted}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 108),
      children: [
        // 1. Header Editorial Bersih (Brand Sajda + Sapaan + Tanggal 1 Baris + Aksi)
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => widget.onNavigateTab(3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SacredIcon(
                          SacredIconType.kaabah,
                          size: 13,
                          color: p.iconPrimary,
                          fillAccent: p.iconSecondary,
                          filled: true,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'SAJDA',
                          style: p.uiStyle(
                            fontSize: 10.5,
                            weight: FontWeight.w800,
                            letterSpacing: 1.5,
                            color: p.iconPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${_greetingForHour(now.hour)}, ${s.displayName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: p.uiStyle(fontSize: 21, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      compactDate,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: p.uiStyle(
                        fontSize: 11.5,
                        weight: FontWeight.w600,
                        color: p.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            LiquidGlassIconButton(
              palette: p,
              blurSigma: s.glassBlur,
              onTap: () => s.toggleLightDarkQuick(),
              child: SacredIcon(
                s.isDarkActive ? SacredIconType.sunDay : SacredIconType.moonNight,
                size: 21,
                color: p.iconSecondary,
                filled: true,
              ),
            ),
            const SizedBox(width: 8),
            LiquidGlassIconButton(
              palette: p,
              blurSigma: s.glassBlur,
              onTap: widget.onOpenSettings,
              child: SacredIcon(
                SacredIconType.sliders,
                size: 21,
                color: p.iconPrimary,
                filled: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Bar Lokasi Ringkas & Utuh (Tanpa Terpotong)
        LiquidGlassCard(
          palette: p,
          blurSigma: s.glassBlur,
          opacity: s.glassOpacity,
          borderRadius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          onTap: _openCitySelector,
          child: Row(
            children: [
              SacredIcon(SacredIconType.qiblaPin, size: 16, color: p.iconPrimary),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  s.regionName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: p.uiStyle(fontSize: 12.6, weight: FontWeight.w600),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: p.iconPrimary.withValues(alpha: p.isDark ? 0.16 : 0.10),
                ),
                child: Text(
                  'Syafi\'i',
                  style: p.uiStyle(
                    fontSize: 10.2,
                    weight: FontWeight.w700,
                    color: p.iconPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, size: 17, color: p.inkSecondary),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 2. Hero Card Waktu Sholat & Hitung Mundur Terpadu (Bersih, Tanpa Kotak Bertumpuk)
        LiquidGlassCard(
          palette: p,
          blurSigma: s.glassBlur,
          opacity: (s.glassOpacity + 0.08).clamp(0.56, 0.84),
          borderRadius: 26,
          elevated: true,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Baris Atas: Medali Langit Matahari/Bulan + Nama Sholat + Kaligrafi Arab
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  PrayerTimeCelestialIcon(
                    prayerKey: heroTarget.key,
                    size: 46,
                    borderRadius: 14,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activePrayer != null
                              ? 'WAKTU SHOLAT AKTIF'
                              : 'MENUJU WAKTU SHOLAT',
                          style: p.uiStyle(
                            fontSize: 10,
                            weight: FontWeight.w800,
                            letterSpacing: 0.9,
                            color: p.iconPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Sholat ${heroTarget.name}',
                          style: p.uiStyle(fontSize: 21, weight: FontWeight.w800),
                        ),
                        Text(
                          'Masuk ${PrayerTimeService.formatTime(heroTarget.startTime)} • Batas ${PrayerTimeService.formatTime(heroTarget.endTime)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: p.uiStyle(
                            fontSize: 11.6,
                            weight: FontWeight.w500,
                            color: p.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      heroTarget.arabicName,
                      style: p.arabicStyle(
                        fontSize: 22,
                        color: p.iconSecondary,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Bagian Tengah: Hitung Mundur Terisolasi (Update tiap detik TANPA rebuild halaman)
              ValueListenableBuilder<DateTime>(
                valueListenable: _clockNotifier,
                builder: (context, tickNow, _) {
                  final liveRemaining = activePrayer != null
                      ? activePrayer.endTime.difference(tickNow)
                      : nextPrayer.startTime.difference(tickNow);
                  final liveNextCountdown =
                      nextPrayer.startTime.difference(tickNow);
                  double liveProgress = 0.14;
                  if (activePrayer != null) {
                    final totalSec = activePrayer.endTime
                        .difference(activePrayer.startTime)
                        .inSeconds;
                    final elapsedSec =
                        tickNow.difference(activePrayer.startTime).inSeconds;
                    if (totalSec > 0) {
                      liveProgress = (elapsedSec / totalSec).clamp(0.0, 1.0);
                    }
                  }
                  final displayDuration =
                      activePrayer != null ? liveRemaining : liveNextCountdown;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  activePrayer != null
                                      ? 'Sisa waktu ${activePrayer.name}'
                                      : 'Hitung mundur sholat',
                                  style: p.uiStyle(
                                    fontSize: 11.4,
                                    weight: FontWeight.w600,
                                    color: p.inkSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  PrayerTimeService.formatHumanEstimate(
                                    displayDuration,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: p.uiStyle(
                                    fontSize: 14,
                                    weight: FontWeight.w700,
                                    color: p.inkPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            PrayerTimeService.formatCountdown(displayDuration),
                            style: p.uiStyle(
                              fontSize: 28,
                              weight: FontWeight.w800,
                              color: p.iconSecondary,
                              letterSpacing: 0.5,
                            ).copyWith(
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: liveProgress,
                          minHeight: 5,
                          backgroundColor: p.inkSecondary.withValues(alpha: 0.18),
                          valueColor: AlwaysStoppedAnimation<Color>(p.iconPrimary),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Berikutnya: ${nextPrayer.name} • ${PrayerTimeService.formatTime(nextPrayer.startTime)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: p.uiStyle(
                        fontSize: 12.2,
                        weight: FontWeight.w700,
                        color: p.inkPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      heroTarget.endTimeLabel.replaceFirst('Batas Akhir: ', ''),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: p.uiStyle(
                        fontSize: 11,
                        weight: FontWeight.w600,
                        color: p.inkSecondary,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 13),
              Divider(
                height: 1,
                thickness: 0.6,
                color: p.inkSecondary.withValues(alpha: 0.18),
              ),
              const SizedBox(height: 11),

              // Strip Matahari Terbit, Terbenam & 1/3 Malam (Tipografi Bersih Tanpa 3 Kotak Gelap)
              Row(
                children: [
                  Expanded(
                    child: _sunBadge(
                      p,
                      icon: SacredIconType.sunrise,
                      label: 'Terbit',
                      value: PrayerTimeService.formatTime(schedule.sunrise),
                    ),
                  ),
                  Container(
                    width: 0.6,
                    height: 26,
                    color: p.inkSecondary.withValues(alpha: 0.18),
                  ),
                  Expanded(
                    child: _sunBadge(
                      p,
                      icon: SacredIconType.sunset,
                      label: 'Terbenam',
                      value: PrayerTimeService.formatTime(schedule.sunset),
                    ),
                  ),
                  Container(
                    width: 0.6,
                    height: 26,
                    color: p.inkSecondary.withValues(alpha: 0.18),
                  ),
                  Expanded(
                    child: _sunBadge(
                      p,
                      icon: SacredIconType.moonNight,
                      label: '1/3 Malam',
                      value: PrayerTimeService.formatTime(schedule.lastThirdOfNight),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3. Petikan Ayat & Kata Mutiara Harian (Editorial Bersih)
        LiquidGlassCard(
          palette: p,
          blurSigma: s.glassBlur,
          opacity: s.glassOpacity,
          borderRadius: 22,
          useBackdropBlur: false,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SacredIcon(
                    SacredIconType.khatamStar,
                    size: 15,
                    color: p.iconSecondary,
                    filled: true,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      dailyQuote.tag,
                      style: p.uiStyle(
                        fontSize: 10.2,
                        weight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: p.iconSecondary,
                      ),
                    ),
                  ),
                  Text(
                    dailyQuote.source,
                    style: p.uiStyle(
                      fontSize: 11,
                      weight: FontWeight.w600,
                      color: p.iconPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Text(
                '“${dailyQuote.quote}”',
                style: p.uiStyle(
                  fontSize: 14.5,
                  weight: FontWeight.w700,
                  height: 1.48,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.only(left: 11),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: p.iconPrimary.withValues(alpha: 0.55),
                      width: 2.2,
                    ),
                  ),
                ),
                child: Text(
                  dailyQuote.reflection,
                  style: p.uiStyle(
                    fontSize: 12,
                    color: p.inkSecondary,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3b. Kartu Progress Bacaan Al-Qur'an 30 Juz
        LiquidGlassCard(
          palette: p,
          blurSigma: s.glassBlur,
          opacity: s.glassOpacity,
          borderRadius: 22,
          useBackdropBlur: false,
          padding: const EdgeInsets.all(15),
          onTap: () async {
            final surahs = await QuranOfflineRepository.instance.loadAllSurahs();
            if (!context.mounted) return;
            final target =
                QuranOfflineRepository.instance.getSurah(s.lastReadSurah) ??
                    (surahs.isNotEmpty ? surahs.first : null);
            if (target == null) {
              widget.onNavigateTab(2);
              return;
            }
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => QuranSurahReaderScreen(
                  surah: target,
                  settings: s,
                  initialAyah: s.lastReadAyah,
                ),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      color: p.gold.withValues(alpha: p.isDark ? 0.22 : 0.14),
                    ),
                    child: SacredIcon(
                      SacredIconType.mushaf,
                      size: 19,
                      color: p.gold,
                      filled: true,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.hasSavedQuranProgress
                              ? 'PROGRESS BACAAN AL-QUR\'AN'
                              : 'AL-QUR\'AN 30 JUZ LENGKAP',
                          style: p.uiStyle(
                            fontSize: 10,
                            weight: FontWeight.w800,
                            letterSpacing: 0.9,
                            color: p.gold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'QS. ${s.lastReadSurahName} • Ayat ${s.lastReadAyah} (Juz ${s.lastReadJuz})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: p.uiStyle(fontSize: 14.5, weight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    s.hasSavedQuranProgress ? 'Lanjut' : 'Baca',
                    style: p.uiStyle(
                      fontSize: 12,
                      weight: FontWeight.w700,
                      color: p.accent,
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 18, color: p.accent),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: s.khatamProgressRatio.clamp(0.01, 1.0),
                  minHeight: 6,
                  backgroundColor: p.inkSecondary.withValues(alpha: 0.16),
                  valueColor: AlwaysStoppedAnimation<Color>(p.gold),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Ayat ${s.lastReadGlobalAyah} / 6.236',
                    style: p.uiStyle(fontSize: 11, color: p.inkSecondary),
                  ),
                  Text(
                    '${(s.khatamProgressRatio * 100).toStringAsFixed(1)}% Khatam',
                    style: p.uiStyle(
                      fontSize: 11,
                      weight: FontWeight.w700,
                      color: p.gold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 4. Kartu Check-in Sholat 5 Waktu & Sistem Poin Istiqomah
        LiquidGlassCard(
          palette: p,
          blurSigma: s.glassBlur,
          opacity: s.glassOpacity,
          borderRadius: 26,
          useBackdropBlur: false,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Check-in Sholat 5 Waktu',
                          style: p.uiStyle(fontSize: 16, weight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${s.todayCheckinCount}/5 Waktu hari ini • +20 poin/sholat, +50 bonus lengkap',
                          style: p.uiStyle(fontSize: 11.5, color: p.inkSecondary),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        colors: [
                          p.gold.withValues(alpha: 0.26),
                          p.accent.withValues(alpha: 0.20),
                        ],
                      ),
                      border: Border.all(color: p.gold.withValues(alpha: 0.45)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${s.totalPoints} Poin',
                          style: p.uiStyle(
                            fontSize: 13.5,
                            weight: FontWeight.w800,
                            color: p.gold,
                          ),
                        ),
                        Text(
                          'Streak ${s.currentStreakDays} hr',
                          style: p.uiStyle(fontSize: 10, color: p.inkSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...schedule.prayers.map((prayer) {
                final done = s.isPrayerCheckedInToday(prayer.key);
                final isNow = activePrayer?.key == prayer.key;
                final adzanOn = s.isAdzanEnabledFor(prayer.key);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GestureDetector(
                    onTap: () async {
                      await HapticAndReminderService.instance
                          .triggerTasbihTick(s.hapticLevel);
                      final added = await s.togglePrayerCheckIn(prayer.key);
                      if (added && s.todayCheckinCount == 5) {
                        await HapticAndReminderService.instance
                            .triggerTasbihMilestone(s.hapticLevel);
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: done
                            ? p.success.withValues(alpha: p.isDark ? 0.22 : 0.12)
                            : isNow
                                ? p.accent.withValues(alpha: p.isDark ? 0.20 : 0.09)
                                : p.glassTint.withValues(
                                    alpha: p.isDark ? 0.34 : 0.56,
                                  ),
                        border: Border.all(
                          color: done
                              ? p.success.withValues(alpha: 0.55)
                              : isNow
                                  ? p.gold.withValues(alpha: 0.65)
                                  : p.rimBright.withValues(
                                      alpha: p.isDark ? 0.16 : 0.78,
                                    ),
                        ),
                      ),
                      child: Row(
                        children: [
                          PrayerTimeCelestialIcon(
                            prayerKey: prayer.key,
                            size: 32,
                            borderRadius: 10,
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      prayer.name,
                                      style: p.uiStyle(
                                        fontSize: 14,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                    if (isNow) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(6),
                                          color: p.iconPrimary.withValues(alpha: 0.22),
                                        ),
                                        child: Text(
                                          'SEKARANG',
                                          style: p.uiStyle(
                                            fontSize: 9,
                                            weight: FontWeight.w800,
                                            color: p.iconPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                Text(
                                  '${PrayerTimeService.formatTime(prayer.startTime)} – ${PrayerTimeService.formatTime(prayer.endTime)}',
                                  style: p.uiStyle(
                                    fontSize: 11.4,
                                    color: p.inkSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (adzanOn)
                            Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: SacredIcon(
                                SacredIconType.adzanWave,
                                size: 15,
                                color: p.iconSecondary.withValues(alpha: 0.78),
                              ),
                            ),
                          SacredIcon(
                            SacredIconType.checkCircle,
                            size: 22,
                            color: done
                                ? p.success
                                : p.inkSecondary.withValues(alpha: 0.45),
                            filled: done,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: s.last7DaysCheckins.map((entry) {
                  final dayLabel = HijriDateInfo
                      .indonesianDays[(entry.key.weekday - 1).clamp(0, 6)]
                      .substring(0, 3);
                  final ratio = (entry.value / 5).clamp(0.0, 1.0);
                  final isPerfect = entry.value >= 5;
                  return Column(
                    children: [
                      Container(
                        width: 28,
                        height: 44,
                        alignment: Alignment.bottomCenter,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: p.inkSecondary.withValues(alpha: 0.12),
                        ),
                        child: FractionallySizedBox(
                          heightFactor: ratio == 0 ? 0.10 : ratio,
                          widthFactor: 1,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(7),
                              color: isPerfect
                                  ? p.gold
                                  : ratio > 0
                                      ? p.accent
                                      : p.inkSecondary.withValues(alpha: 0.25),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dayLabel,
                        style: p.uiStyle(fontSize: 10.5, color: p.inkSecondary),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 5. Pintasan Cepat
        Row(
          children: [
            Expanded(
              child: _quickCard(
                p,
                s,
                icon: SacredIconType.kaabah,
                title: 'Belajar Sholat',
                subtitle: '5 Waktu, Sunnah & Jenazah',
                onTap: () => widget.onNavigateTab(1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _quickCard(
                p,
                s,
                icon: SacredIconType.hilalCalendar,
                title: 'Kalender Islam',
                subtitle: 'Hijriyah Live & Hari Besar',
                onTap: () => widget.onNavigateTab(3),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _sunBadge(
    SacredGlassPalette p, {
    required SacredIconType icon,
    required String label,
    required String value,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SacredIcon(
              icon,
              size: 13,
              color: p.iconSecondary,
              filled: true,
            ),
            const SizedBox(width: 4),
            Text(
              value,
              style: p.uiStyle(fontSize: 13, weight: FontWeight.w800).copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: p.uiStyle(fontSize: 10, color: p.inkSecondary),
        ),
      ],
    );
  }

  Widget _quickCard(
    SacredGlassPalette p,
    AppSettingsController s, {
    required SacredIconType icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return LiquidGlassCard(
      palette: p,
      blurSigma: s.glassBlur,
      opacity: s.glassOpacity,
      borderRadius: 22,
      useBackdropBlur: false,
      padding: const EdgeInsets.all(15),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: p.iconBadgeBg,
            ),
            child: SacredIcon(
              icon,
              size: 20,
              color: p.iconPrimary,
              fillAccent: p.iconSecondary,
              filled: true,
            ),
          ),
          const SizedBox(height: 10),
          Text(title, style: p.uiStyle(fontSize: 14, weight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: p.uiStyle(fontSize: 11.5, color: p.inkSecondary),
          ),
        ],
      ),
    );
  }
}
