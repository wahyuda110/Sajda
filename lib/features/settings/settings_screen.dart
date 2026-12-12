import 'package:flutter/material.dart';

import '../../core/services/haptic_and_reminder_service.dart';
import '../../core/services/offline_resource_service.dart';
import '../../core/services/prayer_time_service.dart';
import '../../core/services/quran_doa_api_service.dart';
import '../../core/theme/app_settings_controller.dart';
import '../../core/theme/sacred_glass_theme.dart';
import '../../core/widgets/liquid_glass_widgets.dart';
import '../../core/widgets/sacred_icons.dart';

/// Menu Setelan Terpadu:
/// - Profil Nama Panggilan
/// - Unduh Data & Audio Asli Offline (Murottal Juz 'Amma, Surah Populer, Juz 1–30, Doa Hisnul Muslim, Kalender 1 Tahun)
/// - Pengingat Waktu Sholat dengan Adzan + Tombol "Matikan Adzan Saat Ini"
/// - Mode Tampilan Bacaan & Pilihan Qari Asli
/// - 16 Tema Lukisan Klasik Islami, Foto Haramain & Arsitektur 3D Masjid + Kustomisasi Liquid Glass
class SettingsScreen extends StatefulWidget {
  final AppSettingsController settings;

  const SettingsScreen({
    super.key,
    required this.settings,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _nameController;
  String _themeFilter = 'Semua'; // Semua | Ilustrasi Haramain | Lukisan Klasik | Seni Arsitektur
  int _selectedDownloadJuz = 30;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.settings.userName);
    OfflineResourceService.instance.init();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  static const Map<String, String> _prayerNames = {
    'subuh': 'Adzan Subuh',
    'dzuhur': 'Adzan Dzuhur',
    'ashar': 'Adzan Ashar',
    'maghrib': 'Adzan Maghrib',
    'isya': 'Adzan Isya',
  };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.settings,
        OfflineResourceService.instance,
      ]),
      builder: (context, _) {
        final s = widget.settings;
        final p = s.palette;
        final off = OfflineResourceService.instance;
        final activeOrNext = s.todaySchedule.activePrayerAt(DateTime.now()) ??
            s.todaySchedule.nextPrayerAt(DateTime.now());

        final filteredThemes = kIslamicThemeCatalog.where((meta) {
          if (_themeFilter == 'Semua') return true;
          return meta.categoryBadge == _themeFilter;
        }).toList();

        return SacredLiquidBackground(
          palette: p,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(title: const Text('Setelan, Offline & Tema')),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
              children: [
                // 1. Profil Nama Panggilan
                LiquidGlassCard(
                  palette: p,
                  blurSigma: s.glassBlur,
                  opacity: s.glassOpacity,
                  borderRadius: 24,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle(p, SacredIconType.mihrab, 'Profil Pengguna'),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _nameController,
                              style: p.uiStyle(fontSize: 14.5, weight: FontWeight.w600),
                              decoration: InputDecoration(
                                labelText: 'Nama Panggilan',
                                labelStyle:
                                    p.uiStyle(fontSize: 12.5, color: p.inkSecondary),
                                filled: true,
                                fillColor: p.glassTint
                                    .withValues(alpha: p.isDark ? 0.42 : 0.72),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: p.accent.withValues(alpha: 0.3),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          LiquidGlassPillButton(
                            label: 'Simpan',
                            palette: p,
                            selected: true,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            onTap: () async {
                              await s.updateUserName(_nameController.text);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Nama panggilan disimpan: "${s.displayName}"',
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 2. UNDUH DATA & AUDIO ASLI OFFLINE (100% Tanpa Internet)
                _buildOfflineDownloadCard(p, s, off),
                const SizedBox(height: 14),

                // 3. Pengingat Waktu Sholat dengan Suara Adzan + Tombol Matikan Saat Ini
                LiquidGlassCard(
                  palette: p,
                  blurSigma: s.glassBlur,
                  opacity: s.glassOpacity,
                  borderRadius: 24,
                  padding: const EdgeInsets.all(16),
                  accentBorderColor: p.gold.withValues(alpha: 0.7),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle(
                        p,
                        SacredIconType.adzanWave,
                        'Pengingat Sholat & Suara Adzan',
                      ),
                      const SizedBox(height: 6),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Aktifkan Pengingat Adzan Otomatis',
                          style: p.uiStyle(fontSize: 13.5, weight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          'Memutar Adzan saat masuk waktu sholat. Pemberitahuan menyediakan tombol "Matikan Adzan Saat Ini".',
                          style: p.uiStyle(fontSize: 11.5, color: p.inkSecondary),
                        ),
                        value: s.adzanMasterEnabled,
                        onChanged: (v) => s.setAdzanMasterEnabled(v),
                      ),
                      if (s.adzanMasterEnabled) ...[
                        const Divider(height: 16),
                        Text(
                          'Pilihan Suara Adzan (Ketuk ▶ untuk Preview)',
                          style: p.uiStyle(
                            fontSize: 12.2,
                            weight: FontWeight.w700,
                            color: p.iconPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ValueListenableBuilder<String?>(
                          valueListenable: HapticAndReminderService
                              .instance.playingAdzanIdNotifier,
                          builder: (context, playingId, _) {
                            return Column(
                              children: kAdzanVoiceCatalog.map((voice) {
                                final isSelected = s.selectedAdzanId == voice.id;
                                final isPlaying = playingId == voice.id;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 7),
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => s.setSelectedAdzanId(voice.id),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        color: isSelected
                                            ? p.iconPrimary.withValues(
                                                alpha: p.isDark ? 0.18 : 0.11,
                                              )
                                            : (p.isDark
                                                ? Colors.white
                                                    .withValues(alpha: 0.05)
                                                : Colors.black
                                                    .withValues(alpha: 0.035)),
                                        border: Border.all(
                                          color: isSelected
                                              ? p.iconPrimary
                                                  .withValues(alpha: 0.55)
                                              : p.rimSide,
                                          width: isSelected ? 1.1 : 0.75,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            isSelected
                                                ? Icons.check_circle_rounded
                                                : Icons.radio_button_unchecked_rounded,
                                            size: 19,
                                            color: isSelected
                                                ? p.iconPrimary
                                                : p.inkSecondary
                                                    .withValues(alpha: 0.55),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  voice.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: p.uiStyle(
                                                    fontSize: 13,
                                                    weight: isSelected
                                                        ? FontWeight.w800
                                                        : FontWeight.w600,
                                                  ),
                                                ),
                                                Text(
                                                  '${voice.muadzin} • ${voice.origin}',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: p.uiStyle(
                                                    fontSize: 11,
                                                    color: p.inkSecondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () {
                                              s.setSelectedAdzanId(voice.id);
                                              HapticAndReminderService.instance
                                                  .togglePreviewAdzan(voice.id);
                                            },
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                                color: isPlaying
                                                    ? p.iconSecondary
                                                    : p.iconPrimary.withValues(
                                                        alpha: p.isDark
                                                            ? 0.22
                                                            : 0.14,
                                                      ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    isPlaying
                                                        ? Icons.stop_rounded
                                                        : Icons
                                                            .play_arrow_rounded,
                                                    size: 15,
                                                    color: isPlaying
                                                        ? (p.isDark
                                                            ? const Color(
                                                                0xFF0A0E14)
                                                            : Colors.white)
                                                        : p.iconPrimary,
                                                  ),
                                                  const SizedBox(width: 3),
                                                  Text(
                                                    isPlaying
                                                        ? 'Stop'
                                                        : 'Preview',
                                                    style: p.uiStyle(
                                                      fontSize: 11,
                                                      weight: FontWeight.w700,
                                                      color: isPlaying
                                                          ? (p.isDark
                                                              ? const Color(
                                                                  0xFF0A0E14)
                                                              : Colors.white)
                                                          : p.iconPrimary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                        const Divider(height: 16),
                        ..._prayerNames.entries.map((entry) {
                          final enabled = s.adzanPerPrayer[entry.key] ?? true;
                          return SwitchListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              entry.value,
                              style: p.uiStyle(fontSize: 13, weight: FontWeight.w600),
                            ),
                            value: enabled,
                            onChanged: (v) =>
                                s.setAdzanEnabledForPrayer(entry.key, v),
                          );
                        }),
                        const SizedBox(height: 8),
                        ValueListenableBuilder<bool>(
                          valueListenable: HapticAndReminderService
                              .instance.isAdzanPlayingNotifier,
                          builder: (context, isPlaying, _) {
                            return Row(
                              children: [
                                Expanded(
                                  child: LiquidGlassPillButton(
                                    label: isPlaying
                                        ? 'Adzan Berbunyi...'
                                        : 'Uji Notifikasi & Adzan',
                                    sacredIcon: SacredIconType.adzanWave,
                                    palette: p,
                                    selected: true,
                                    onTap: () {
                                      HapticAndReminderService.instance
                                          .triggerAdzanPreviewNotification(
                                        userName: s.displayName,
                                        prayerName: activeOrNext.name,
                                        regionName: s.regionName,
                                        endTimeFormatted:
                                            PrayerTimeService.formatTime(
                                          activeOrNext.endTime,
                                        ),
                                        adzanId: s.selectedAdzanId,
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                LiquidGlassPillButton(
                                  label: 'Hentikan',
                                  palette: p,
                                  onTap: () => HapticAndReminderService.instance
                                      .stopCurrentAdzan(),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 4. Mode Tampilan Bacaan Sholat & Al-Qur'an + Pilihan Qari Asli
                LiquidGlassCard(
                  palette: p,
                  blurSigma: s.glassBlur,
                  opacity: s.glassOpacity,
                  borderRadius: 24,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle(
                        p,
                        SacredIconType.mushaf,
                        'Tampilan Bacaan & Suara Qari Asli',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Format Teks di Layar Sholat & Al-Qur\'an',
                        style: p.uiStyle(
                          fontSize: 12.2,
                          weight: FontWeight.w600,
                          color: p.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _readModeChip('Arab Saja', ReadingDisplayMode.arabicOnly, p, s),
                          _readModeChip('Latin Saja', ReadingDisplayMode.latinOnly, p, s),
                          _readModeChip('Arab + Latin', ReadingDisplayMode.arabicAndLatin, p, s),
                          _readModeChip('Arab + Latin + Arti', ReadingDisplayMode.all, p, s),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Pilihan Qari Al-Qur\'an (Suara Asli Studio)',
                        style: p.uiStyle(
                          fontSize: 12.2,
                          weight: FontWeight.w600,
                          color: p.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: QuranDoaApiService.qariNames.entries.map((e) {
                          return LiquidGlassPillButton(
                            label: e.value.replaceFirst('Syaikh ', ''),
                            palette: p,
                            selected: s.selectedQariCode == e.key,
                            onTap: () => s.setSelectedQari(e.key),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      _sliderRow(
                        p,
                        label: 'Ukuran Huruf Arab',
                        valueText: '${s.arabicFontSize.round()} pt',
                        value: s.arabicFontSize,
                        min: 24,
                        max: 44,
                        onChanged: (v) => s.setArabicFontSize(v),
                      ),
                      _sliderRow(
                        p,
                        label: 'Ukuran Huruf Latin & Arti',
                        valueText: '${s.latinFontSize.round()} pt',
                        value: s.latinFontSize,
                        min: 13,
                        max: 20,
                        onChanged: (v) => s.setLatinFontSize(v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 5. 13 Tema Ilustrasi Islami HD (Gelap & Terang)
                LiquidGlassCard(
                  palette: p,
                  blurSigma: s.glassBlur,
                  opacity: s.glassOpacity,
                  borderRadius: 24,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle(
                        p,
                        SacredIconType.kaabah,
                        '13 Tema Ilustrasi Islami HD',
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Koleksi ilustrasi Islami modern resolusi tinggi dengan nuansa Liquid Glass iOS 26. Warna aksen & ikon otomatis menyelaraskan diri.',
                        style: p.uiStyle(fontSize: 11.5, color: p.inkSecondary),
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final cat in [
                              'Semua',
                              'Ka\'bah & Haramain',
                              'Malam & Hilal',
                              'Senja & Fajar',
                            ]) ...[
                              LiquidGlassPillButton(
                                label: cat == 'Semua' ? 'Semua (13)' : cat,
                                palette: p,
                                selected: _themeFilter == cat,
                                onTap: () => setState(() => _themeFilter = cat),
                              ),
                              const SizedBox(width: 6),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...filteredThemes.map((meta) {
                        final selected = s.themePreset == meta.preset;
                        return GestureDetector(
                          onTap: () => s.setThemePreset(meta.preset),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.only(bottom: 9),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              color: selected
                                  ? p.accent.withValues(
                                      alpha: p.isDark ? 0.24 : 0.14,
                                    )
                                  : p.glassTint.withValues(
                                      alpha: p.isDark ? 0.34 : 0.62,
                                    ),
                              border: Border.all(
                                color: selected
                                    ? p.gold
                                    : p.rimBright.withValues(
                                        alpha: p.isDark ? 0.18 : 0.8,
                                      ),
                                width: selected ? 1.6 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                // Preview gambar asli tema (Lukisan / Foto Haramain / Arsitektur 3D)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.asset(
                                    meta.assetPath,
                                    width: 52,
                                    height: 52,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 11),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              meta.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: p.uiStyle(
                                                fontSize: 13.5,
                                                weight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(999),
                                              color: p.gold.withValues(alpha: 0.18),
                                            ),
                                            child: Text(
                                              meta.categoryBadge,
                                              style: p.uiStyle(
                                                fontSize: 9,
                                                weight: FontWeight.w700,
                                                color: p.gold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        meta.subtitle,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: p.uiStyle(
                                          fontSize: 11.1,
                                          color: p.inkSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (selected) ...[
                                  const SizedBox(width: 6),
                                  SacredIcon(
                                    SacredIconType.checkCircle,
                                    size: 20,
                                    color: p.gold,
                                    filled: true,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 10),
                      _sliderRow(
                        p,
                        label: 'Intensitas Blur Liquid Glass',
                        valueText: '${s.glassBlur.round()} px',
                        value: s.glassBlur,
                        min: 12,
                        max: 36,
                        onChanged: (v) => s.setGlassBlur(v),
                      ),
                      _sliderRow(
                        p,
                        label: 'Transparansi Permukaan Kaca',
                        valueText: '${(s.glassOpacity * 100).round()}%',
                        value: s.glassOpacity,
                        min: 0.35,
                        max: 0.78,
                        onChanged: (v) => s.setGlassOpacity(v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOfflineDownloadCard(
    SacredGlassPalette p,
    AppSettingsController s,
    OfflineResourceService off,
  ) {
    final qariLabel =
        (QuranDoaApiService.qariNames[s.selectedQariCode] ?? 'Misyari Al-Afasi')
            .replaceFirst('Syaikh ', '');
    final juzAmmaDone = off.isJuzAmmaDownloaded(s.selectedQariCode);
    final popDone = off.isPopularSurahsDownloaded(s.selectedQariCode);
    final duaCount = off.countDownloadedDuas();
    final quranAyahCount = off.countDownloadedQuranAyahs(s.selectedQariCode);
    final allDone = off.isAllOfflineDownloaded(s.selectedQariCode);
    final hasPartial = quranAyahCount > 22 || duaCount > 0;

    return LiquidGlassCard(
      palette: p,
      blurSigma: s.glassBlur,
      opacity: s.glassOpacity,
      borderRadius: 24,
      padding: const EdgeInsets.all(16),
      accentBorderColor: p.iconPrimary.withValues(alpha: 0.72),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.download_for_offline_rounded,
                size: 21,
                color: p.iconSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Mode Offline & Unduh Semua',
                  style: p.uiStyle(fontSize: 15, weight: FontWeight.w800),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: p.iconSecondary.withValues(alpha: 0.18),
                ),
                child: Text(
                  '${off.totalDownloadedMb.toStringAsFixed(1)} MB',
                  style: p.uiStyle(
                    fontSize: 10.5,
                    weight: FontWeight.w800,
                    color: p.iconSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Unduh seluruh audio Qari asli 30 Juz (6.236 ayat), seluruh Doa Hisnul Muslim & Kalender Hijriyah 1 tahun sekaligus agar Sajda berjalan 100% offline.',
            style: p.uiStyle(fontSize: 11.6, color: p.inkSecondary, height: 1.45),
          ),
          const SizedBox(height: 10),

          // Status Paket Bawaan yang sudah 100% Offline
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: p.success.withValues(alpha: p.isDark ? 0.18 : 0.10),
              border: Border.all(color: p.success.withValues(alpha: 0.45)),
            ),
            child: Row(
              children: [
                SacredIcon(
                  SacredIconType.checkCircle,
                  size: 18,
                  color: p.success,
                  filled: true,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'Bawaan Offline Aktif: Suara Asli Sholat 5 Waktu, Wudhu, Jenazah, Al-Fatihah, 3 Qul, 18 Doa Inti, 13 Tema Ilustrasi HD & Teks Al-Qur\'an 30 Juz.',
                    style: p.uiStyle(
                      fontSize: 11.4,
                      weight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Tombol Utama: UNDUH SEMUA DATA OFFLINE (1 Ketukan)
          GestureDetector(
            onTap: off.isDownloading || allDone
                ? null
                : () async {
                    final duas = await QuranDoaApiService.fetchLiveDuas();
                    await off.downloadAllOfflineResources(
                      qariCode: s.selectedQariCode,
                      duas: duas,
                      calendarYear: DateTime.now().year,
                    );
                  },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: allDone
                      ? [p.success, p.success.withValues(alpha: 0.85)]
                      : [p.iconPrimary, p.iconSecondary],
                ),
                boxShadow: [
                  BoxShadow(
                    color: (allDone ? p.success : p.iconPrimary)
                        .withValues(alpha: 0.28),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    allDone
                        ? Icons.offline_pin_rounded
                        : Icons.cloud_download_rounded,
                    size: 20,
                    color: p.isDark ? const Color(0xFF06100D) : Colors.white,
                  ),
                  const SizedBox(width: 9),
                  Flexible(
                    child: Text(
                      allDone
                          ? 'Semua Data Offline Lengkap ✓'
                          : off.isDownloading
                              ? 'Sedang Mengunduh Semua Data...'
                              : hasPartial
                                  ? 'Lanjutkan Unduh Semua Data Offline'
                                  : 'Unduh Semua Data Offline (100%)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: p.uiStyle(
                        fontSize: 13.5,
                        weight: FontWeight.w800,
                        color: p.isDark ? const Color(0xFF06100D) : Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Tersimpan ($qariLabel): $quranAyahCount / 6.236 ayat Al-Qur\'an • $duaCount audio doa',
            style: p.uiStyle(
              fontSize: 11.2,
              weight: FontWeight.w600,
              color: p.inkSecondary,
            ),
          ),

          // Bar Progres Unduhan Aktif
          if (off.isDownloading) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: p.glassTint.withValues(alpha: p.isDark ? 0.55 : 0.78),
                border: Border.all(color: p.iconSecondary.withValues(alpha: 0.55)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          off.activeTaskLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: p.uiStyle(
                            fontSize: 12.2,
                            weight: FontWeight.w700,
                            color: p.iconSecondary,
                          ),
                        ),
                      ),
                      Text(
                        '${off.completedItems}/${off.totalItems} (${(off.progress * 100).toStringAsFixed(0)}%)',
                        style: p.uiStyle(
                          fontSize: 11.5,
                          weight: FontWeight.w800,
                          color: p.iconPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: off.progress,
                      minHeight: 7,
                      backgroundColor: p.inkSecondary.withValues(alpha: 0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(p.iconSecondary),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: LiquidGlassPillButton(
                      label: 'Jeda / Batalkan',
                      palette: p,
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                      onTap: () => off.cancelActiveDownload(),
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (off.lastStatusMessage != null && !off.isDownloading) ...[
            const SizedBox(height: 8),
            Text(
              off.lastStatusMessage!,
              style: p.uiStyle(
                fontSize: 11.5,
                weight: FontWeight.w600,
                color: p.iconPrimary,
              ),
            ),
          ],
          const SizedBox(height: 6),

          // Pilihan Unduh Sebagian (Opsional & Ringkas)
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(top: 6),
              iconColor: p.iconPrimary,
              collapsedIconColor: p.iconMuted,
              title: Text(
                'Unduh Paket Sebagian Saja (Opsional)',
                style: p.uiStyle(
                  fontSize: 12.2,
                  weight: FontWeight.w700,
                  color: p.inkSecondary,
                ),
              ),
              children: [
                _offlinePackRow(
                  p: p,
                  title: 'Murottal Juz \'Amma (37 Surah)',
                  subtitle: 'Qari: $qariLabel • 564 ayat suara asli',
                  isDone: juzAmmaDone,
                  disabled: off.isDownloading,
                  onTap: () => off.downloadJuzAmmaPack(s.selectedQariCode),
                ),
                _offlinePackRow(
                  p: p,
                  title: 'Surah Pilihan Populer (16 Surah)',
                  subtitle: 'Al-Kahfi, Yasin, Ar-Rahman, Al-Waqi\'ah, Al-Mulk, dll.',
                  isDone: popDone,
                  disabled: off.isDownloading,
                  onTap: () => off.downloadPopularSurahsPack(s.selectedQariCode),
                ),
                _offlinePackRow(
                  p: p,
                  title: 'Audio Doa Hisnul Muslim (Syaikh Asli)',
                  subtitle: duaCount > 0
                      ? '$duaCount file audio doa sudah tersimpan offline'
                      : '124 Doa harian bersuara Syaikh Hamad Al-Duraihim',
                  isDone: duaCount >= 80,
                  disabled: off.isDownloading,
                  onTap: () async {
                    final duas = await QuranDoaApiService.fetchLiveDuas();
                    await off.downloadDuasAudioPack(duas);
                  },
                ),
                _offlinePackRow(
                  p: p,
                  title: 'Kalender Hijriyah ${DateTime.now().year} (12 Bulan)',
                  subtitle: 'Simpan jadwal bulan Hijriyah & hari besar offline',
                  isDone: false,
                  disabled: off.isDownloading,
                  onTap: () => off.downloadOneYearCalendarCache(DateTime.now().year),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: p.glassTint.withValues(alpha: p.isDark ? 0.48 : 0.75),
                          border: Border.all(
                            color: p.rimBright.withValues(alpha: p.isDark ? 0.2 : 0.7),
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: _selectedDownloadJuz,
                            dropdownColor: p.canvasTop,
                            style: p.uiStyle(fontSize: 13, weight: FontWeight.w700),
                            isExpanded: true,
                            items: List.generate(
                              30,
                              (i) => DropdownMenuItem<int>(
                                value: i + 1,
                                child: Text('Al-Qur\'an Juz ${i + 1} ($qariLabel)'),
                              ),
                            ),
                            onChanged: off.isDownloading
                                ? null
                                : (val) {
                                    if (val != null) {
                                      setState(() => _selectedDownloadJuz = val);
                                    }
                                  },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    LiquidGlassPillButton(
                      label: 'Unduh Juz',
                      palette: p,
                      selected: true,
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
                      onTap: off.isDownloading
                          ? () {}
                          : () => off.downloadSpecificJuz(
                                s.selectedQariCode,
                                _selectedDownloadJuz,
                              ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (off.totalDownloadedFiles > 0) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: off.isDownloading ? null : () => off.clearAllDownloads(),
                child: Text(
                  'Hapus Cache Unduhan (${off.totalDownloadedFiles} file • ${off.totalDownloadedMb.toStringAsFixed(1)} MB)',
                  style: p.uiStyle(
                    fontSize: 11.2,
                    weight: FontWeight.w700,
                    color: p.warning,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _offlinePackRow({
    required SacredGlassPalette p,
    required String title,
    required String subtitle,
    required bool isDone,
    required bool disabled,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: p.glassTint.withValues(alpha: p.isDark ? 0.34 : 0.62),
        border: Border.all(
          color: isDone
              ? p.success.withValues(alpha: 0.45)
              : p.rimBright.withValues(alpha: p.isDark ? 0.16 : 0.7),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: p.uiStyle(fontSize: 12.8, weight: FontWeight.w700),
                ),
                Text(
                  subtitle,
                  style: p.uiStyle(fontSize: 11, color: p.inkSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          LiquidGlassPillButton(
            label: isDone ? 'Offline ✓' : 'Unduh',
            palette: p,
            selected: !isDone,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            onTap: disabled ? () {} : onTap,
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(SacredGlassPalette p, SacredIconType icon, String title) {
    return Row(
      children: [
        SacredIcon(
          icon,
          size: 19,
          color: p.iconPrimary,
          fillAccent: p.iconSecondary,
          filled: true,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(title, style: p.uiStyle(fontSize: 15, weight: FontWeight.w800)),
        ),
      ],
    );
  }

  Widget _readModeChip(
    String label,
    ReadingDisplayMode mode,
    SacredGlassPalette p,
    AppSettingsController s,
  ) {
    return LiquidGlassPillButton(
      label: label,
      palette: p,
      selected: s.readingMode == mode,
      onTap: () => s.setReadingMode(mode),
    );
  }

  Widget _sliderRow(
    SacredGlassPalette p, {
    required String label,
    required String valueText,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: p.uiStyle(fontSize: 12.5, weight: FontWeight.w600)),
            Text(
              valueText,
              style: p.uiStyle(fontSize: 12, weight: FontWeight.w700, color: p.gold),
            ),
          ],
        ),
        Slider(value: value.clamp(min, max), min: min, max: max, onChanged: onChanged),
      ],
    );
  }
}
