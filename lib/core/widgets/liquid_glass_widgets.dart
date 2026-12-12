import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_settings_controller.dart';
import '../theme/sacred_glass_theme.dart';
import 'islamic_scenic_backgrounds.dart';
import 'sacred_icons.dart';

/// Latar belakang Karya Seni HD statis (tanpa animasi scale/blur yang membuat gambar pecah).
class SacredLiquidBackground extends StatelessWidget {
  final SacredGlassPalette palette;
  final Widget child;

  const SacredLiquidBackground({
    super.key,
    required this.palette,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [palette.canvasTop, palette.canvasBottom],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: IslamicScenicBackdrop(palette: palette),
          ),
        ),
        child,
      ],
    );
  }
}

/// Kartu Liquid Glass bergaya autentik iPhone iOS 26:
/// - Permukaan kaca refraktif jernih (`BackdropFilter` 14–22px)
/// - Tepi spekular diagonal ganda khas Apple (catchlight sudut kiri atas + pantulan sudut kanan bawah)
/// - Kilau kaca lengkung bagian atas + cahaya bias bawah halus
/// - Stabil tanpa efek transparan/splash saat digeser atau ditekan.
class LiquidGlassCard extends StatelessWidget {
  final Widget child;
  final SacredGlassPalette palette;
  final double blurSigma;
  final double opacity;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? accentBorderColor;
  final bool elevated;
  final bool useBackdropBlur;

  const LiquidGlassCard({
    super.key,
    required this.child,
    required this.palette,
    required this.blurSigma,
    required this.opacity,
    this.borderRadius = 22,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.onTap,
    this.accentBorderColor,
    this.elevated = false,
    this.useBackdropBlur = true,
  });

  @override
  Widget build(BuildContext context) {
    final safeBlur = blurSigma.clamp(14.0, 22.0);
    final baseAlpha = useBackdropBlur
        ? (elevated ? opacity + 0.06 : opacity).clamp(
            palette.isDark ? 0.36 : 0.56,
            palette.isDark ? 0.56 : 0.76,
          )
        : (elevated ? opacity + 0.20 : opacity + 0.16).clamp(
            palette.isDark ? 0.58 : 0.74,
            palette.isDark ? 0.74 : 0.86,
          );

    final topLeftRim = accentBorderColor != null
        ? Color.lerp(palette.rimBright, accentBorderColor, 0.36)!
            .withValues(alpha: palette.isDark ? 0.54 : 0.92)
        : Colors.white.withValues(alpha: palette.isDark ? 0.44 : 0.96);
    final bottomRightRim = accentBorderColor != null
        ? Color.lerp(palette.rimBottom, accentBorderColor, 0.25)!
            .withValues(alpha: palette.isDark ? 0.26 : 0.48)
        : Colors.white.withValues(alpha: palette.isDark ? 0.22 : 0.48);

    final innerSurface = CustomPaint(
      foregroundPainter: _AppleLiquidGlassRimPainter(
        radius: borderRadius,
        topLeftColor: topLeftRim,
        midColor: Colors.white.withValues(alpha: palette.isDark ? 0.08 : 0.26),
        bottomRightColor: bottomRightRim,
        strokeWidth: 1.05,
      ),
      child: Stack(
        children: [
          // 1. Lapisan kaca refraktif jernih iPhone iOS 26
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(borderRadius),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    palette.glassTint.withValues(
                      alpha: (baseAlpha + 0.05).clamp(0.38, 0.90),
                    ),
                    palette.glassTint.withValues(
                      alpha: (baseAlpha - 0.04).clamp(0.32, 0.84),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // 2. Kilau lengkung spekular atas (lensa kaca iPhone)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 36,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(
                        alpha: palette.isDark ? 0.14 : 0.42,
                      ),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // 3. Pantulan bias halus di tepi bawah kaca
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 16,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.white.withValues(
                        alpha: palette.isDark ? 0.06 : 0.22,
                      ),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    );

    final cardContent = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: palette.isDark
                  ? (elevated ? 0.36 : 0.22)
                  : (elevated ? 0.10 : 0.06),
            ),
            blurRadius: elevated ? 26 : 14,
            offset: Offset(0, elevated ? 10 : 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: useBackdropBlur
            ? BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: safeBlur,
                  sigmaY: safeBlur,
                ),
                child: innerSurface,
              )
            : RepaintBoundary(child: innerSurface),
      ),
    );

    final wrapped = onTap == null
        ? cardContent
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: cardContent,
          );

    if (margin != null) {
      return Padding(padding: margin!, child: wrapped);
    }
    return wrapped;
  }
}

