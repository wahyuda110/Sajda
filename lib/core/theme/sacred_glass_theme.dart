import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// 13 Pilihan Tema Ilustrasi Islami HD Kurasi Pengguna (Gelap & Terang).
enum IslamicThemePreset {
  masjidMalamHilal, // 1. Masjid Malam Hilal (Default Gelap)
  kaabahSiang, // 2. Ka'bah Siang Cerah (Default Terang)
  kaabahFajar, // 3. Ka'bah Fajar Emas (Terang)
  kaabahSenja, // 4. Ka'bah Senja Matahari (Gelap/Senja)
  kafilahSenja, // 5. Kafilah Senja Periwinkle (Terang Lembut)
  lembahKabutMalam, // 6. Masjid Lembah Kabut Malam (Gelap)
  masjidPurnama, // 7. Masjid Purnama Malam (Gelap)
  mandalaKaligrafi, // 8. Mandala Kaligrafi Langit Malam (Gelap)
  lenteraTahajud, // 9. Sajadah & Lentera Tahajud (Gelap)
  bintangSubuh, // 10. Bintang Padang Pasir Subuh (Gelap)
  mihrabBiruPurnama, // 11. Mihrab Biru & Purnama (Gelap)
  masjidMaghribHilal, // 12. Masjid Maghrib Hilal (Gelap)
  menaraFajarSabit, // 13. Menara Fajar & Sabit Bintang (Gelap)
}

class IslamicThemeMeta {
  final IslamicThemePreset preset;
  final String name;
  final String subtitle;
  final String sceneLabel;
  final String categoryBadge; // "Ka'bah & Haramain" | "Malam & Hilal" | "Senja & Fajar"
  final String assetPath;
  final bool isDark;
  final List<Color> previewSwatches;

  const IslamicThemeMeta({
    required this.preset,
    required this.name,
    required this.subtitle,
    required this.sceneLabel,
    required this.categoryBadge,
    required this.assetPath,
    required this.isDark,
    required this.previewSwatches,
  });
}

