import 'package:flutter/material.dart';

import '../../core/theme/app_settings_controller.dart';
import '../../core/theme/sacred_glass_theme.dart';
import '../../core/widgets/liquid_glass_widgets.dart';
import '../../core/widgets/sacred_icons.dart';
import '../../data/models/islamic_content_models.dart';

/// Onboarding awal — mengisi Nama Panggilan, Wilayah, dan memilih salah satu dari 5 Tema Islami.
class OnboardingScreen extends StatefulWidget {
  final AppSettingsController settings;
  final SacredGlassPalette palette;

  const OnboardingScreen({
    super.key,
    required this.settings,
    required this.palette,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController _nameController = TextEditingController();
  String? _nameError;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final entered = _nameController.text.trim();
    if (entered.isEmpty) {
      setState(() {
        _nameError = 'Mohon isi nama panggilan Anda terlebih dahulu.';
      });
      return;
    }
    await widget.settings.completeOnboarding(name: entered);
  }

  void _openCityPicker() {
    final p = widget.palette;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          maxChildSize: 0.88,
          minChildSize: 0.45,
          builder: (_, scrollCtrl) {
            return LiquidGlassCard(
              palette: p,
              blurSigma: widget.settings.glassBlur,
              opacity: 0.92,
              borderRadius: 28,
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        color: p.inkSecondary.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Pilih Wilayah Jadwal Sholat',
                    style: p.uiStyle(fontSize: 16, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollCtrl,
                      itemCount: kIndonesianCities.length,
                      separatorBuilder: (_, _) => Divider(
                        color: p.inkSecondary.withValues(alpha: 0.12),
                        height: 1,
                      ),
                      itemBuilder: (_, idx) {
                        final city = kIndonesianCities[idx];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                          title: Text(
                            city.name,
                            style: p.uiStyle(fontSize: 14, weight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${city.province} • ${city.timezoneLabel}',
                            style: p.uiStyle(fontSize: 12, color: p.inkSecondary),
                          ),
                          trailing: Icon(Icons.chevron_right_rounded, color: p.accent),
                          onTap: () async {
                            await widget.settings.selectManualCity(city);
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

    return SacredLiquidBackground(
      palette: p,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: LiquidGlassCard(
                    palette: p,
                    blurSigma: s.glassBlur,
                    opacity: s.glassOpacity,
                    borderRadius: 28,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    accentBorderColor: p.gold,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: p.iconBadgeBg,
                            border: Border.all(
                              color: p.iconSecondary.withValues(alpha: 0.45),
                            ),
                          ),
                          child: SacredIcon(
                            SacredIconType.kaabah,
                            size: 28,
                            color: p.iconSecondary,
                            fillAccent: p.iconPrimary,
                            filled: true,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(
                            'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ',
                            style: p.arabicStyle(
                              fontSize: 25,
                              color: p.iconSecondary,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'SAJDA • SHOLAT, AL-QUR\'AN & DZIKIR',
                          style: p.uiStyle(
                            fontSize: 10.8,
                            weight: FontWeight.w800,
                            letterSpacing: 1.4,
                            color: p.iconPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Assalamu\'alaikum,\nSelamat Datang di Sajda',
                  textAlign: TextAlign.center,
                  style: p.uiStyle(
                    fontSize: 25,
                    weight: FontWeight.w800,
                    height: 1.24,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tuntunan sholat 5 waktu, Al-Qur\'an 30 Juz & simpan progress bacaan, kalender Islam Indonesia, adzan pengingat, dan dzikir tasbih.',
                  textAlign: TextAlign.center,
                  style: p.uiStyle(
                    fontSize: 13.2,
                    color: p.inkSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),

                LiquidGlassCard(
                  palette: p,
                  blurSigma: s.glassBlur,
                  opacity: s.glassOpacity,
                  borderRadius: 26,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SacredIcon(SacredIconType.mihrab, size: 20, color: p.accent, filled: true),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Siapa nama panggilan Anda?',
                              style: p.uiStyle(fontSize: 14.5, weight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        style: p.uiStyle(fontSize: 15, weight: FontWeight.w600),
                        onChanged: (_) {
                          if (_nameError != null) setState(() => _nameError = null);
                        },
                        decoration: InputDecoration(
                          hintText: 'Contoh: Ahmad, Aisyah, Fajar...',
                          hintStyle: p.uiStyle(
                            fontSize: 14,
                            color: p.inkSecondary.withValues(alpha: 0.7),
                          ),
                          filled: true,
                          fillColor: p.glassTint.withValues(alpha: p.isDark ? 0.45 : 0.72),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: p.accent.withValues(alpha: 0.35)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: p.rimBright.withValues(alpha: p.isDark ? 0.25 : 0.9),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: p.accent, width: 1.5),
                          ),
                          errorText: _nameError,
                        ),
                      ),
                      const SizedBox(height: 18),

                      Row(
                        children: [
                          SacredIcon(SacredIconType.qiblaPin, size: 20, color: p.accent, filled: true),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Wilayah Jadwal Sholat (Syafi\'i)',
                              style: p.uiStyle(fontSize: 14, weight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: p.accent.withValues(alpha: p.isDark ? 0.16 : 0.08),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.regionName,
                              style: p.uiStyle(fontSize: 13.5, weight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                LiquidGlassPillButton(
                                  label: s.isDetectingLocation ? 'Mencari...' : 'Deteksi GPS',
                                  sacredIcon: SacredIconType.qiblaPin,
                                  palette: p,
                                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                                  onTap: () => s.detectGpsLocation(),
                                ),
                                LiquidGlassPillButton(
                                  label: 'Pilih Kota',
                                  palette: p,
                                  selected: true,
                                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                                  onTap: _openCityPicker,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (s.locationError != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          s.locationError!,
                          style: p.uiStyle(fontSize: 11.5, color: p.warning),
                        ),
                      ],
                      const SizedBox(height: 18),

                      Row(
                        children: [
                          SacredIcon(SacredIconType.khatamStar, size: 20, color: p.gold, filled: true),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Pilih Tema Lukisan & Ilustrasi Islam (16 Pilihan)',
                              style: p.uiStyle(fontSize: 14, weight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 106,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: kIslamicThemeCatalog.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 9),
                          itemBuilder: (_, idx) {
                            final meta = kIslamicThemeCatalog[idx];
                            final selected = s.themePreset == meta.preset;
                            return GestureDetector(
                              onTap: () => s.setThemePreset(meta.preset),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                width: 122,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: selected
                                        ? p.gold
                                        : p.rimBright.withValues(alpha: p.isDark ? 0.25 : 0.8),
                                    width: selected ? 2.0 : 1.0,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(14.5),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.asset(
                                        meta.assetPath,
                                        fit: BoxFit.cover,
                                      ),
                                      DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.black.withValues(alpha: 0.15),
                                              Colors.black.withValues(alpha: 0.78),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        left: 7,
                                        right: 7,
                                        bottom: 7,
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              meta.categoryBadge,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: p.uiStyle(
                                                fontSize: 8.5,
                                                weight: FontWeight.w700,
                                                color: p.gold,
                                              ),
                                            ),
                                            Text(
                                              meta.name,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: p.uiStyle(
                                                fontSize: 10.5,
                                                weight: FontWeight.w700,
                                                color: Colors.white,
                                                height: 1.2,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                GestureDetector(
                  onTap: _submit,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [p.accent, p.gold],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: p.accent.withValues(alpha: 0.34),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Mulai Belajar Sholat',
                          style: p.uiStyle(
                            fontSize: 15.5,
                            weight: FontWeight.w700,
                            color: p.isDark ? const Color(0xFF06100D) : Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 20,
                          color: p.isDark ? const Color(0xFF06100D) : Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
