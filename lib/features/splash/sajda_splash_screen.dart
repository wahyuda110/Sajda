import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/services/haptic_and_reminder_service.dart';
import '../../core/services/offline_resource_service.dart';
import '../../core/services/quran_offline_repository.dart';
import '../../core/theme/app_settings_controller.dart';

/// Layar Pembuka (Launch Splash) Animasi 60 FPS HD Sajda:
/// - Langsung tampil instan di frame pertama sambil menginisialisasi layanan inti
/// - Latar ilustrasi tema aktif HD (`1080p`, zoom sinematik halus)
/// - Cincin geometri Islami Rub el-Hizb emas berputar perlahan + butiran cahaya naik
/// - Medali kaca kristal iPhone iOS 26 menampilkan emblem 3D Ka'bah HD (`512x512`) tanpa pecah
/// - Bar progres kaca halus sambil memuat Al-Qur'an 30 Juz & precache aset utama.
class SajdaLaunchSplash extends StatefulWidget {
  final AppSettingsController settings;
  final bool bootstrapServices;
  final VoidCallback onCompleted;

  const SajdaLaunchSplash({
    super.key,
    required this.settings,
    this.bootstrapServices = false,
    required this.onCompleted,
  });

  @override
  State<SajdaLaunchSplash> createState() => _SajdaLaunchSplashState();
}

