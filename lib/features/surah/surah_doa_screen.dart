import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../../core/services/haptic_and_reminder_service.dart';
import '../../core/services/offline_resource_service.dart';
import '../../core/services/quran_doa_api_service.dart';
import '../../core/services/quran_offline_repository.dart';
import '../../core/theme/app_settings_controller.dart';
import '../../core/theme/sacred_glass_theme.dart';
import '../../core/widgets/liquid_glass_widgets.dart';
import '../../core/widgets/sacred_icons.dart';
import '../../core/widgets/vo_lyric_player.dart';
import '../../data/models/islamic_content_models.dart';
import '../../data/thaharah_and_daily_surahs_data.dart';

/// Modul Al-Qur'an Lengkap 30 Juz / 114 Surah / 6.236 Ayat (Offline Instan),
/// Simpan Progress Bacaan & Bookmark Ayat, Juz 'Amma (37 Surah), Thaharah & 240+ Doa.
class SurahDoaScreen extends StatefulWidget {
  final AppSettingsController settings;
  final SacredGlassPalette palette;

  const SurahDoaScreen({
    super.key,
    required this.settings,
    required this.palette,
  });

  @override
  State<SurahDoaScreen> createState() => _SurahDoaScreenState();
}

class _SurahDoaScreenState extends State<SurahDoaScreen> {
  // 0 = 114 Surah, 1 = 30 Juz, 2 = Juz 'Amma (37), 3 = Tersimpan, 4 = Wudhu & Doa
  int _tabIndex = 0;
  String _searchQuery = '';
  int _doaSubTab = 0; // 0 = Kumpulan Doa, 1 = Wudhu & Mandi

  List<QuranSurah> _allSurahs = const [];
  List<QuranJuzSummary> _juzSummaries = const [];
  bool _loadingQuran = true;

  List<RecitationItem> _liveDuas = const [];
  bool _loadingLiveDuas = false;

  @override
  void initState() {
    super.initState();
    _loadOfflineQuran();
    _loadLiveDuas();
  }

