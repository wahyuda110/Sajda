import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/services/haptic_and_reminder_service.dart';
import '../../core/theme/app_settings_controller.dart';
import '../../core/theme/sacred_glass_theme.dart';
import '../../core/widgets/liquid_glass_widgets.dart';
import '../../core/widgets/sacred_icons.dart';
import '../../data/dzikir_data.dart';
import '../../data/models/islamic_content_models.dart';

/// Katalog 6 Material Bola Tasbih 3D HD Fotorealistis (Bisa Diganti Live).
class TasbihBeadStyle {
  final String id;
  final String name;
  final String materialNote;
  final String assetPath;
  final Color cordColor;
  final Color glowColor;

  const TasbihBeadStyle({
    required this.id,
    required this.name,
    required this.materialNote,
    required this.assetPath,
    required this.cordColor,
    required this.glowColor,
  });
}

const List<TasbihBeadStyle> kTasbihBeadStyles = [
  TasbihBeadStyle(
    id: 'zamrud',
    name: 'Zamrud',
    materialNote: 'Giok Kristal & Emas 24K',
    assetPath: 'assets/images/tasbih3d/bead_zamrud.png',
    cordColor: Color(0xFFD4B05E),
    glowColor: Color(0xFF39C985),
  ),
  TasbihBeadStyle(
    id: 'kokka',
    name: 'Kayu Kokka',
    materialNote: 'Kayu Kokka & Gaharu Alami',
    assetPath: 'assets/images/tasbih3d/bead_kokka.png',
    cordColor: Color(0xFFC59B5F),
    glowColor: Color(0xFFD98B48),
  ),
  TasbihBeadStyle(
    id: 'mutiara',
    name: 'Mutiara',
    materialNote: 'Mutiara Kilau Haramain',
    assetPath: 'assets/images/tasbih3d/bead_mutiara.png',
    cordColor: Color(0xFFE7D3A3),
    glowColor: Color(0xFFF6E7CA),
  ),
  TasbihBeadStyle(
    id: 'safir',
    name: 'Safir Malam',
    materialNote: 'Kristal Safir Biru Tua',
    assetPath: 'assets/images/tasbih3d/bead_safir.png',
    cordColor: Color(0xFF9EBBE8),
    glowColor: Color(0xFF5FA8FF),
  ),
  TasbihBeadStyle(
    id: 'onyx',
    name: 'Onyx Emas',
    materialNote: 'Batu Hitam & Cincin Emas',
    assetPath: 'assets/images/tasbih3d/bead_onyx.png',
    cordColor: Color(0xFFE8C163),
    glowColor: Color(0xFFF3C65F),
  ),
  TasbihBeadStyle(
    id: 'ambar',
    name: 'Ambar',
    materialNote: 'Batu Ambar Madu Madinah',
    assetPath: 'assets/images/tasbih3d/bead_ambar.png',
    cordColor: Color(0xFFE5B45D),
    glowColor: Color(0xFFFFB84C),
  ),
];

/// Fitur Dzikir & Tasbih 3D HD Interaktif:
/// - Bola tasbih 3D nyata di atas tali melengkung dengan perspektif kedalaman & geser-turun fisik
/// - 6 pilihan material bola tasbih 3D HD (Zamrud, Kayu Kokka, Mutiara, Safir, Onyx Emas, Ambar)
/// - Getaran haptic realistis seperti gesekan butir tasbih asli.
class DzikirScreen extends StatefulWidget {
  final AppSettingsController settings;
  final SacredGlassPalette palette;

  const DzikirScreen({
    super.key,
    required this.settings,
    required this.palette,
  });

  @override
  State<DzikirScreen> createState() => _DzikirScreenState();
}