/// Bingkai kaca spekular diagonal ganda khas Apple iOS 26 Liquid Glass:
/// cahaya kuat di sudut kiri atas, melandai jernih di tengah, dan pantulan balik di sudut kanan bawah.
class _AppleLiquidGlassRimPainter extends CustomPainter {
  final double radius;
  final Color topLeftColor;
  final Color midColor;
  final Color bottomRightColor;
  final double strokeWidth;

  _AppleLiquidGlassRimPainter({
    required this.radius,
    required this.topLeftColor,
    required this.midColor,
    required this.bottomRightColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(strokeWidth * 0.5),
      Radius.circular(radius),
    );
    final paint = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0.0, 0.38, 0.72, 1.0],
        colors: [
          topLeftColor,
          midColor,
          midColor,
          bottomRightColor,
        ],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _AppleLiquidGlassRimPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.topLeftColor != topLeftColor ||
        oldDelegate.midColor != midColor ||
        oldDelegate.bottomRightColor != bottomRightColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Tombol Ikon Bulat Kristal Liquid Glass khas iPhone iOS 26 (`42x42`, lingkaran kaca dengan tepi spekular).
class LiquidGlassIconButton extends StatelessWidget {
  final Widget child;
  final SacredGlassPalette palette;
  final double blurSigma;
  final VoidCallback onTap;
  final double size;

