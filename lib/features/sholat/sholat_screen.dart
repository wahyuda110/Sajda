import 'package:flutter/material.dart';

import '../../core/services/quran_offline_repository.dart';
import '../../core/theme/app_settings_controller.dart';
import '../../core/theme/sacred_glass_theme.dart';
import '../../core/widgets/liquid_glass_widgets.dart';
import '../../core/widgets/sacred_icons.dart';
import '../../core/widgets/vo_lyric_player.dart';
import '../../data/fardhu_prayers_data.dart';
import '../../data/models/islamic_content_models.dart';
import '../../data/sunnah_prayers_data.dart';
import '../../data/thaharah_and_daily_surahs_data.dart';

/// Menu Utama Belajar Sholat: Sholat Wajib 5 Waktu & Sholat Sunnah + Jenazah (Mazhab Syafi'i).
class SholatScreen extends StatefulWidget {
  final AppSettingsController settings;
  final SacredGlassPalette palette;

  const SholatScreen({
    super.key,
    required this.settings,
    required this.palette,
  });

  @override
  State<SholatScreen> createState() => _SholatScreenState();
}

class _SholatScreenState extends State<SholatScreen> {
  int _selectedSubTab = 0;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = widget.settings;
    final sunnahList = buildSunnahAndJenazahGuides();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 108),
      children: [
        Text(
          'Tuntunan Sholat',
          style: p.uiStyle(fontSize: 22, weight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        Text(
          'Panduan lengkap Mazhab Syafi\'i • Geser langkah & suara fasih',
          style: p.uiStyle(fontSize: 12, color: p.inkSecondary),
        ),
        const SizedBox(height: 14),

        LiquidGlassCard(
          palette: p,
          blurSigma: s.glassBlur,
          opacity: s.glassOpacity,
          borderRadius: 18,
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [
              Expanded(
                child: _segmentTab(
                  label: 'Sholat Wajib',
                  selected: _selectedSubTab == 0,
                  palette: p,
                  onTap: () => setState(() => _selectedSubTab = 0),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: _segmentTab(
                  label: 'Sunnah & Jenazah',
                  selected: _selectedSubTab == 1,
                  palette: p,
                  onTap: () => setState(() => _selectedSubTab = 1),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (_selectedSubTab == 0)
          ...kFardhuPrayers.map((prayer) {
            return LiquidGlassCard(
              palette: p,
              blurSigma: s.glassBlur,
              opacity: s.glassOpacity,
              borderRadius: 22,
              useBackdropBlur: false,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FardhuPrayerDetailScreen(
                      prayer: prayer,
                      settings: s,
                    ),
                  ),
                );
              },
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  PrayerTimeCelestialIcon(
                    prayerKey: prayer.key,
                    size: 48,
                    borderRadius: 15,
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                prayer.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: p.uiStyle(
                                  fontSize: 15.8,
                                  weight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Directionality(
                              textDirection: TextDirection.rtl,
                              child: Text(
                                prayer.arabicName,
                                style: p.arabicStyle(
                                  fontSize: 17.5,
                                  color: p.iconSecondary,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${prayer.rakaatCount} Rakaat • ${_shortCueFor(prayer.key)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: p.uiStyle(
                            fontSize: 12,
                            weight: FontWeight.w600,
                            color: p.iconPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          prayer.timeWindowSummary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: p.uiStyle(
                            fontSize: 11.4,
                            color: p.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: p.inkSecondary.withValues(alpha: 0.72),
                  ),
                ],
              ),
            );
          })
        else
          ...sunnahList.map((guide) {
            return LiquidGlassCard(
              palette: p,
              blurSigma: s.glassBlur,
              opacity: s.glassOpacity,
              borderRadius: 22,
              useBackdropBlur: false,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SunnahPrayerDetailScreen(
                      guideId: guide.id,
                      settings: s,
                    ),
                  ),
                );
              },
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  PrayerTimeCelestialIcon(
                    prayerKey: _celestialKeyForSunnah(guide.id),
                    size: 46,
                    borderRadius: 14,
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                guide.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: p.uiStyle(
                                  fontSize: 15.2,
                                  weight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Directionality(
                              textDirection: TextDirection.rtl,
                              child: Text(
                                guide.arabicName,
                                style: p.arabicStyle(
                                  fontSize: 16.5,
                                  color: p.iconSecondary,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          guide.rulingLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: p.uiStyle(
                            fontSize: 11.6,
                            weight: FontWeight.w600,
                            color: guide.isJenazah ? p.iconSecondary : p.iconPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          guide.rakaatSummary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: p.uiStyle(
                            fontSize: 11.3,
                            color: p.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: p.inkSecondary.withValues(alpha: 0.72),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  static String _shortCueFor(String key) {
    switch (key) {
      case 'subuh':
        return 'Jahr • Doa Qunut rakaat ke-2';
      case 'dzuhur':
        return 'Sirr • Tasyahud Awal & Akhir';
      case 'ashar':
        return 'Sirr • Tasyahud Awal & Akhir';
      case 'maghrib':
        return '2 Jahr, 1 Sirr • Masuk Malam';
      case 'isya':
        return '2 Jahr, 2 Sirr • Malam';
      default:
        return 'Mazhab Syafi\'i';
    }
  }

  static String _celestialKeyForSunnah(String id) {
    if (id.contains('tahajud')) return 'tahajud';
    if (id.contains('dhuha')) return 'dhuha';
    if (id.contains('witir')) return 'witir';
    if (id.contains('jenazah')) return 'jenazah';
    if (id.contains('rawatib')) return 'rawatib';
    return 'khusus';
  }

  Widget _segmentTab({
    required String label,
    required bool selected,
    required SacredGlassPalette palette,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected ? palette.accent : Colors.transparent,
        ),
        child: Text(
          label,
          style: palette.uiStyle(
            fontSize: 12.8,
            weight: selected ? FontWeight.w700 : FontWeight.w600,
            color: selected
                ? (palette.isDark ? const Color(0xFF06100D) : Colors.white)
                : palette.inkSecondary,
          ),
        ),
      ),
    );
  }
}

/// Layar Detail Sholat 5 Waktu dengan fitur SWIPE (`PageView`) antar langkah,
/// tanpa gambar gerakan, dan tampilan bacaan super bersih (hanya Suara + Lihat Arti).
class FardhuPrayerDetailScreen extends StatefulWidget {
  final FardhuPrayerGuide prayer;
  final AppSettingsController settings;

  const FardhuPrayerDetailScreen({
    super.key,
    required this.prayer,
    required this.settings,
  });

  @override
  State<FardhuPrayerDetailScreen> createState() =>
      _FardhuPrayerDetailScreenState();
}

class _FardhuPrayerDetailScreenState extends State<FardhuPrayerDetailScreen> {
  final PageController _pageController = PageController();
  PrayerRole _role = PrayerRole.munfarid;
  int _selectedShortSurahIndex = 0; // Default Al-Ikhlas (index 0 pada daftar singkat)
  int _currentPage = 0;
  List<QuranSurah> _juzAmmaSurahs = const [];

  @override
  void initState() {
    super.initState();
    _loadJuzAmmaSurahs();
  }

  Future<void> _loadJuzAmmaSurahs() async {
    try {
      await QuranOfflineRepository.instance.loadAllSurahs();
      final juzAmma = QuranOfflineRepository.instance.juzAmmaSurahs;
      if (!mounted || juzAmma.isEmpty) return;
      // Urutkan dari surah pendek paling populer (Al-Ikhlas, Al-Falaq, An-Nas, dst.) lalu sisa Juz 'Amma
      final ordered = List<QuranSurah>.from(juzAmma.reversed);
      final ikhlasIdx = ordered.indexWhere((sr) => sr.number == 112);
      setState(() {
        _juzAmmaSurahs = ordered;
        _selectedShortSurahIndex = ikhlasIdx >= 0 ? ikhlasIdx : 0;
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index, int total) {
    final target = index.clamp(0, total - 1);
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) {
        final s = widget.settings;
        final p = s.palette;

        final List<RecitationItem> shortSurahs = _juzAmmaSurahs.isNotEmpty
            ? _juzAmmaSurahs
                .map((sr) => sr.toRecitationItem(qariCode: s.selectedQariCode))
                .toList()
            : [
                QuranOfflineRepository.recitationForQari(
                  kDailySurahs[2],
                  qariCode: s.selectedQariCode,
                  surahNumber: 112,
                ),
                QuranOfflineRepository.recitationForQari(
                  kDailySurahs[3],
                  qariCode: s.selectedQariCode,
                  surahNumber: 113,
                ),
                QuranOfflineRepository.recitationForQari(
                  kDailySurahs[4],
                  qariCode: s.selectedQariCode,
                  surahNumber: 114,
                ),
              ];

        final safeIdx = _selectedShortSurahIndex.clamp(0, shortSurahs.length - 1);
        final selectedSurah = shortSurahs[safeIdx];

        final alFatihah = QuranOfflineRepository.instance
                .getSurah(1)
                ?.toRecitationItem(qariCode: s.selectedQariCode) ??
            QuranOfflineRepository.recitationForQari(
              kSurahAlFatihah,
              qariCode: s.selectedQariCode,
              surahNumber: 1,
            );

        final steps = buildFardhuPrayerSteps(
          prayer: widget.prayer,
          role: _role,
          selectedShortSurah: selectedSurah,
          alFatihahRecitation: alFatihah,
        );

        final progress = ((_currentPage + 1) / steps.length).clamp(0.0, 1.0);

        return SacredLiquidBackground(
          palette: p,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: Text(widget.prayer.name),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: p.gold.withValues(alpha: 0.18),
                      ),
                      child: Text(
                        '${_currentPage + 1} / ${steps.length}',
                        style: p.uiStyle(
                          fontSize: 12,
                          weight: FontWeight.w800,
                          color: p.gold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                // Bar progres langkah halus + petunjuk geser
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 5,
                          backgroundColor: p.inkSecondary.withValues(alpha: 0.16),
                          valueColor: AlwaysStoppedAnimation<Color>(p.gold),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          SacredIcon(
                            SacredIconType.swipeHint,
                            size: 15,
                            color: p.inkSecondary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Geser ke kiri atau kanan untuk berpindah langkah sholat',
                              style: p.uiStyle(fontSize: 11.2, color: p.inkSecondary),
                            ),
                          ),
                          if (_currentPage > 0)
                            GestureDetector(
                              onTap: () => _goToPage(_currentPage - 1, steps.length),
                              child: Icon(Icons.chevron_left_rounded,
                                  size: 22, color: p.accent),
                            ),
                          if (_currentPage < steps.length - 1)
                            GestureDetector(
                              onTap: () => _goToPage(_currentPage + 1, steps.length),
                              child: Icon(Icons.chevron_right_rounded,
                                  size: 22, color: p.accent),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Swipe PageView antar langkah sholat
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    physics: const ClampingScrollPhysics(),
                    itemCount: steps.length,
                    onPageChanged: (idx) => setState(() => _currentPage = idx),
                    itemBuilder: (_, idx) {
                      final step = steps[idx];
                      return ListView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
                        children: [
                          // Pemilih peran Sendiri / Makmum / Imam khusus langkah Niat
                          if (idx == 0) ...[
                            LiquidGlassCard(
                              palette: p,
                              blurSigma: s.glassBlur,
                              opacity: s.glassOpacity,
                              borderRadius: 18,
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                children: [
                                  Text(
                                    'Posisi:',
                                    style: p.uiStyle(
                                      fontSize: 12.5,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        LiquidGlassPillButton(
                                          label: 'Sendiri',
                                          palette: p,
                                          selected: _role == PrayerRole.munfarid,
                                          onTap: () => setState(
                                              () => _role = PrayerRole.munfarid),
                                        ),
                                        LiquidGlassPillButton(
                                          label: 'Makmum',
                                          palette: p,
                                          selected: _role == PrayerRole.makmum,
                                          onTap: () => setState(
                                              () => _role = PrayerRole.makmum),
                                        ),
                                        LiquidGlassPillButton(
                                          label: 'Imam',
                                          palette: p,
                                          selected: _role == PrayerRole.imam,
                                          onTap: () =>
                                              setState(() => _role = PrayerRole.imam),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          // Pemilih Surah Pendek (Seluruh 37 Surah Juz 'Amma)
                          if (step.allowSurahPicker) ...[
                            SizedBox(
                              height: 40,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: shortSurahs.length,
                                separatorBuilder: (_, _) => const SizedBox(width: 6),
                                itemBuilder: (_, sIdx) {
                                  final sr = shortSurahs[sIdx];
                                  return LiquidGlassPillButton(
                                    label: sr.title.replaceFirst('Surah ', ''),
                                    palette: p,
                                    selected: safeIdx == sIdx,
                                    onTap: () => setState(
                                        () => _selectedShortSurahIndex = sIdx),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],

                          // Kartu Tata Cara Gerakan (Bersih tanpa gambar)
                          LiquidGlassCard(
                            palette: p,
                            blurSigma: s.glassBlur,
                            opacity: s.glassOpacity,
                            borderRadius: 24,
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    color: p.accent.withValues(alpha: 0.16),
                                  ),
                                  child: Text(
                                    step.rukunLabel,
                                    style: p.uiStyle(
                                      fontSize: 11,
                                      weight: FontWeight.w700,
                                      color: p.accent,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  step.title,
                                  style: p.uiStyle(
                                    fontSize: 19,
                                    weight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  step.instruction,
                                  style: p.uiStyle(
                                    fontSize: 13.2,
                                    color: p.inkSecondary,
                                    height: 1.55,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Pemutar Suara & Lihat Arti yang simpel & fokus
                          VoLyricPlayerCard(
                            key: ValueKey('${widget.prayer.key}_${step.recitation.id}'),
                            recitation: step.recitation,
                            settings: s,
                            palette: p,
                            isActiveStep: _currentPage == idx,
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Layar Detail Sholat Sunnah & Jenazah dengan fitur SWIPE (`PageView`), tanpa gambar.
class SunnahPrayerDetailScreen extends StatefulWidget {
  final String guideId;
  final AppSettingsController settings;

  const SunnahPrayerDetailScreen({
    super.key,
    required this.guideId,
    required this.settings,
  });

  @override
  State<SunnahPrayerDetailScreen> createState() =>
      _SunnahPrayerDetailScreenState();
}

class _SunnahPrayerDetailScreenState extends State<SunnahPrayerDetailScreen> {
  final PageController _pageController = PageController();
  JenazahGender _gender = JenazahGender.lakiLaki;
  PrayerRole _role = PrayerRole.munfarid;
  int _currentPage = 0;

  bool get _supportsRoleSelector =>
      widget.guideId == 'sunnah_tahajud' ||
      widget.guideId == 'sunnah_witir' ||
      widget.guideId == 'fardhu_kifayah_jenazah';

  @override
  void initState() {
    super.initState();
    QuranOfflineRepository.instance.loadAllSurahs().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) {
        final s = widget.settings;
        final p = s.palette;
        final alFatihah = QuranOfflineRepository.instance
                .getSurah(1)
                ?.toRecitationItem(qariCode: s.selectedQariCode) ??
            QuranOfflineRepository.recitationForQari(
              kSurahAlFatihah,
              qariCode: s.selectedQariCode,
              surahNumber: 1,
            );
        final allGuides = buildSunnahAndJenazahGuides(
          jenazahGender: _gender,
          role: _supportsRoleSelector ? _role : PrayerRole.munfarid,
          alFatihahRecitation: alFatihah,
        );
        final guide = allGuides.firstWhere(
          (g) => g.id == widget.guideId,
          orElse: () => allGuides.first,
        );

        return SacredLiquidBackground(
          palette: p,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: Text(guide.name),
              actions: [
                if (guide.steps.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Center(
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          color: p.gold.withValues(alpha: 0.18),
                        ),
                        child: Text(
                          '${_currentPage + 1} / ${guide.steps.length}',
                          style: p.uiStyle(
                            fontSize: 12,
                            weight: FontWeight.w800,
                            color: p.gold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            body: Column(
              children: [
                if (guide.steps.length > 1)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                    child: Row(
                      children: [
                        SacredIcon(SacredIconType.swipeHint,
                            size: 15, color: p.inkSecondary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Geser kiri/kanan untuk pindah bagian panduan',
                            style: p.uiStyle(fontSize: 11.2, color: p.inkSecondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    physics: const ClampingScrollPhysics(),
                    itemCount: guide.steps.length,
                    onPageChanged: (idx) => setState(() => _currentPage = idx),
                    itemBuilder: (_, idx) {
                      final step = guide.steps[idx];
                      return ListView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
                        children: [
                          if (idx == 0) ...[
                            LiquidGlassCard(
                              palette: p,
                              blurSigma: s.glassBlur,
                              opacity: s.glassOpacity,
                              borderRadius: 22,
                              padding: const EdgeInsets.all(16),
                              accentBorderColor: p.gold,
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${guide.rulingLabel} • ${guide.rakaatSummary}',
                                    style: p.uiStyle(
                                      fontSize: 12.5,
                                      weight: FontWeight.w700,
                                      color: p.accent,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    guide.overview,
                                    style: p.uiStyle(
                                      fontSize: 12.8,
                                      color: p.inkSecondary,
                                      height: 1.5,
                                    ),
                                  ),
                                  if (_supportsRoleSelector) ...[
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 7,
                                      runSpacing: 6,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          'Posisi:',
                                          style: p.uiStyle(
                                            fontSize: 12.5,
                                            weight: FontWeight.w700,
                                          ),
                                        ),
                                        LiquidGlassPillButton(
                                          label: 'Sendiri',
                                          palette: p,
                                          selected: _role == PrayerRole.munfarid,
                                          onTap: () => setState(
                                            () => _role = PrayerRole.munfarid,
                                          ),
                                        ),
                                        LiquidGlassPillButton(
                                          label: 'Makmum',
                                          palette: p,
                                          selected: _role == PrayerRole.makmum,
                                          onTap: () => setState(
                                            () => _role = PrayerRole.makmum,
                                          ),
                                        ),
                                        LiquidGlassPillButton(
                                          label: 'Imam',
                                          palette: p,
                                          selected: _role == PrayerRole.imam,
                                          onTap: () => setState(
                                            () => _role = PrayerRole.imam,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                  if (guide.isJenazah) ...[
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          'Jenis Jenazah:',
                                          style: p.uiStyle(
                                            fontSize: 12.5,
                                            weight: FontWeight.w700,
                                          ),
                                        ),
                                        LiquidGlassPillButton(
                                          label: 'Laki-laki (Lahu)',
                                          palette: p,
                                          selected:
                                              _gender == JenazahGender.lakiLaki,
                                          onTap: () => setState(() =>
                                              _gender = JenazahGender.lakiLaki),
                                        ),
                                        LiquidGlassPillButton(
                                          label: 'Perempuan (Laha)',
                                          palette: p,
                                          selected:
                                              _gender == JenazahGender.perempuan,
                                          onTap: () => setState(() =>
                                              _gender = JenazahGender.perempuan),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                          LiquidGlassCard(
                            palette: p,
                            blurSigma: s.glassBlur,
                            opacity: s.glassOpacity,
                            borderRadius: 22,
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  step.rukunLabel,
                                  style: p.uiStyle(
                                    fontSize: 11.5,
                                    weight: FontWeight.w700,
                                    color: p.gold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  step.title,
                                  style: p.uiStyle(
                                    fontSize: 17.5,
                                    weight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  step.instruction,
                                  style: p.uiStyle(
                                    fontSize: 13,
                                    color: p.inkSecondary,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          VoLyricPlayerCard(
                            key: ValueKey('${guide.id}_${step.recitation.id}'),
                            recitation: step.recitation,
                            settings: s,
                            palette: p,
                            isActiveStep: _currentPage == idx,
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