  Future<void> _loadOfflineQuran() async {
    try {
      final surahs = await QuranOfflineRepository.instance.loadAllSurahs();
      if (!mounted) return;
      setState(() {
        _allSurahs = surahs;
        _juzSummaries = QuranOfflineRepository.instance.juzSummaries;
        _loadingQuran = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingQuran = false);
    }
  }

  Future<void> _loadLiveDuas() async {
    setState(() => _loadingLiveDuas = true);
    final duas = await QuranDoaApiService.fetchLiveDuas();
    if (!mounted) return;
    setState(() {
      _liveDuas = duas;
      _loadingLiveDuas = false;
    });
  }

  void _openSurahReader(QuranSurah surah, {int initialAyah = 1}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuranSurahReaderScreen(
          surah: surah,
          settings: widget.settings,
          initialAyah: initialAyah,
        ),
      ),
    );
  }

  void _resumeLastRead() {
    final s = widget.settings;
    final target = QuranOfflineRepository.instance.getSurah(s.lastReadSurah) ??
        (_allSurahs.isNotEmpty ? _allSurahs.first : null);
    if (target == null) return;
    _openSurahReader(target, initialAyah: s.lastReadAyah);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = widget.settings;
    final q = _searchQuery.trim().toLowerCase();

    final List<QuranSurah> activeSurahList = _tabIndex == 0
        ? _allSurahs
        : _tabIndex == 2
            ? QuranOfflineRepository.instance.juzAmmaSurahs
            : const [];
    final List<QuranSurah> filteredSurahs = (_tabIndex == 0 || _tabIndex == 2)
        ? activeSurahList.where((surah) {
            if (q.isEmpty) return true;
            return surah.name.toLowerCase().contains(q) ||
                surah.meaning.toLowerCase().contains(q) ||
                '${surah.number}' == q ||
                'juz ${surah.firstJuz}' == q;
          }).toList()
        : const [];

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                'Al-Qur\'an',
                style: p.uiStyle(fontSize: 22, weight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                '30 Juz • 114 Surah Offline • Simpan Batas Baca & Audio Qari',
                style: p.uiStyle(fontSize: 12, color: p.inkSecondary),
              ),
              const SizedBox(height: 12),

              // 1. Kartu Hero Progress Bacaan Al-Qur'an (Ringkas & Rapi)
              _buildReadingProgressHero(p, s),
              const SizedBox(height: 10),

              // 2. Tab Navigasi Bersih Tanpa Terpotong
              LiquidGlassCard(
                palette: p,
                blurSigma: s.glassBlur,
                opacity: s.glassOpacity,
                borderRadius: 18,
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    Expanded(child: _tabPill('Surah', 0, p)),
                    Expanded(child: _tabPill('Juz', 1, p)),
                    Expanded(child: _tabPill('Amma', 2, p)),
                    Expanded(
                      child: _tabPill(
                        s.bookmarkedAyahKeys.isEmpty
                            ? 'Simpan'
                            : 'Simpan (${s.bookmarkedAyahKeys.length})',
                        3,
                        p,
                      ),
                    ),
                    Expanded(child: _tabPill('Doa', 4, p)),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // 3. Kotak Pencarian Minimalis
              if (_tabIndex == 0 || _tabIndex == 2 || _tabIndex == 4) ...[
                LiquidGlassCard(
                  palette: p,
                  blurSigma: s.glassBlur,
                  opacity: s.glassOpacity,
                  borderRadius: 16,
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 0),
                  child: TextField(
                    style: p.uiStyle(fontSize: 13.5),
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 11),
                      icon: Icon(Icons.search_rounded, size: 19, color: p.iconPrimary),
                      hintText: _tabIndex == 4
                          ? 'Cari wudhu, mandi wajib, doa harian...'
                          : 'Cari surah, arti, atau nomor...',
                      hintStyle: p.uiStyle(fontSize: 12.6, color: p.inkSecondary),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ]),
          ),
        ),

        // 4. Konten Tab Aktif (Lazy SliverList.builder untuk 60 FPS mulus tanpa lag!)
        if (_loadingQuran && _tabIndex != 4)
          SliverPadding(
            padding: const EdgeInsets.symmetric(vertical: 38),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(color: p.iconPrimary),
                    const SizedBox(height: 12),
                    Text(
                      'Menyiapkan 114 Surah Al-Qur\'an...',
                      style: p.uiStyle(fontSize: 13, color: p.inkSecondary),
                    ),
                  ],
                ),
              ),
            ),
          )
        else if (_tabIndex == 0 || _tabIndex == 2)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 108),
            sliver: filteredSurahs.isEmpty
                ? SliverToBoxAdapter(
                    child: LiquidGlassCard(
                      palette: p,
                      blurSigma: s.glassBlur,
                      opacity: s.glassOpacity,
                      borderRadius: 22,
                      useBackdropBlur: false,
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          'Surah tidak ditemukan untuk kata kunci "$q".',
                          style: p.uiStyle(fontSize: 13, color: p.inkSecondary),
                        ),
                      ),
                    ),
                  )
                : SliverList.builder(
                    itemCount: filteredSurahs.length,
                    itemBuilder: (_, idx) =>
                        _buildSurahRowCard(filteredSurahs[idx], p, s),
                  ),
          )
        else if (_tabIndex == 1)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 108),
            sliver: SliverList.builder(
              itemCount: _juzSummaries.length,
              itemBuilder: (_, idx) =>
                  _buildJuzRowCard(_juzSummaries[idx], p, s),
            ),
          )
        else if (_tabIndex == 3)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 108),
            sliver: SliverList(
              delegate: SliverChildListDelegate(_buildBookmarksList(p, s)),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 108),
            sliver: SliverList(
              delegate: SliverChildListDelegate(
                _buildThaharahAndDuasSection(p, s, q),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildReadingProgressHero(SacredGlassPalette p, AppSettingsController s) {
    final pct = (s.khatamProgressRatio * 100).toStringAsFixed(1);
    return LiquidGlassCard(
      palette: p,
      blurSigma: s.glassBlur,
      opacity: (s.glassOpacity + 0.06).clamp(0.56, 0.84),
      borderRadius: 22,
      elevated: true,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      onTap: _allSurahs.isEmpty ? null : _resumeLastRead,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: p.iconBadgeBg,
                ),
                child: SacredIcon(
                  SacredIconType.mushaf,
                  size: 19,
                  color: p.iconPrimary,
                  fillAccent: p.iconSecondary,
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
                          ? 'TERAKHIR DIBACA • JUZ ${s.lastReadJuz}'
                          : 'MULAI TILAWAH AL-QUR\'AN',
                      style: p.uiStyle(
                        fontSize: 9.8,
                        weight: FontWeight.w800,
                        letterSpacing: 0.9,
                        color: p.iconPrimary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'QS. ${s.lastReadSurahName} • Ayat ${s.lastReadAyah}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: p.uiStyle(fontSize: 15.2, weight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              LiquidGlassPillButton(
                label: s.hasSavedQuranProgress ? 'Lanjut' : 'Mulai',
                palette: p,
                selected: true,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                onTap: _allSurahs.isEmpty ? () {} : _resumeLastRead,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: s.khatamProgressRatio.clamp(0.01, 1.0),
                    minHeight: 4,
                    backgroundColor: p.inkSecondary.withValues(alpha: 0.16),
                    valueColor: AlwaysStoppedAnimation<Color>(p.iconPrimary),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$pct%',
                style: p.uiStyle(
                  fontSize: 11,
                  weight: FontWeight.w700,
                  color: p.iconSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSurahRowCard(
    QuranSurah surah,
    SacredGlassPalette p,
    AppSettingsController s,
  ) {
    final isLastRead =
        s.hasSavedQuranProgress && s.lastReadSurah == surah.number;
    return LiquidGlassCard(
      palette: p,
      blurSigma: s.glassBlur,
      opacity: s.glassOpacity,
      borderRadius: 20,
      useBackdropBlur: false,
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      accentBorderColor: isLastRead ? p.gold : null,
      onTap: () => _openSurahReader(
        surah,
        initialAyah: isLastRead ? s.lastReadAyah : 1,
      ),
      child: Row(
        children: [
          RubElHizbVerseBadge(number: surah.number, palette: p),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        surah.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: p.uiStyle(fontSize: 15, weight: FontWeight.w700),
                      ),
                    ),
                    if (isLastRead) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          color: p.gold.withValues(alpha: 0.22),
                        ),
                        child: Text(
                          'Ayat ${s.lastReadAyah}',
                          style: p.uiStyle(
                            fontSize: 10,
                            weight: FontWeight.w800,
                            color: p.gold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${surah.meaning} • ${surah.verseCount} Ayat • Juz ${surah.firstJuz} (${surah.revelationPlace})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: p.uiStyle(fontSize: 11.4, color: p.inkSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              surah.arabicName,
              style: p.arabicStyle(
                fontSize: 20,
                color: p.iconSecondary,
                weight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJuzRowCard(
    QuranJuzSummary juz,
    SacredGlassPalette p,
    AppSettingsController s,
  ) {
    final isCurrentJuz =
        s.hasSavedQuranProgress && s.lastReadJuz == juz.juzNumber;
    return LiquidGlassCard(
      palette: p,
      blurSigma: s.glassBlur,
      opacity: s.glassOpacity,
      borderRadius: 20,
      useBackdropBlur: false,
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      accentBorderColor: isCurrentJuz ? p.gold : null,
      onTap: () {
        final startSurah =
            QuranOfflineRepository.instance.getSurah(juz.startSurah);
        if (startSurah != null) {
          _openSurahReader(startSurah, initialAyah: juz.startAyah);
        }
      },
      child: Row(
        children: [
          RubElHizbVerseBadge(number: juz.juzNumber, palette: p),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Juz ${juz.juzNumber}',
                        style: p.uiStyle(fontSize: 15.5, weight: FontWeight.w800),
                      ),
                      if (isCurrentJuz) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            color: p.gold.withValues(alpha: 0.24),
                          ),
                          child: Text(
                            'SEDANG DIBACA',
                            style: p.uiStyle(
                              fontSize: 9.5,
                              weight: FontWeight.w800,
                              color: p.gold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Mulai: QS. ${juz.startSurahName} Ayat ${juz.startAyah}',
                    style: p.uiStyle(fontSize: 12, color: p.accent, weight: FontWeight.w600),
                  ),
                  Text(
                    'Sampai: QS. ${juz.endSurahName} Ayat ${juz.endAyah}',
                    style: p.uiStyle(fontSize: 11.4, color: p.inkSecondary),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: p.iconPrimary),
          ],
        ),
      );
  }

  List<Widget> _buildBookmarksList(SacredGlassPalette p, AppSettingsController s) {
    final keys = s.bookmarkedAyahKeys;
    if (keys.isEmpty) {
      return [
        LiquidGlassCard(
          palette: p,
          blurSigma: s.glassBlur,
          opacity: s.glassOpacity,
          borderRadius: 24,
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              SacredIcon(SacredIconType.mushaf, size: 34, color: p.gold, filled: true),
              const SizedBox(height: 10),
              Text(
                'Belum Ada Ayat Tersimpan',
                style: p.uiStyle(fontSize: 15.5, weight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Buka salah satu surah Al-Qur\'an lalu ketuk ikon simpan pada ayat favorit Anda atau tandai batas bacaan.',
                textAlign: TextAlign.center,
                style: p.uiStyle(fontSize: 12.4, color: p.inkSecondary, height: 1.5),
              ),
            ],
          ),
        ),
      ];
    }

    final widgets = <Widget>[];
    for (final raw in keys) {
      final parts = raw.split(':');
      if (parts.length != 2) continue;
      final surahNo = int.tryParse(parts[0]);
      final ayahNo = int.tryParse(parts[1]);
      if (surahNo == null || ayahNo == null) continue;
      final surah = QuranOfflineRepository.instance.getSurah(surahNo);
      if (surah == null || ayahNo < 1 || ayahNo > surah.verses.length) continue;
      final verse = surah.verses[ayahNo - 1];

      widgets.add(
        LiquidGlassCard(
          palette: p,
          blurSigma: s.glassBlur,
          opacity: s.glassOpacity,
          borderRadius: 22,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(15),
          onTap: () => _openSurahReader(surah, initialAyah: ayahNo),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'QS. ${surah.name} : $ayahNo (Juz ${verse.juz})',
                      style: p.uiStyle(fontSize: 13.5, weight: FontWeight.w800, color: p.gold),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => s.toggleAyahBookmark(surahNo, ayahNo),
                    child: Icon(Icons.bookmark_remove_rounded, size: 20, color: p.inkSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  verse.arabic,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: p.arabicStyle(fontSize: 22),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                verse.translationId,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: p.uiStyle(fontSize: 12, color: p.inkSecondary, height: 1.45),
              ),
            ],
          ),
        ),
      );
    }
    return widgets;
  }

  List<Widget> _buildThaharahAndDuasSection(
    SacredGlassPalette p,
    AppSettingsController s,
    String q,
  ) {
    final list = <Widget>[
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            LiquidGlassPillButton(
              label: 'Kumpulan Doa (${kDailyDuas.length + _liveDuas.length})',
              palette: p,
              selected: _doaSubTab == 0,
              onTap: () => setState(() => _doaSubTab = 0),
            ),
            const SizedBox(width: 8),
            LiquidGlassPillButton(
              label: 'Wudhu & Mandi Wajib',
              palette: p,
              selected: _doaSubTab == 1,
              onTap: () => setState(() => _doaSubTab = 1),
            ),
          ],
        ),
      ),
    ];

    if (_doaSubTab == 1) {
      list.addAll(_buildSimpleRecitationList(kThaharahGuides, p, s, q));
      return list;
    }

    final combined = <RecitationItem>[...kDailyDuas, ..._liveDuas];
    final filtered = combined.where((item) {
      if (q.isEmpty) return true;
      return item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q);
    }).toList();

    if (_liveDuas.isNotEmpty) {
      list.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            'Menampilkan ${filtered.length} Doa Harian & Hisnul Muslim',
            style: p.uiStyle(fontSize: 11.8, weight: FontWeight.w600, color: p.gold),
          ),
        ),
      );
    } else if (_loadingLiveDuas) {
      list.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            'Memuat ratusan doa tambahan dari Hisnul Muslim...',
            style: p.uiStyle(fontSize: 11.5, color: p.inkSecondary),
          ),
        ),
      );
    }

    list.addAll(_buildSimpleRecitationList(filtered.take(80).toList(), p, s, ''));
    return list;
  }

  List<Widget> _buildSimpleRecitationList(
    List<RecitationItem> items,
    SacredGlassPalette p,
    AppSettingsController s,
    String q,
  ) {
    final filtered = items.where((item) {
      if (q.isEmpty) return true;
      return item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q);
    }).toList();

    return filtered.map((item) {
      return LiquidGlassCard(
        palette: p,
        blurSigma: s.glassBlur,
        opacity: s.glassOpacity,
        borderRadius: 20,
        useBackdropBlur: false,
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(14),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RecitationReaderScreen(item: item, settings: s),
            ),
          );
        },
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: p.accent.withValues(alpha: p.isDark ? 0.22 : 0.12),
              ),
              child: SacredIcon(
                item.category == 'thaharah'
                    ? SacredIconType.khatamStar
                    : SacredIconType.meaningBook,
                size: 20,
                color: p.accent,
                filled: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: p.uiStyle(fontSize: 14.5, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: p.uiStyle(fontSize: 11.8, color: p.inkSecondary),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: p.iconPrimary),
          ],
        ),
      );
    }).toList();
  }

  Widget _tabPill(String label, int idx, SacredGlassPalette p) {
    final selected = _tabIndex == idx;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _tabIndex = idx),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected ? p.accent : Colors.transparent,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: p.uiStyle(
            fontSize: 11.4,
            weight: selected ? FontWeight.w700 : FontWeight.w600,
            color: selected
                ? (p.isDark ? const Color(0xFF0A0E14) : Colors.white)
                : p.inkSecondary,
          ),
        ),
      ),
    );
  }
}