  const LiquidGlassIconButton({
    super.key,
    required this.child,
    required this.palette,
    required this.blurSigma,
    required this.onTap,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    final safeBlur = blurSigma.clamp(14.0, 22.0);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: palette.isDark ? 0.28 : 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipOval(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: safeBlur, sigmaY: safeBlur),
            child: CustomPaint(
              foregroundPainter: _AppleLiquidGlassRimPainter(
                radius: size / 2,
                topLeftColor: Colors.white.withValues(alpha: palette.isDark ? 0.48 : 0.96),
                midColor: Colors.white.withValues(alpha: palette.isDark ? 0.10 : 0.30),
                bottomRightColor: Colors.white.withValues(alpha: palette.isDark ? 0.24 : 0.50),
                strokeWidth: 1.05,
              ),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: palette.isDark
                        ? [
                            palette.glassTint.withValues(alpha: 0.50),
                            palette.glassTint.withValues(alpha: 0.34),
                          ]
                        : [
                            Colors.white.withValues(alpha: 0.78),
                            Colors.white.withValues(alpha: 0.56),
                          ],
                  ),
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Medali nomor surah/ayat oktagonal presisi tinggi (garis tipis anti-alias).
class RubElHizbVerseBadge extends StatelessWidget {
  final int number;
  final SacredGlassPalette palette;
  final bool active;

  const RubElHizbVerseBadge({
    super.key,
    required this.number,
    required this.palette,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? palette.iconSecondary : palette.iconPrimary;
    return SizedBox(
      width: 34,
      height: 34,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(34, 34),
            painter: _OctagonBadgePainter(
              stroke: color,
              fill: color.withValues(alpha: active ? 0.20 : 0.10),
            ),
          ),
          Text(
            '$number',
            style: palette.uiStyle(
              fontSize: number > 99 ? 9.5 : 11,
              weight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _OctagonBadgePainter extends CustomPainter {
  final Color stroke;
  final Color fill;

  _OctagonBadgePainter({required this.stroke, required this.fill});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.44;
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4) - math.pi / 8;
      final pt = Offset(cx + math.cos(angle) * r, cy + math.sin(angle) * r);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();

    canvas.drawPath(
      path,
      Paint()
        ..isAntiAlias = true
        ..color = fill
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..isAntiAlias = true
        ..color = stroke.withValues(alpha: 0.48)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  @override
  bool shouldRepaint(covariant _OctagonBadgePainter oldDelegate) =>
      oldDelegate.stroke != stroke || oldDelegate.fill != fill;
}

class LiquidGlassPillButton extends StatelessWidget {
  final String label;
  final SacredIconType? sacredIcon;
  final IconData? icon;
  final bool selected;
  final SacredGlassPalette palette;
  final VoidCallback onTap;
  final EdgeInsetsGeometry padding;

  const LiquidGlassPillButton({
    super.key,
    required this.label,
    required this.palette,
    required this.onTap,
    this.sacredIcon,
    this.icon,
    this.selected = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected
        ? (palette.isDark ? const Color(0xFF0A0E14) : Colors.white)
        : palette.inkPrimary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: selected
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.lerp(palette.accent, Colors.white, 0.16)!,
                    palette.accent,
                  ],
                )
              : LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: palette.isDark
                      ? [
                          Colors.white.withValues(alpha: 0.14),
                          Colors.white.withValues(alpha: 0.06),
                        ]
                      : [
                          Colors.white.withValues(alpha: 0.80),
                          Colors.white.withValues(alpha: 0.58),
                        ],
                ),
          border: Border.all(
            color: selected
                ? Colors.white.withValues(alpha: palette.isDark ? 0.34 : 0.45)
                : (palette.isDark
                    ? Colors.white.withValues(alpha: 0.22)
                    : Colors.white.withValues(alpha: 0.88)),
            width: 0.95,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (sacredIcon != null) ...[
              SacredIcon(sacredIcon!, size: 15, color: fg, filled: selected),
              const SizedBox(width: 6),
            ] else if (icon != null) ...[
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: palette.uiStyle(
                fontSize: 12.2,
                weight: selected ? FontWeight.w700 : FontWeight.w600,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SacredNavItemData {
  final String label;
  final SacredIconType iconType;

  const SacredNavItemData({
    required this.label,
    required this.iconType,
  });
}

/// Floating Liquid Glass Capsule Dock autentik bergaya iPhone iOS 26 dengan ikon 3D HD.
class LiquidGlassBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onChanged;
  final SacredGlassPalette palette;
  final AppSettingsController settings;
  final List<SacredNavItemData> items;

  const LiquidGlassBottomNav({
    super.key,
    required this.currentIndex,
    required this.onChanged,
    required this.palette,
    required this.settings,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: LiquidGlassCard(
          palette: palette,
          blurSigma: (settings.glassBlur + 4).clamp(18, 22),
          opacity: (settings.glassOpacity + 0.06).clamp(0.42, 0.72),
          borderRadius: 34,
          elevated: true,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: List.generate(items.length, (idx) {
              final item = items[idx];
              final isSelected = idx == currentIndex;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(idx),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      gradient: isSelected
                          ? LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: palette.isDark
                                  ? [
                                      Colors.white.withValues(alpha: 0.22),
                                      Colors.white.withValues(alpha: 0.10),
                                    ]
                                  : [
                                      Colors.white.withValues(alpha: 0.72),
                                      Colors.white.withValues(alpha: 0.42),
                                    ],
                            )
                          : null,
                      border: isSelected
                          ? Border.all(
                              color: Colors.white.withValues(
                                alpha: palette.isDark ? 0.34 : 0.85,
                              ),
                              width: 0.9,
                            )
                          : null,
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: palette.iconPrimary.withValues(
                                  alpha: palette.isDark ? 0.22 : 0.12,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: isSelected ? 1.0 : 0.74,
                          child: SacredIcon(
                            item.iconType,
                            size: isSelected ? 22 : 19,
                            color: isSelected
                                ? palette.iconPrimary
                                : palette.iconMuted,
                            fillAccent: palette.iconSecondary,
                            filled: isSelected,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: palette.uiStyle(
                            fontSize: 9.8,
                            weight:
                                isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: isSelected
                                ? palette.inkPrimary
                                : palette.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
