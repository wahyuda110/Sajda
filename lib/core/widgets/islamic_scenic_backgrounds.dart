import 'package:flutter/material.dart';

import '../theme/sacred_glass_theme.dart';

/// Latar Belakang Karya Seni HD: 16 Lukisan Klasik, Ilustrasi Manuskrip Haramain,
/// dan Seni Arsitektur Islami Museum Dunia, dirender tajam (FilterQuality.high)
/// tanpa animasi scale/pan yang menyebabkan efek blur/pecah.
class IslamicScenicBackdrop extends StatelessWidget {
  final SacredGlassPalette palette;

  const IslamicScenicBackdrop({
    super.key,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Karya Lukisan & Ilustrasi Seni Islam HHD (Statis, Cache GPU 2K 1440p)
          Image.asset(
            palette.backgroundAsset,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            cacheWidth: 1440,
            filterQuality: FilterQuality.high,
            isAntiAlias: true,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [palette.canvasTop, palette.canvasBottom],
                ),
              ),
            ),
          ),

          // 2. Scrim optik netral agar lukisan tetap HD jernih & teks kontras sempurna
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.35, 0.72, 1.0],
                colors: palette.isDark
                    ? [
                        const Color(0xFF060A12).withValues(alpha: 0.36),
                        const Color(0xFF060A12).withValues(alpha: 0.16),
                        const Color(0xFF060A12).withValues(alpha: 0.28),
                        const Color(0xFF060A12).withValues(alpha: 0.56),
                      ]
                    : [
                        const Color(0xFFFCFDFF).withValues(alpha: 0.42),
                        const Color(0xFFFCFDFF).withValues(alpha: 0.20),
                        const Color(0xFFFCFDFF).withValues(alpha: 0.30),
                        const Color(0xFFFCFDFF).withValues(alpha: 0.52),
                      ],
              ),
            ),
          ),

          // 3. Vignette optik sangat halus di tepi layar
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.2),
                radius: 1.18,
                colors: [
                  Colors.transparent,
                  (palette.isDark ? const Color(0xFF05070B) : palette.canvasBottom)
                      .withValues(alpha: palette.isDark ? 0.28 : 0.16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