/// Layar Pembaca Surah Al-Qur'an 30 Juz (Virtualized ListView.builder — 120fps untuk Al-Baqarah 286 ayat),
/// dilengkapi Simpan Batas Bacaan, Bookmark Ayat, Putar Murottal Qari per Ayat, & Lihat Arti.
class QuranSurahReaderScreen extends StatefulWidget {
  final QuranSurah surah;
  final AppSettingsController settings;
  final int initialAyah;

  const QuranSurahReaderScreen({
    super.key,
    required this.surah,
    required this.settings,
    this.initialAyah = 1,
  });

  @override
  State<QuranSurahReaderScreen> createState() => _QuranSurahReaderScreenState();
}

class _QuranSurahReaderScreenState extends State<QuranSurahReaderScreen> {
  final ScrollController _scrollController = ScrollController();
  final AudioPlayer _audioPlayer = AudioPlayer();

  StreamSubscription<int?>? _indexSub;
  StreamSubscription<PlayerState>? _stateSub;

  late QuranSurah _surah;
  bool _showMeaning = false;
  bool _isPlaying = false;
  bool _isLoadingAudio = false;
  bool _autoFollowVoice = true;
  bool _isProgrammaticScroll = false;
  int _activeAyahIdx = -1; // 0-based index into _surah.verses
  int _audioOffsetIndex = 0;
  int _activeBatchLength = 0;
  int _playSessionId = 0;