class _DzikirScreenState extends State<DzikirScreen>
    with TickerProviderStateMixin {
  int _selectedIdx = 2; // Tasbih Subhanallah 33x
  int _count = 0;
  int _totalSessionCount = 0;
  bool _autoAdvance = true;

  double _dragOffset = 0.0;
  bool _isDraggingBead = false;

  late final AnimationController _slideCtrl;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  DzikirItem get _current => kDzikirItems[_selectedIdx];

  TasbihBeadStyle get _activeBeadStyle {
    final id = widget.settings.tasbihBeadStyle;
    return kTasbihBeadStyles.firstWhere(
      (b) => b.id == id,
      orElse: () => kTasbihBeadStyles.first,
    );
  }

  Future<void> _advanceBead() async {
    _slideCtrl.forward(from: 0.0);
    _pulseCtrl.forward(from: 0.0);

    final nextCount = _count + 1;
    final reachedTarget = nextCount >= _current.targetCount;

    if (reachedTarget) {
      await HapticAndReminderService.instance
          .triggerTasbihMilestone(widget.settings.hapticLevel);
    } else {
      await HapticAndReminderService.instance
          .triggerTasbihTick(widget.settings.hapticLevel);
    }

    if (!mounted) return;
    setState(() {
      _totalSessionCount++;
      if (reachedTarget) {
        if (_autoAdvance && _selectedIdx < kDzikirItems.length - 1) {
          _selectedIdx++;
          _count = 0;
        } else {
          _count = nextCount;
        }
      } else {
        _count = nextCount;
      }
    });
  }

  void _selectDzikir(int index) {
    setState(() {
      _selectedIdx = index;
      _count = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = widget.settings;
    final beadStyle = _activeBeadStyle;
    final seg = _current.recitation.segments.first;
    final mode = s.readingMode;
    final showArabic = mode != ReadingDisplayMode.latinOnly;
    final showLatin = mode != ReadingDisplayMode.arabicOnly;
    final showMeaning = mode == ReadingDisplayMode.all;
    final progress = (_count / _current.targetCount).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 112),
      children: [
        // Header Dzikir
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dzikir & Tasbih 3D',
                    style: p.uiStyle(fontSize: 22, weight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Geser bola tasbih ke bawah atau ketuk seperti tasbih asli',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: p.uiStyle(fontSize: 11.6, color: p.inkSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: p.iconBadgeBg,
              ),
              child: Text(
                '$_totalSessionCount dzikir',
                style: p.uiStyle(
                  fontSize: 11.8,
                  weight: FontWeight.w700,
                  color: p.iconPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 11),

        // Strip pilihan bacaan wirid
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: kDzikirItems.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (_, idx) {
              final item = kDzikirItems[idx];
              return LiquidGlassPillButton(
                label: _shortDzikirLabel(item),
                palette: p,
                selected: idx == _selectedIdx,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                onTap: () => _selectDzikir(idx),
              );
            },
          ),
        ),
        const SizedBox(height: 11),

        // Kartu Bacaan Dzikir (Ringkas agar Panggung 3D & Pemilih Bola 3D langsung terlihat!)
        LiquidGlassCard(
          palette: p,
          blurSigma: s.glassBlur,
          opacity: s.glassOpacity,
          borderRadius: 20,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _current.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: p.uiStyle(
                        fontSize: 12.2,
                        weight: FontWeight.w700,
                        color: p.iconPrimary,
                      ),
                    ),
                  ),
                  Text(
                    'Target ${_current.targetCount}×',
                    style: p.uiStyle(
                      fontSize: 11.2,
                      weight: FontWeight.w700,
                      color: p.iconSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              if (showArabic)
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    seg.arabic,
                    textAlign: TextAlign.center,
                    style: p.arabicStyle(
                      fontSize: s.arabicFontSize.clamp(22.0, 30.0),
                      weight: FontWeight.w700,
                    ).copyWith(height: 1.55),
                  ),
                ),
              if (showLatin) ...[
                const SizedBox(height: 2),
                Text(
                  seg.latin,
                  textAlign: TextAlign.center,
                  style: p.uiStyle(
                    fontSize: (s.latinFontSize - 0.5).clamp(12.5, 17.0),
                    weight: FontWeight.w600,
                    color: p.inkPrimary,
                  ),
                ),
              ],
              if (showMeaning) ...[
                const SizedBox(height: 3),
                Text(
                  seg.meaning,
                  textAlign: TextAlign.center,
                  style: p.uiStyle(
                    fontSize: 11.4,
                    color: p.inkSecondary,
                    height: 1.38,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Panggung Interaktif Tasbih 3D HD Nyata (Geser Turun atau Ketuk!)
        _buildInteractive3DTasbihStage(p, s, beadStyle, progress),
        const SizedBox(height: 10),

        // Pemilih 6 Material Bola Dzikir 3D HD (Langsung Terlihat Tanpa Scroll!)
        LiquidGlassCard(
          palette: p,
          blurSigma: s.glassBlur,
          opacity: s.glassOpacity,
          borderRadius: 20,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset(
                    beadStyle.assetPath,
                    width: 20,
                    height: 20,
                    filterQuality: FilterQuality.high,
                    cacheWidth: 96,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Model Bola Dzikir 3D',
                      style: p.uiStyle(fontSize: 12.6, weight: FontWeight.w800),
                    ),
                  ),
                  Text(
                    beadStyle.materialNote,
                    style: p.uiStyle(
                      fontSize: 10.2,
                      weight: FontWeight.w600,
                      color: p.iconSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 74,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: kTasbihBeadStyles.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    final style = kTasbihBeadStyles[idx];
                    final selected = style.id == beadStyle.id;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () async {
                        await s.setTasbihBeadStyle(style.id);
                        await HapticAndReminderService.instance
                            .triggerTasbihTick(s.hapticLevel);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        width: 78,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: selected
                              ? LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    style.glowColor.withValues(
                                      alpha: p.isDark ? 0.30 : 0.22,
                                    ),
                                    p.glassTint.withValues(
                                      alpha: p.isDark ? 0.50 : 0.78,
                                    ),
                                  ],
                                )
                              : LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: p.isDark
                                      ? [
                                          Colors.white.withValues(alpha: 0.09),
                                          Colors.white.withValues(alpha: 0.03),
                                        ]
                                      : [
                                          Colors.white.withValues(alpha: 0.72),
                                          Colors.white.withValues(alpha: 0.45),
                                        ],
                                ),
                          border: Border.all(
                            color: selected
                                ? p.gold
                                : Colors.white.withValues(
                                    alpha: p.isDark ? 0.16 : 0.70,
                                  ),
                            width: selected ? 1.5 : 0.9,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: style.glowColor.withValues(
                                      alpha: selected ? 0.42 : 0.18,
                                    ),
                                    blurRadius: selected ? 10 : 5,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Image.asset(
                                style.assetPath,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high,
                                cacheWidth: 128,
                                isAntiAlias: true,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              style.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: p.uiStyle(
                                fontSize: 10.2,
                                weight: selected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: selected
                                    ? (p.isDark ? p.gold : p.inkPrimary)
                                    : p.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Pengaturan Getaran & Reset
        LiquidGlassCard(
          palette: p,
          blurSigma: s.glassBlur,
          opacity: s.glassOpacity,
          borderRadius: 22,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SacredIcon(
                    SacredIconType.tasbih,
                    size: 19,
                    color: p.accent,
                    filled: true,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Kekuatan Getaran Tasbih',
                      style: p.uiStyle(fontSize: 13, weight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _hapticBtn('Halus', HapticLevel.soft, p, s),
                  _hapticBtn('Sedang', HapticLevel.medium, p, s),
                  _hapticBtn('Kuat', HapticLevel.strong, p, s),
                  _hapticBtn('Senyap', HapticLevel.off, p, s),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(
                        'Otomatis lanjut ke wirid berikutnya',
                        style: p.uiStyle(fontSize: 12.5, weight: FontWeight.w600),
                      ),
                      value: _autoAdvance,
                      onChanged: (v) => setState(() => _autoAdvance = v),
                    ),
                  ),
                  LiquidGlassPillButton(
                    label: 'Reset',
                    icon: Icons.refresh_rounded,
                    palette: p,
                    onTap: () => setState(() => _count = 0),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInteractive3DTasbihStage(
    SacredGlassPalette p,
    AppSettingsController s,
    TasbihBeadStyle beadStyle,
    double progress,
  ) {
    return LiquidGlassCard(
      palette: p,
      blurSigma: s.glassBlur,
      opacity: s.glassOpacity,
      borderRadius: 28,
      elevated: true,
      accentBorderColor: beadStyle.glowColor.withValues(alpha: 0.65),
      padding: EdgeInsets.zero,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _advanceBead,
        onVerticalDragStart: (_) {
          setState(() {
            _isDraggingBead = true;
            _dragOffset = 0.0;
          });
        },
        onVerticalDragUpdate: (details) {
          if (details.delta.dy > 0) {
            setState(() {
              _dragOffset = (_dragOffset + details.delta.dy).clamp(0.0, 56.0);
            });
          }
        },
        onVerticalDragEnd: (details) {
          final pulledEnough =
              _dragOffset >= 18.0 || (details.primaryVelocity ?? 0) > 160;
          setState(() {
            _isDraggingBead = false;
            _dragOffset = 0.0;
          });
          if (pulledEnough) {
            _advanceBead();
          }
        },
        child: SizedBox(
          height: 226,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stageW = constraints.maxWidth;
              final stageH = constraints.maxHeight;
              return Stack(
                children: [
                  // 1. Pendar cahaya lembut di belakang bola aktif
                  Positioned(
                    right: stageW * 0.08,
                    top: stageH * 0.16,
                    child: IgnorePointer(
                      child: Container(
                        width: 170,
                        height: 170,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              beadStyle.glowColor.withValues(
                                alpha: p.isDark ? 0.28 : 0.20,
                              ),
                              beadStyle.glowColor.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 2. Tali Tasbih 3D Melengkung + 7 Bola Tasbih 3D Perspektif
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_slideCtrl, _pulseCtrl]),
                      builder: (context, _) {
                        // Nilai geser halus (0.0 -> 1.0 saat ketuk, atau preview saat drag)
                        final animT = Curves.easeOutBack
                            .transform(_slideCtrl.value)
                            .clamp(0.0, 1.12);
                        final dragT = _isDraggingBead
                            ? (_dragOffset / 56.0).clamp(0.0, 0.85)
                            : 0.0;
                        // Saat animasi baru selesai, t kembali ke 0 (posisi siap tarik berikutnya)
                        final effectiveShift = _isDraggingBead
                            ? dragT
                            : (_slideCtrl.isAnimating ? (1.0 - animT) * -1.0 : 0.0);

                        return Stack(
                          children: [
                            // Tali kepang 3D melengkung
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _Tasbih3DCordPainter(
                                  cordColor: beadStyle.cordColor,
                                  isDark: p.isDark,
                                  pulse: _pulseCtrl.value,
                                  glowColor: beadStyle.glowColor,
                                ),
                              ),
                            ),
                            // 7 Bola 3D di sepanjang kurva tali
                            ..._buildPerspective3DBeads(
                              stageW: stageW,
                              stageH: stageH,
                              beadStyle: beadStyle,
                              shift: effectiveShift,
                              pulse: _pulseCtrl.value,
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  // 3. HUD Penghitung Kaca Kristal di sisi kiri panggung 3D
                  Positioned(
                    left: 16,
                    top: 16,
                    bottom: 16,
                    width: (stageW * 0.48).clamp(136.0, 188.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Badge material aktif
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            color: beadStyle.glowColor.withValues(
                              alpha: p.isDark ? 0.22 : 0.14,
                            ),
                            border: Border.all(
                              color: beadStyle.glowColor.withValues(alpha: 0.45),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            'Tasbih ${beadStyle.name}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: p.uiStyle(
                              fontSize: 10.4,
                              weight: FontWeight.w800,
                              color: p.isDark ? Colors.white : p.inkPrimary,
                            ),
                          ),
                        ),

                        // Angka utama + cincin progres mini
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '$_count',
                                  style: p
                                      .uiStyle(
                                        fontSize: 50,
                                        weight: FontWeight.w800,
                                        height: 0.98,
                                      )
                                      .copyWith(
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                ),
                                const SizedBox(width: 6),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 7),
                                  child: Text(
                                    '/ ${_current.targetCount}',
                                    style: p.uiStyle(
                                      fontSize: 14,
                                      weight: FontWeight.w700,
                                      color: p.inkSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            // Bar progres kaca
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 6,
                                backgroundColor: p.inkSecondary.withValues(
                                  alpha: 0.18,
                                ),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  beadStyle.glowColor,
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Petunjuk tarik / ketuk
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: p.isDark
                                ? Colors.white.withValues(alpha: 0.08)
                                : Colors.white.withValues(alpha: 0.62),
                            border: Border.all(
                              color: Colors.white.withValues(
                                alpha: p.isDark ? 0.18 : 0.85,
                              ),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.swipe_down_rounded,
                                size: 15,
                                color: p.iconSecondary,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  'Geser / Ketuk 3D',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: p.uiStyle(
                                    fontSize: 10.6,
                                    weight: FontWeight.w700,
                                    color: p.inkPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// Menghitung posisi kurva 3D untuk 7 butir tasbih di sepanjang tali melengkung.
  List<Widget> _buildPerspective3DBeads({
    required double stageW,
    required double stageH,
    required TasbihBeadStyle beadStyle,
    required double shift,
    required double pulse,
  }) {
    // 7 slot relatif terhadap pusat (-3 = paling atas, 0 = butir utama aktif, +3 = paling bawah)
    final widgets = <Widget>[];
    final slots = [-3, -2, -1, 0, 1, 2, 3];

    // Gambar butir paling jauh terlebih dahulu agar butir utama (slot 0) selalu paling depan (Z-order)
    slots.sort((a, b) => b.abs().compareTo(a.abs()));

    for (final slot in slots) {
      final posIndex = slot + shift;
      // Normalisasi posisi kurva t dalam [0.0 .. 1.0]
      // Gap dramatis di antara bola atas (-1 -> 0) dan tumpukan bawah (+1) seperti tasbih saat ditarik!
      double t;
      if (posIndex <= 0) {
        t = 0.44 + posIndex * 0.145;
      } else {
        t = 0.44 + 0.175 + (posIndex - 1.0) * 0.145;
      }
      if (t < -0.10 || t > 1.12) continue;

      final pt = _cordPoint(t, stageW, stageH);
      final tangent = _cordTangentAngle(t, stageW, stageH);

      // Perspektif 3D: butir dekat tengah besar (84px) & tajam, makin ke ujung makin kecil (46px)
      final distFromFocus = (t - 0.48).abs();
      final depthScale = (1.0 - distFromFocus * 0.72).clamp(0.54, 1.0);
      final isHero = slot == 0;
      final isMilestoneBead = ((_count + slot) % 11 == 0) && (_count + slot) > 0;
      final beadSize = 84.0 * depthScale * (isHero ? (1.0 + math.sin(pulse * math.pi) * 0.05) : 1.0);
      final opacity = (1.0 - (distFromFocus - 0.36).clamp(0.0, 0.4) * 1.9).clamp(0.32, 1.0);

      widgets.add(
        Positioned(
          left: pt.dx - beadSize / 2,
          top: pt.dy - beadSize / 2,
          width: beadSize,
          height: beadSize,
          child: Opacity(
            opacity: opacity,
            child: Transform.rotate(
              angle: tangent - math.pi / 2,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isHero ? 0.42 : 0.24),
                      blurRadius: isHero ? 18 : 9,
                      offset: Offset(isHero ? -5 : -2, isHero ? 9 : 4),
                    ),
                    if (isHero || isMilestoneBead)
                      BoxShadow(
                        color: (isMilestoneBead
                                ? const Color(0xFFF6CE76)
                                : beadStyle.glowColor)
                            .withValues(alpha: isHero ? 0.38 : 0.32),
                        blurRadius: isHero ? 20 : 12,
                      ),
                  ],
                ),
                child: Image.asset(
                  beadStyle.assetPath,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  cacheWidth: 220,
                  isAntiAlias: true,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return widgets;
  }

  /// Kurva Bezier kuadratik tali tasbih di sisi kanan panggung 3D.
  static Offset _cordPoint(double t, double w, double h) {
    final p0 = Offset(w * 0.62, -12);
    final p1 = Offset(w * 0.85, h * 0.48);
    final p2 = Offset(w * 0.62, h + 14);
    final u = 1.0 - t;
    return Offset(
      u * u * p0.dx + 2 * u * t * p1.dx + t * t * p2.dx,
      u * u * p0.dy + 2 * u * t * p1.dy + t * t * p2.dy,
    );
  }

  static double _cordTangentAngle(double t, double w, double h) {
    final p0 = Offset(w * 0.62, -12);
    final p1 = Offset(w * 0.85, h * 0.48);
    final p2 = Offset(w * 0.62, h + 14);
    final dx = 2 * (1 - t) * (p1.dx - p0.dx) + 2 * t * (p2.dx - p1.dx);
    final dy = 2 * (1 - t) * (p1.dy - p0.dy) + 2 * t * (p2.dy - p1.dy);
    return math.atan2(dy, dx);
  }

  static String _shortDzikirLabel(DzikirItem item) {
    final t = item.title;
    if (t.contains('Istighfar')) return 'Istighfar (${item.targetCount}×)';
    if (t.contains('Antas')) return 'Doa Salam (${item.targetCount}×)';
    if (t.contains('Subhanallah')) return 'Subhanallah (${item.targetCount}×)';
    if (t.contains('Alhamdulillah')) return 'Alhamdulillah (${item.targetCount}×)';
    if (t.contains('Allahu Akbar')) return 'Allahu Akbar (${item.targetCount}×)';
    if (t.contains('Tahlil')) return 'Tahlil (${item.targetCount}×)';
    if (t.contains('Shalawat')) return 'Shalawat (${item.targetCount}×)';
    if (t.contains('Hawqalah')) return 'Hawqalah (${item.targetCount}×)';
    return '$t (${item.targetCount}×)';
  }

  Widget _hapticBtn(
    String label,
    HapticLevel level,
    SacredGlassPalette p,
    AppSettingsController s,
  ) {
    return LiquidGlassPillButton(
      label: label,
      palette: p,
      selected: s.hapticLevel == level,
      onTap: () async {
        await s.setHapticLevel(level);
        await HapticAndReminderService.instance.triggerTasbihTick(level);
      },
    );
  }
}

class _Tasbih3DCordPainter extends CustomPainter {
  final Color cordColor;
  final bool isDark;
  final double pulse;
  final Color glowColor;

  _Tasbih3DCordPainter({
    required this.cordColor,
    required this.isDark,
    required this.pulse,
    required this.glowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.62, -12)
      ..quadraticBezierTo(w * 0.85, h * 0.48, w * 0.62, h + 14);

    // 1. Bayangan lembut tali
    canvas.drawPath(
      path.shift(const Offset(-3, 5)),
      Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.5
        ..color = Colors.black.withValues(alpha: isDark ? 0.36 : 0.14)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // 2. Badan tali kepang sutra emas/cokelat
    canvas.drawPath(
      path,
      Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.6
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            cordColor.withValues(alpha: 0.45),
            cordColor,
            cordColor.withValues(alpha: 0.50),
          ],
        ).createShader(Offset.zero & size),
    );

    // 3. Kilau benang halus di atas tali
    canvas.drawPath(
      path.shift(const Offset(1.0, 0)),
      Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: isDark ? 0.45 : 0.65),
    );

    // 4. Gelombang pendar saat butir baru saja ditarik
    if (pulse > 0 && pulse < 1) {
      final rippleCenter = Offset(w * 0.735, h * 0.45);
      canvas.drawCircle(
        rippleCenter,
        36 + pulse * 42,
        Paint()
          ..isAntiAlias = true
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = glowColor.withValues(alpha: (1 - pulse) * 0.55),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _Tasbih3DCordPainter oldDelegate) =>
      oldDelegate.cordColor != cordColor ||
      oldDelegate.isDark != isDark ||
      oldDelegate.pulse != pulse;
}