const List<IslamicThemeMeta> kIslamicThemeCatalog = [
  IslamicThemeMeta(
    preset: IslamicThemePreset.masjidMalamHilal,
    name: 'Masjid Malam Hilal',
    subtitle: 'Gelap • Kubah Biru Malam, Cahaya Menara & Bulan Sabit',
    sceneLabel: 'Malam Hilal',
    categoryBadge: 'Malam & Hilal',
    assetPath: 'assets/images/themes/masjid_malam_hilal.jpg',
    isDark: true,
    previewSwatches: [Color(0xFF0A162B), Color(0xFF6BC2FF), Color(0xFFF6CE76)],
  ),
  IslamicThemeMeta(
    preset: IslamicThemePreset.kaabahSiang,
    name: 'Ka\'bah Siang Cerah',
    subtitle: 'Terang • Ilustrasi Masjidil Haram & Menara Zamzam Siang',
    sceneLabel: 'Ka\'bah Siang',
    categoryBadge: 'Ka\'bah & Haramain',
    assetPath: 'assets/images/themes/kaabah_siang.jpg',
    isDark: false,
    previewSwatches: [Color(0xFFF4F7FC), Color(0xFF1A568C), Color(0xFFC08A28)],
  ),
  IslamicThemeMeta(
    preset: IslamicThemePreset.kaabahFajar,
    name: 'Ka\'bah Fajar Emas',
    subtitle: 'Terang • Sinar Matahari Pagi Menyapa Pelataran Ka\'bah',
    sceneLabel: 'Ka\'bah Fajar',
    categoryBadge: 'Ka\'bah & Haramain',
    assetPath: 'assets/images/themes/kaabah_fajar.jpg',
    isDark: false,
    previewSwatches: [Color(0xFFFBF5E8), Color(0xFF9C5F1C), Color(0xFFC58C2A)],
  ),
  IslamicThemeMeta(
    preset: IslamicThemePreset.kaabahSenja,
    name: 'Ka\'bah Senja Matahari',
    subtitle: 'Gelap • Cahaya Matahari Terbenam di Atas Baitullah',
    sceneLabel: 'Ka\'bah Senja',
    categoryBadge: 'Ka\'bah & Haramain',
    assetPath: 'assets/images/themes/kaabah_senja.jpg',
    isDark: true,
    previewSwatches: [Color(0xFF1C1317), Color(0xFFFFB56B), Color(0xFFF5D07B)],
  ),
  IslamicThemeMeta(
    preset: IslamicThemePreset.kafilahSenja,
    name: 'Kafilah Senja Periwinkle',
    subtitle: 'Terang • Siluet Masjid & Kafilah di Langit Ungu Teduh',
    sceneLabel: 'Kafilah Senja',
    categoryBadge: 'Senja & Fajar',
    assetPath: 'assets/images/themes/kafilah_senja.jpg',
    isDark: false,
    previewSwatches: [Color(0xFFEEEFF9), Color(0xFF434C92), Color(0xFF7B63B8)],
  ),
  IslamicThemeMeta(
    preset: IslamicThemePreset.lembahKabutMalam,
    name: 'Lembah Kabut Malam',
    subtitle: 'Gelap • Siluet Masjid Berkabut di Bawah Sabit Malam',
    sceneLabel: 'Lembah Kabut',
    categoryBadge: 'Malam & Hilal',
    assetPath: 'assets/images/themes/lembah_kabut_malam.jpg',
    isDark: true,
    previewSwatches: [Color(0xFF0A1727), Color(0xFF7EC5E8), Color(0xFFEBD28F)],
  ),
  IslamicThemeMeta(
    preset: IslamicThemePreset.masjidPurnama,
    name: 'Masjid Purnama Malam',
    subtitle: 'Gelap • Bulan Purnama Bercahaya di Atas Kubah Masjid',
    sceneLabel: 'Purnama Malam',
    categoryBadge: 'Malam & Hilal',
    assetPath: 'assets/images/themes/masjid_purnama.jpg',
    isDark: true,
    previewSwatches: [Color(0xFF081220), Color(0xFF78B7FF), Color(0xFFF7E4A6)],
  ),
  IslamicThemeMeta(
    preset: IslamicThemePreset.mandalaKaligrafi,
    name: 'Mandala Kaligrafi Malam',
    subtitle: 'Gelap • Ornamen Kaligrafi Emas & Langit Berbintang',
    sceneLabel: 'Mandala Emas',
    categoryBadge: 'Malam & Hilal',
    assetPath: 'assets/images/themes/mandala_kaligrafi.jpg',
    isDark: true,
    previewSwatches: [Color(0xFF071126), Color(0xFF66B3FF), Color(0xFFF2C864)],
  ),
  IslamicThemeMeta(
    preset: IslamicThemePreset.lenteraTahajud,
    name: 'Sajadah & Lentera Tahajud',
    subtitle: 'Gelap • Cahaya Lentera Hangat di Ruang Ibadah Malam',
    sceneLabel: 'Tahajud',
    categoryBadge: 'Malam & Hilal',
    assetPath: 'assets/images/themes/lentera_tahajud.jpg',
    isDark: true,
    previewSwatches: [Color(0xFF0C1624), Color(0xFF6CC9E0), Color(0xFFF6C673)],
  ),
  IslamicThemeMeta(
    preset: IslamicThemePreset.bintangSubuh,
    name: 'Bintang Padang Pasir Subuh',
    subtitle: 'Gelap • Langit Berbintang & Ufuk Biru Fajar Subuh',
    sceneLabel: 'Ufuk Subuh',
    categoryBadge: 'Senja & Fajar',
    assetPath: 'assets/images/themes/bintang_subuh.jpg',
    isDark: true,
    previewSwatches: [Color(0xFF06112A), Color(0xFF47DBFF), Color(0xFFAAD9FF)],
  ),
  IslamicThemeMeta(
    preset: IslamicThemePreset.mihrabBiruPurnama,
    name: 'Mihrab Biru & Purnama',
    subtitle: 'Gelap • Lengkung Mihrab Kobalt & Cahaya Bulan Purnama',
    sceneLabel: 'Mihrab Kobalt',
    categoryBadge: 'Malam & Hilal',
    assetPath: 'assets/images/themes/mihrab_biru_purnama.jpg',
    isDark: true,
    previewSwatches: [Color(0xFF09152B), Color(0xFF72B5FF), Color(0xFFF2D68A)],
  ),
  IslamicThemeMeta(
    preset: IslamicThemePreset.masjidMaghribHilal,
    name: 'Masjid Maghrib Hilal',
    subtitle: 'Gelap • Senja Jingga Keemasan & Bulan Sabit Maghrib',
    sceneLabel: 'Senja Maghrib',
    categoryBadge: 'Senja & Fajar',
    assetPath: 'assets/images/themes/masjid_maghrib_hilal.jpg',
    isDark: true,
    previewSwatches: [Color(0xFF1A1118), Color(0xFFFFAE6B), Color(0xFFF7D57E)],
  ),
  IslamicThemeMeta(
    preset: IslamicThemePreset.menaraFajarSabit,
    name: 'Menara Fajar & Sabit Bintang',
    subtitle: 'Gelap • Siluet Menara Masjid di Langit Fajar Indigo-Koral',
    sceneLabel: 'Menara Fajar',
    categoryBadge: 'Senja & Fajar',
    assetPath: 'assets/images/themes/menara_fajar_sabit.jpg',
    isDark: true,
    previewSwatches: [Color(0xFF111226), Color(0xFFFF9A8B), Color(0xFFF7D68C)],
  ),
];

class SacredGlassPalette {
  final IslamicThemePreset preset;
  final String backgroundAsset;
  final bool isDark;
  final Color canvasTop;
  final Color canvasBottom;
  final Color orbPrimary;
  final Color orbSecondary;
  final Color glassTint;
  final Color rimBright;
  final Color rimSide;
  final Color rimBottom;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color accent;
  final Color gold;
  final Color patternStroke;
  final Color success;
  final Color warning;