  final Map<int, GlobalKey> _verseKeys = {};
  final Map<int, double> _verseHeights = {};
  double _headerTotalHeight = 250.0;

  static const Set<int> _bundledHumanSurahs = {1, 112, 113, 114};

  @override
  void initState() {
    super.initState();
    _surah = widget.surah;
    _showMeaning = widget.settings.readingMode == ReadingDisplayMode.all;
    if (widget.initialAyah > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToVerseIndex(widget.initialAyah - 1);
      });
    }
  }

  @override
  void dispose() {
    _indexSub?.cancel();
    _stateSub?.cancel();
    _audioPlayer.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  double _estimateOffsetForVerse(int verseIdx) {
    double sum = _headerTotalHeight;
    for (int i = 0; i < verseIdx; i++) {
      sum += _verseHeights[i] ?? 235.0;
    }
    return sum;
  }

  /// Menggulir otomatis dan presisi ke ayat yang sedang dibaca (`auto-follow`),
  /// meskipun pengguna sempat menggulir ke atas/bawah jauh dari ayat aktif.
  Future<void> _scrollToVerseIndex(int verseIdx) async {
    if (!mounted || verseIdx < 0 || verseIdx >= _surah.verses.length) return;
    final keyCtx = _verseKeys[verseIdx]?.currentContext;
    if (keyCtx != null) {
      _isProgrammaticScroll = true;
      try {
        await Scrollable.ensureVisible(
          keyCtx,
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
          alignment: 0.22,
        );
      } finally {
        _isProgrammaticScroll = false;
      }
      return;
    }

    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final targetOffset = _estimateOffsetForVerse(verseIdx).clamp(0.0, maxScroll);
    _isProgrammaticScroll = true;
    try {
      await _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
      );
      await Future<void>.delayed(const Duration(milliseconds: 60));
      if (!mounted) return;
      final afterCtx = _verseKeys[verseIdx]?.currentContext;
      if (afterCtx != null && afterCtx.mounted) {
        await Scrollable.ensureVisible(
          afterCtx,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          alignment: 0.22,
        );
      }
    } finally {
      _isProgrammaticScroll = false;
    }
  }

  AudioSource _audioSourceForVerse(QuranVerse v, String qari) {
    // 1. Cek audio manusia asli bawaan APK untuk Al-Fatihah & 3 Qul (Qari Al-Afasy)
    if (qari == '05' && _bundledHumanSurahs.contains(v.surahNumber)) {
      final s = v.surahNumber.toString().padLeft(3, '0');
      final a = v.ayahNumber.toString().padLeft(3, '0');
      return AudioSource.asset('assets/audio/human/$s$a.mp3');
    }
    // 2. Cek file unduhan offline lokal
    final local = OfflineResourceService.instance
        .localFileForAyahSync(qari, v.surahNumber, v.ayahNumber);
    if (local != null) {
      return AudioSource.file(local.path);
    }
    // 3. Stream Qari studio asli
    return AudioSource.uri(Uri.parse(v.audioUrlForQari(qari)));
  }

  Future<void> _playFromAyahIndex(int startIdx) async {
    if (_surah.verses.isEmpty) return;
    final clampedStart = startIdx.clamp(0, _surah.verses.length - 1);
    final session = ++_playSessionId;

    await _stopAudio(clearHighlight: false, bumpSession: false);
    if (!mounted || session != _playSessionId) return;
    setState(() {
      _isLoadingAudio = true;
      _activeAyahIdx = clampedStart;
      _audioOffsetIndex = clampedStart;
    });

    try {
      final qari = widget.settings.selectedQariCode;
      // Bangun batch 40 ayat dan rantai otomatis hingga ayat terakhir surah (termasuk Al-Baqarah 286 ayat)
      final endIdx =
          (clampedStart + 40).clamp(clampedStart + 1, _surah.verses.length);
      final slice = _surah.verses.sublist(clampedStart, endIdx);
      _activeBatchLength = slice.length;
      final sources = slice.map((v) => _audioSourceForVerse(v, qari)).toList();

      _indexSub?.cancel();
      _stateSub?.cancel();

      await _audioPlayer.setAudioSources(sources, initialIndex: 0);
      if (!mounted || session != _playSessionId) return;

      _indexSub = _audioPlayer.currentIndexStream.listen((idx) {
        if (!mounted || session != _playSessionId || idx == null) return;
        final newVerseIdx = _audioOffsetIndex + idx;
        setState(() => _activeAyahIdx = newVerseIdx);
        if (_autoFollowVoice) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted &&
                session == _playSessionId &&
                _isPlaying &&
                _autoFollowVoice) {
              _scrollToVerseIndex(newVerseIdx);
            }
          });
        }
      });

      _stateSub = _audioPlayer.playerStateStream.listen((state) {
        if (!mounted || session != _playSessionId) return;
        if (state.processingState == ProcessingState.completed) {
          final nextBatchStart = _audioOffsetIndex + _activeBatchLength;
          if (nextBatchStart < _surah.verses.length) {
            _playFromAyahIndex(nextBatchStart);
          } else {
            setState(() {
              _isPlaying = false;
              _activeAyahIdx = -1;
            });
          }
        }
      });

      if (!mounted || session != _playSessionId) return;
      setState(() {
        _isLoadingAudio = false;
        _isPlaying = true;
      });
      if (_autoFollowVoice) {
        _scrollToVerseIndex(clampedStart);
      }
      await _audioPlayer.play();
    } catch (_) {
      if (!mounted || session != _playSessionId) return;
      setState(() {
        _isLoadingAudio = false;
        _isPlaying = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Audio Qari memerlukan internet atau silakan unduh surah ini untuk diputar offline.',
          ),
        ),
      );
    }
  }

  Future<void> _togglePlay() async {
    if (_isPlaying) {
      await _stopAudio();
    } else {
      final startIdx = _activeAyahIdx >= 0
          ? _activeAyahIdx
          : (widget.initialAyah - 1).clamp(0, _surah.verses.length - 1);
      await _playFromAyahIndex(startIdx);
    }
  }

  Future<void> _stopAudio({
    bool clearHighlight = true,
    bool bumpSession = true,
  }) async {
    if (bumpSession) _playSessionId++;
    await _indexSub?.cancel();
    await _stateSub?.cancel();
    _indexSub = null;
    _stateSub = null;
    try {
      await _audioPlayer.stop();
    } catch (_) {}
    if (mounted) {
      setState(() {
        _isPlaying = false;
        _isLoadingAudio = false;
        if (clearHighlight) _activeAyahIdx = -1;
      });
    }
  }

  /// Klik 1x = simpan batas baca ("Tersimpan").
  /// Klik lagi pada ayat yang sudah "Tersimpan" = UNDO (kembali ke "Tandai Batas").
  Future<void> _markLastRead(QuranVerse verse) async {
    await HapticAndReminderService.instance
        .triggerTasbihTick(widget.settings.hapticLevel);
    final saved = await widget.settings.toggleQuranProgressMark(
      surahNumber: _surah.number,
      surahName: _surah.name,
      ayahNumber: verse.ayahNumber,
      juzNumber: verse.juz,
      globalAyah: verse.globalAyah,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(
          saved
              ? 'Batas baca disimpan: QS. ${_surah.name} Ayat ${verse.ayahNumber} (Juz ${verse.juz})'
              : 'Batas baca dibatalkan (Undo).',
        ),
      ),
    );
  }

  Future<void> _switchSurah(int targetNumber) async {
    final next = QuranOfflineRepository.instance.getSurah(targetNumber);
    if (next == null) return;
    await _stopAudio();
    _verseKeys.clear();
    _verseHeights.clear();
    setState(() {
      _surah = next;
      _activeAyahIdx = -1;
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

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
        final mode = s.readingMode;
        final showArabic = mode != ReadingDisplayMode.latinOnly;
        final showLatin = mode != ReadingDisplayMode.arabicOnly;
        final showMeaningEffective =
            _showMeaning || mode == ReadingDisplayMode.all;
        final showBasmalah = _surah.number != 1 && _surah.number != 9;
        final isSurahOffline = (s.selectedQariCode == '05' &&
                _bundledHumanSurahs.contains(_surah.number)) ||
            off.isSurahDownloaded(s.selectedQariCode, _surah);

        // Item layout: 0 = header surah, [1 = basmalah], verses..., last = nav surah prev/next
        final headerCount = showBasmalah ? 2 : 1;
        final totalItems = headerCount + _surah.verses.length + 1;

        return SacredLiquidBackground(
          palette: p,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: Text('QS. ${_surah.name}'),
              actions: [
                // Tombol Unduh 1 Surah Offline
                IconButton(
                  tooltip: isSurahOffline
                      ? 'Audio surah sudah tersedia offline'
                      : 'Unduh audio surah ini agar bisa diputar offline',
                  icon: Icon(
                    isSurahOffline
                        ? Icons.offline_pin_rounded
                        : Icons.download_for_offline_outlined,
                    color: isSurahOffline ? p.success : p.gold,
                  ),
                  onPressed: off.isDownloading || isSurahOffline
                      ? null
                      : () async {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Mengunduh audio asli QS. ${_surah.name} untuk mode offline...',
                              ),
                            ),
                          );
                          await off.downloadSurah(s.selectedQariCode, _surah);
                        },
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: p.gold.withValues(alpha: 0.20),
                      ),
                      child: Text(
                        'Juz ${_surah.firstJuz}',
                        style: p.uiStyle(
                          fontSize: 11.5,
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
                // Bar kontrol ringkas (Hanya Putar Suara & Lihat Arti — tampilan Arab/Latin di Setelan)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                  child: LiquidGlassCard(
                    palette: p,
                    blurSigma: s.glassBlur,
                    opacity: s.glassOpacity,
                    borderRadius: 20,
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: LiquidGlassPillButton(
                                label: _isLoadingAudio
                                    ? 'Memuat...'
                                    : _isPlaying
                                        ? 'Jeda Suara'
                                        : 'Putar Suara',
                                sacredIcon: _isPlaying
                                    ? SacredIconType.audioPause
                                    : SacredIconType.audioPlay,
                                palette: p,
                                selected: true,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                onTap: _togglePlay,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: LiquidGlassPillButton(
                                label: showMeaningEffective
                                    ? 'Tutup Arti'
                                    : 'Lihat Arti',
                                sacredIcon: SacredIconType.meaningBook,
                                palette: p,
                                selected: showMeaningEffective,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                onTap: () =>
                                    setState(() => _showMeaning = !_showMeaning),
                              ),
                            ),
                          ],
                        ),
                        // Pita Auto-Follow Pinned saat audio diputar (mengikuti suara & snap kembali bila discroll ke atas)
                        if (_isPlaying && _activeAyahIdx >= 0) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(13),
                              color: p.gold.withValues(alpha: p.isDark ? 0.18 : 0.12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.graphic_eq_rounded,
                                  size: 16,
                                  color: p.gold,
                                ),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    'Mengikuti Suara • Ayat ${_activeAyahIdx + 1} / ${_surah.verseCount}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: p.uiStyle(
                                      fontSize: 11.5,
                                      weight: FontWeight.w700,
                                      color: p.gold,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    setState(
                                      () => _autoFollowVoice = !_autoFollowVoice,
                                    );
                                    if (_autoFollowVoice && _activeAyahIdx >= 0) {
                                      _scrollToVerseIndex(_activeAyahIdx);
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(999),
                                      color: _autoFollowVoice
                                          ? p.accent
                                          : p.glassTint.withValues(alpha: 0.6),
                                    ),
                                    child: Text(
                                      _autoFollowVoice
                                          ? 'Ikuti: Aktif'
                                          : 'Ikuti: Jeda',
                                      style: p.uiStyle(
                                        fontSize: 10.5,
                                        weight: FontWeight.w800,
                                        color: _autoFollowVoice
                                            ? (p.isDark
                                                ? const Color(0xFF06100D)
                                                : Colors.white)
                                            : p.inkSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Virtualized ListView.builder + Auto-Follow pengunci posisi suara ketika discroll ke atas/bawah
                Expanded(
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification is ScrollEndNotification &&
                          !_isProgrammaticScroll &&
                          _isPlaying &&
                          _autoFollowVoice &&
                          _activeAyahIdx >= 0) {
                        // Bila pengguna menggulir ke atas/bawah saat mode Ikuti Suara aktif,
                        // tarik halus kembali mengikuti ayat yang sedang dibaca Qari.
                        Future<void>.delayed(const Duration(milliseconds: 650), () {
                          if (mounted &&
                              _isPlaying &&
                              _autoFollowVoice &&
                              !_isProgrammaticScroll &&
                              _activeAyahIdx >= 0) {
                            _scrollToVerseIndex(_activeAyahIdx);
                          }
                        });
                      }
                      return false;
                    },
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 36),
                      itemCount: totalItems,
                      itemBuilder: (_, idx) {
                        if (idx == 0) {
                          return _MeasureHeight(
                            onMeasured: (h) {
                              _headerTotalHeight =
                                  showBasmalah ? h + 84.0 : h + 12.0;
                            },
                            child: _buildSurahBanner(p, s),
                          );
                        }
                        if (showBasmalah && idx == 1) {
                          return _buildBasmalahCard(p, s);
                        }
                        final verseIdx = idx - headerCount;
                        if (verseIdx == _surah.verses.length) {
                          return _buildSurahNavFooter(p, s);
                        }
                        final verse = _surah.verses[verseIdx];
                        final vKey =
                            _verseKeys.putIfAbsent(verseIdx, () => GlobalKey());
                        return KeyedSubtree(
                          key: vKey,
                          child: _MeasureHeight(
                            onMeasured: (h) => _verseHeights[verseIdx] = h,
                            child: _buildVerseCard(
                              verse: verse,
                              verseIdx: verseIdx,
                              p: p,
                              s: s,
                              showArabic: showArabic,
                              showLatin: showLatin,
                              showMeaning: showMeaningEffective,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSurahBanner(SacredGlassPalette p, AppSettingsController s) {
    return LiquidGlassCard(
      palette: p,
      blurSigma: s.glassBlur,
      opacity: (s.glassOpacity + 0.08).clamp(0.45, 0.86),
      borderRadius: 24,
      accentBorderColor: p.gold.withValues(alpha: 0.72),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              _surah.arabicName,
              style: p.arabicStyle(
                fontSize: 30,
                color: p.gold,
                weight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${_surah.number}. Surah ${_surah.name}',
            style: p.uiStyle(fontSize: 17, weight: FontWeight.w800),
          ),
          const SizedBox(height: 3),
          Text(
            '${_surah.meaning} • ${_surah.verseCount} Ayat • ${_surah.revelationPlace}',
            textAlign: TextAlign.center,
            style: p.uiStyle(fontSize: 12.2, color: p.inkSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            'Ketuk "Tandai Batas" untuk menyimpan progress bacaan, dan ketuk lagi "Tersimpan" untuk membatalkan (Undo).',
            textAlign: TextAlign.center,
            style: p.uiStyle(fontSize: 11.2, color: p.accent, weight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildBasmalahCard(SacredGlassPalette p, AppSettingsController s) {
    return LiquidGlassCard(
      palette: p,
      blurSigma: s.glassBlur,
      opacity: s.glassOpacity,
      borderRadius: 20,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Center(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Text(
            'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ',
            style: p.arabicStyle(
              fontSize: s.arabicFontSize.clamp(24.0, 34.0),
              color: p.gold,
              weight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVerseCard({
    required QuranVerse verse,
    required int verseIdx,
    required SacredGlassPalette p,
    required AppSettingsController s,
    required bool showArabic,
    required bool showLatin,
    required bool showMeaning,
  }) {
    final isPlayingHere = _activeAyahIdx == verseIdx;
    final isLastReadHere = s.hasSavedQuranProgress &&
        s.lastReadSurah == _surah.number &&
        s.lastReadAyah == verse.ayahNumber;
    final isBookmarked = s.isAyahBookmarked(_surah.number, verse.ayahNumber);

    return LiquidGlassCard(
      palette: p,
      blurSigma: s.glassBlur,
      opacity: isPlayingHere
          ? (s.glassOpacity + 0.14).clamp(0.55, 0.90)
          : s.glassOpacity,
      borderRadius: 20,
      useBackdropBlur: false,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      accentBorderColor: isPlayingHere
          ? p.accent
          : isLastReadHere
              ? p.gold
              : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Ayat: Nomor Rub el Hizb + Tombol Putar Ayat + Tandai Batas Baca + Bookmark
          Row(
            children: [
              RubElHizbVerseBadge(number: verse.ayahNumber, palette: p),
              const SizedBox(width: 8),
              if (isLastReadHere)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: p.gold.withValues(alpha: 0.24),
                  ),
                  child: Text(
                    'BATAS BACA',
                    style: p.uiStyle(
                      fontSize: 9.5,
                      weight: FontWeight.w800,
                      color: p.gold,
                    ),
                  ),
                ),
              const Spacer(),
              // Putar mulai ayat ini
              GestureDetector(
                onTap: () => _playFromAyahIndex(verseIdx),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: isPlayingHere
                        ? p.accent.withValues(alpha: 0.28)
                        : p.glassTint.withValues(alpha: p.isDark ? 0.42 : 0.68),
                  ),
                  child: SacredIcon(
                    SacredIconType.audioPlay,
                    size: 13,
                    color: isPlayingHere ? p.gold : p.accent,
                    filled: true,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              // Tandai Batas Bacaan
              GestureDetector(
                onTap: () => _markLastRead(verse),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: isLastReadHere
                        ? p.gold.withValues(alpha: 0.26)
                        : p.accent.withValues(alpha: p.isDark ? 0.20 : 0.12),
                  ),
                  child: Text(
                    isLastReadHere ? 'Tersimpan' : 'Tandai Batas',
                    style: p.uiStyle(
                      fontSize: 10.8,
                      weight: FontWeight.w700,
                      color: isLastReadHere ? p.gold : p.accent,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              // Bookmark Ayat
              GestureDetector(
                onTap: () => s.toggleAyahBookmark(_surah.number, verse.ayahNumber),
                child: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  size: 21,
                  color: isBookmarked ? p.gold : p.inkSecondary,
                ),
              ),
            ],
          ),
          if (showArabic) ...[
            const SizedBox(height: 12),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                verse.arabic,
                style: p.arabicStyle(
                  fontSize: s.arabicFontSize,
                  color: isPlayingHere ? p.gold : p.inkPrimary,
                ),
              ),
            ),
          ],
          if (showLatin && verse.latin.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              verse.latin,
              style: p.uiStyle(
                fontSize: s.latinFontSize,
                weight: FontWeight.w600,
                color: isPlayingHere ? p.accent : p.gold,
                height: 1.55,
              ),
            ),
          ],
          if (showMeaning && verse.translationId.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                color: p.glassTint.withValues(alpha: p.isDark ? 0.34 : 0.62),
              ),
              child: Text(
                verse.translationId,
                style: p.uiStyle(
                  fontSize: (s.latinFontSize - 1).clamp(12.0, 17.5),
                  color: p.inkSecondary,
                  height: 1.55,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSurahNavFooter(SacredGlassPalette p, AppSettingsController s) {
    final prev = _surah.number > 1
        ? QuranOfflineRepository.instance.getSurah(_surah.number - 1)
        : null;
    final next = _surah.number < 114
        ? QuranOfflineRepository.instance.getSurah(_surah.number + 1)
        : null;

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          if (prev != null)
            Expanded(
              child: LiquidGlassCard(
                palette: p,
                blurSigma: s.glassBlur,
                opacity: s.glassOpacity,
                borderRadius: 18,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                onTap: () => _switchSurah(prev.number),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Surah Sebelumnya',
                      style: p.uiStyle(fontSize: 10.5, color: p.inkSecondary),
                    ),
                    Text(
                      '${prev.number}. ${prev.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: p.uiStyle(fontSize: 13, weight: FontWeight.w700, color: p.accent),
                    ),
                  ],
                ),
              ),
            ),
          if (prev != null && next != null) const SizedBox(width: 10),
          if (next != null)
            Expanded(
              child: LiquidGlassCard(
                palette: p,
                blurSigma: s.glassBlur,
                opacity: s.glassOpacity,
                borderRadius: 18,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                onTap: () => _switchSurah(next.number),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Surah Berikutnya',
                      style: p.uiStyle(fontSize: 10.5, color: p.inkSecondary),
                    ),
                    Text(
                      '${next.number}. ${next.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: p.uiStyle(fontSize: 13, weight: FontWeight.w700, color: p.gold),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class RecitationReaderScreen extends StatelessWidget {
  final RecitationItem item;
  final AppSettingsController settings;

  const RecitationReaderScreen({
    super.key,
    required this.item,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final p = settings.palette;
        return SacredLiquidBackground(
          palette: p,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(title: Text(item.title)),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
              children: [
                if (item.sourceNote != null && item.sourceNote!.isNotEmpty) ...[
                  LiquidGlassCard(
                    palette: p,
                    blurSigma: settings.glassBlur,
                    opacity: settings.glassOpacity,
                    borderRadius: 20,
                    padding: const EdgeInsets.all(14),
                    accentBorderColor: p.gold.withValues(alpha: 0.7),
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SacredIcon(
                          SacredIconType.khatamStar,
                          size: 17,
                          color: p.gold,
                          filled: true,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item.sourceNote!,
                            style: p.uiStyle(
                              fontSize: 12.2,
                              color: p.inkSecondary,
                              height: 1.48,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                VoLyricPlayerCard(
                  recitation: item,
                  settings: settings,
                  palette: p,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Widget ringan untuk mencatat tinggi aktual tiap kartu ayat demi akurasi auto-follow scroll.
class _MeasureHeight extends StatefulWidget {
  final Widget child;
  final ValueChanged<double> onMeasured;

  const _MeasureHeight({
    required this.child,
    required this.onMeasured,
  });

  @override
  State<_MeasureHeight> createState() => _MeasureHeightState();
}

class _MeasureHeightState extends State<_MeasureHeight> {
  @override
  void initState() {
    super.initState();
    _scheduleMeasure();
  }

  @override
  void didUpdateWidget(covariant _MeasureHeight oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scheduleMeasure();
  }

  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final rb = context.findRenderObject();
      if (rb is RenderBox && rb.hasSize && rb.size.height > 0) {
        widget.onMeasured(rb.size.height);
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