class _SajdaLaunchSplashState extends State<SajdaLaunchSplash>
    with TickerProviderStateMixin {
  late final AnimationController _introCtrl;
  late final AnimationController _orbitCtrl;
  late final AnimationController _progressCtrl;

  String _statusLabel = 'Menyiapkan jadwal sholat Syafi\'i...';
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _introCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();

    _orbitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..repeat();

    _progressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    )..forward();

    _runWarmupSequence();
  }

  Future<void> _runWarmupSequence() async {
    final minDelay = Future<void>.delayed(const Duration(milliseconds: 2150));
    try {
      if (widget.bootstrapServices) {
        await Future.wait([
          HapticAndReminderService.instance.init().catchError((_) {}),
          OfflineResourceService.instance.init().catchError((_) {}),
          widget.settings.init().catchError((_) {}),
        ]).timeout(const Duration(milliseconds: 1400), onTimeout: () => const []);
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 420));
      }
      if (mounted) {
        setState(() => _statusLabel = 'Memuat Al-Qur\'an 30 Juz & suara asli...');
      }
      await Future.wait([
        QuranOfflineRepository.instance.loadAllSurahs(),
        if (mounted)
          precacheImage(
            AssetImage(widget.settings.palette.backgroundAsset),
            context,
          ).catchError((_) {}),
        if (mounted)
          precacheImage(
            const AssetImage('assets/images/brand/sajda_emblem_hd.png'),
            context,
          ).catchError((_) {}),
      ]).timeout(const Duration(milliseconds: 1200), onTimeout: () => const []);
      if (mounted) {
        setState(() => _statusLabel = 'Siap beribadah • Bismillah');
      }
    } catch (_) {}

    await minDelay;
    if (!mounted || _finished) return;
    _finished = true;
    widget.onCompleted();
  }

  @override
  void dispose() {
    _introCtrl.dispose();
    _orbitCtrl.dispose();
    _progressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.settings.palette;

    final emblemScale = CurvedAnimation(
      parent: _introCtrl,
      curve: const Interval(0.0, 0.72, curve: Curves.easeOutBack),
    );
    final emblemFade = CurvedAnimation(
      parent: _introCtrl,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    final titleFade = CurvedAnimation(
      parent: _introCtrl,
      curve: const Interval(0.32, 0.85, curve: Curves.easeOutCubic),
    );
    final bgZoom = Tween<double>(begin: 1.08, end: 1.0).animate(
      CurvedAnimation(parent: _progressCtrl, curve: Curves.easeOutCubic),
    );

    return Scaffold(
      backgroundColor: const Color(0xFF08142C),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Latar Ilustrasi HD tema aktif dengan zoom sinematik halus
          AnimatedBuilder(
            animation: bgZoom,
            builder: (context, child) {
              return Transform.scale(
                scale: bgZoom.value,
                child: child,
              );
            },
            child: Image.asset(
              p.backgroundAsset,
              fit: BoxFit.cover,
              cacheWidth: 1440,
              filterQuality: FilterQuality.high,
              errorBuilder: (_, _, _) => const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF07122B), Color(0xFF0E2147)],
                  ),
                ),
              ),
            ),
          ),

          // 2. Scrim malam safir dalam & pendar emas hangat di tengah
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.10),
                radius: 0.95,
                colors: [
                  const Color(0xFFF6CE76).withValues(alpha: 0.16),
                  const Color(0xFF07122B).withValues(alpha: 0.72),
                  const Color(0xFF050C1D).withValues(alpha: 0.92),
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),

          // 3. Cincin Geometri Islami Emas & Butiran Cahaya (60 FPS RepaintBoundary)
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _orbitCtrl,
              builder: (context, _) {
                return CustomPaint(
                  painter: _SacredSplashOrbitPainter(
                    phase: _orbitCtrl.value,
                    accentColor: const Color(0xFF6BC2FF),
                    goldColor: const Color(0xFFF6CE76),
                  ),
                );
              },
            ),
          ),

          // 4. Medali Kaca Kristal iPhone iOS 26 + Emblem 3D Ka'bah HD + Tipografi + Progress
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FadeTransition(
                      opacity: emblemFade,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.72, end: 1.0)
                            .animate(emblemScale),
                        child: _buildCrystalEmblemOrb(),
                      ),
                    ),
                    const SizedBox(height: 26),
                    AnimatedBuilder(
                      animation: titleFade,
                      builder: (context, child) {
                        return Opacity(
                          opacity: titleFade.value,
                          child: Transform.translate(
                            offset: Offset(0, (1 - titleFade.value) * 16),
                            child: child,
                          ),
                        );
                      },
                      child: Column(
                        children: [
                          Text(
                            'SAJDA',
                            style: p.uiStyle(
                              fontSize: 32,
                              weight: FontWeight.w800,
                              letterSpacing: 7.5,
                              color: const Color(0xFFFFF8E8),
                            ),
                          ),
                          const SizedBox(height: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Tuntunan Sholat & Al-Qur\'an • Mazhab Syafi\'i',
                              maxLines: 1,
                              textAlign: TextAlign.center,
                              style: p.uiStyle(
                                fontSize: 12.0,
                                weight: FontWeight.w600,
                                color: const Color(0xFFC9D5E8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 36),
                    // Kapsul Progres Liquid Glass Halus
                    AnimatedBuilder(
                      animation: _progressCtrl,
                      builder: (context, _) {
                        final v = Curves.easeInOutCubic.transform(
                          _progressCtrl.value,
                        );
                        return Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                                child: Container(
                                  width: 224,
                                  height: 8,
                                  padding: const EdgeInsets.all(1.5),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    color: Colors.white.withValues(alpha: 0.12),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.28),
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: FractionallySizedBox(
                                      widthFactor: v.clamp(0.06, 1.0),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          gradient: const LinearGradient(
                                            colors: [
                                              Color(0xFF6BC2FF),
                                              Color(0xFFF6CE76),
                                            ],
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFFF6CE76)
                                                  .withValues(alpha: 0.55),
                                              blurRadius: 8,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 260),
                              child: Text(
                                _statusLabel,
                                key: ValueKey(_statusLabel),
                                style: p.uiStyle(
                                  fontSize: 11.4,
                                  weight: FontWeight.w600,
                                  color: const Color(0xFFB3C3DC),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCrystalEmblemOrb() {
    return Container(
      width: 152,
      height: 152,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF6CE76).withValues(alpha: 0.28),
            blurRadius: 36,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.26),
                  const Color(0xFF0A162D).withValues(alpha: 0.65),
                  const Color(0xFFF6CE76).withValues(alpha: 0.16),
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.48),
                width: 1.3,
              ),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/brand/sajda_emblem_hd.png',
                fit: BoxFit.cover,
                cacheWidth: 420,
                filterQuality: FilterQuality.high,
                isAntiAlias: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SacredSplashOrbitPainter extends CustomPainter {
  final double phase;
  final Color accentColor;
  final Color goldColor;

  _SacredSplashOrbitPainter({
    required this.phase,
    required this.accentColor,
    required this.goldColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.43);
    final angle = phase * math.pi * 2;

    // 1. Dua cincin oktagonal Rub el-Hizb berputar berlawanan
    _drawOctagonRing(
      canvas,
      center: center,
      radius: 108,
      rotation: angle * 0.45,
      color: goldColor.withValues(alpha: 0.28),
      strokeWidth: 1.1,
    );
    _drawOctagonRing(
      canvas,
      center: center,
      radius: 132,
      rotation: -angle * 0.30 + math.pi / 8,
      color: accentColor.withValues(alpha: 0.22),
      strokeWidth: 0.9,
    );

    // 2. Titik cahaya mengorbit pada cincin luar
    final sparkPos = Offset(
      center.dx + math.cos(angle) * 108,
      center.dy + math.sin(angle) * 108,
    );
    canvas.drawCircle(
      sparkPos,
      8.0,
      Paint()
        ..shader = RadialGradient(
          colors: [
            goldColor.withValues(alpha: 0.85),
            goldColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: sparkPos, radius: 8.0)),
    );
    canvas.drawCircle(
      sparkPos,
      2.2,
      Paint()..color = const Color(0xFFFFF8DC),
    );

    // 3. 16 partikel cahaya emas naik lembut
    final motePaint = Paint()..isAntiAlias = true;
    for (int i = 0; i < 16; i++) {
      final seedX = ((i * 73) % 100) / 100.0;
      final baseY = ((i * 41) % 100) / 100.0;
      final yNorm = (baseY - phase * (0.45 + (i % 3) * 0.18)) % 1.0;
      final py = (yNorm < 0 ? yNorm + 1.0 : yNorm) * size.height;
      final px = seedX * size.width + math.sin(angle + i) * 8.0;
      final twinkle = (0.35 + 0.65 * (0.5 + 0.5 * math.sin(angle * 2 + i * 1.3)));
      motePaint.color = (i.isEven ? goldColor : accentColor)
          .withValues(alpha: 0.34 * twinkle);
      canvas.drawCircle(Offset(px, py), i % 3 == 0 ? 2.1 : 1.3, motePaint);
    }
  }

  void _drawOctagonRing(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required double rotation,
    required Color color,
    required double strokeWidth,
  }) {
    final paint = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = color;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    for (int sq = 0; sq < 2; sq++) {
      canvas.save();
      canvas.rotate(sq * (math.pi / 4));
      final half = radius * 0.72;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: half * 2, height: half * 2),
          const Radius.circular(14),
        ),
        paint,
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SacredSplashOrbitPainter oldDelegate) =>
      oldDelegate.phase != phase;
}