  const SacredGlassPalette({
    required this.preset,
    required this.backgroundAsset,
    required this.isDark,
    required this.canvasTop,
    required this.canvasBottom,
    required this.orbPrimary,
    required this.orbSecondary,
    required this.glassTint,
    required this.rimBright,
    required this.rimSide,
    required this.rimBottom,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.accent,
    required this.gold,
    required this.patternStroke,
    required this.success,
    required this.warning,
  });

  /// Nuansa warna ikon primer, sekunder & redup yang otomatis menyelaraskan diri
  /// dengan palet lukisan latar belakang tema aktif.
  Color get iconPrimary => accent;
  Color get iconSecondary => gold;
  Color get iconMuted => Color.lerp(inkSecondary, accent, isDark ? 0.46 : 0.38)!;
  Color get iconBadgeBg =>
      Color.lerp(accent, gold, 0.30)!.withValues(alpha: isDark ? 0.22 : 0.13);

  static SacredGlassPalette fromPreset(IslamicThemePreset preset) {
    final meta = kIslamicThemeCatalog.firstWhere(
      (m) => m.preset == preset,
      orElse: () => kIslamicThemeCatalog.first,
    );

    if (meta.isDark) {
      final base = meta.previewSwatches[0];
      final accent = meta.previewSwatches[1];
      final secondary = meta.previewSwatches[2];

      return SacredGlassPalette(
        preset: preset,
        backgroundAsset: meta.assetPath,
        isDark: true,
        canvasTop: base,
        canvasBottom: Color.lerp(base, const Color(0xFF070A10), 0.35)!,
        orbPrimary: accent.withValues(alpha: 0.24),
        orbSecondary: secondary.withValues(alpha: 0.20),
        // Kaca kristal gelap iPhone iOS 26 (jernih dengan highlight spekular tajam)
        glassTint: Color.lerp(const Color(0xFF0E1420), base, 0.24)!,
        rimBright: Colors.white.withValues(alpha: 0.42),
        rimSide: Colors.white.withValues(alpha: 0.16),
        rimBottom: Colors.white.withValues(alpha: 0.14),
        inkPrimary: const Color(0xFFF8FAFC),
        inkSecondary: const Color(0xFFC2CAD6),
        accent: accent,
        gold: secondary,
        patternStroke: Colors.white.withValues(alpha: 0.05),
        success: const Color(0xFF43C988),
        warning: const Color(0xFFEBA848),
      );
    } else {
      final paper = meta.previewSwatches[0];
      final accent = meta.previewSwatches[1];
      final secondary = meta.previewSwatches[2];

      return SacredGlassPalette(
        preset: preset,
        backgroundAsset: meta.assetPath,
        isDark: false,
        canvasTop: paper,
        canvasBottom: Color.lerp(paper, const Color(0xFFECEAE4), 0.30)!,
        orbPrimary: accent.withValues(alpha: 0.12),
        orbSecondary: secondary.withValues(alpha: 0.14),
        // Kaca embun kristal putih iPhone iOS 26
        glassTint: Color.lerp(const Color(0xFFFFFFFF), paper, 0.14)!,
        rimBright: Colors.white.withValues(alpha: 0.96),
        rimSide: Colors.white.withValues(alpha: 0.62),
        rimBottom: Colors.black.withValues(alpha: 0.08),
        inkPrimary: const Color(0xFF111722),
        inkSecondary: const Color(0xFF495466),
        accent: accent,
        gold: secondary,
        patternStroke: Colors.black.withValues(alpha: 0.04),
        success: const Color(0xFF167B4E),
        warning: const Color(0xFFBD6E1A),
      );
    }
  }

  TextStyle arabicStyle({
    double fontSize = 30,
    Color? color,
    FontWeight weight = FontWeight.w600,
  }) {
    return GoogleFonts.amiri(
      fontSize: fontSize,
      height: 1.95,
      color: color ?? inkPrimary,
      fontWeight: weight,
    );
  }

  TextStyle uiStyle({
    double fontSize = 14,
    Color? color,
    FontWeight weight = FontWeight.w500,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      color: color ?? inkPrimary,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  ThemeData buildThemeData() {
    final base = isDark
        ? ThemeData.dark(useMaterial3: true)
        : ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: canvasTop,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: accent,
        onPrimary: isDark ? const Color(0xFF06100D) : Colors.white,
        secondary: gold,
        onSecondary: const Color(0xFF161A18),
        error: const Color(0xFFC94A4A),
        onError: Colors.white,
        surface: glassTint,
        onSurface: inkPrimary,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
        bodyColor: inkPrimary,
        displayColor: inkPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: inkPrimary,
        iconTheme: IconThemeData(color: iconPrimary),
        titleTextStyle: uiStyle(fontSize: 17.5, weight: FontWeight.w700),
      ),
      iconTheme: IconThemeData(color: iconPrimary),
      cardTheme: CardThemeData(
        color: glassTint.withValues(alpha: 0.5),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accent,
        inactiveTrackColor: inkSecondary.withValues(alpha: 0.22),
        thumbColor: gold,
        overlayColor: gold.withValues(alpha: 0.16),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return inkSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accent;
          return inkSecondary.withValues(alpha: 0.25);
        }),
      ),
    );
  }
}
