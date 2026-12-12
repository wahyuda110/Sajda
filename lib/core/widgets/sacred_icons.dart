import 'dart:math' as math;

import 'package:flutter/material.dart';

enum SacredIconType {
  kaabah,
  mihrab,
  mosqueDome,
  mushaf,
  hilalCalendar,
  tasbih,
  sliders,
  adzanWave,
  khatamStar,
  qiblaPin,
  audioPlay,
  audioPause,
  meaningBook,
  sunrise,
  sunset,
  moonNight,
  sunDay,
  swipeHint,
  checkCircle,
}

/// Ikon 3D HD bergaya studio Apple iOS 26 (`assets/images/icons3d/`) dengan fallback
/// vektor Material Rounded tajam untuk kontrol mikro inline.
class SacredIcon extends StatelessWidget {
  final SacredIconType type;
  final double size;
  final Color color;
  final Color? fillAccent;
  final bool filled;

  const SacredIcon(
    this.type, {
    super.key,
    this.size = 22,
    required this.color,
    this.fillAccent,
    this.filled = false,
  });

  static String? asset3DFor(SacredIconType type, {required bool filled}) {
    switch (type) {
      case SacredIconType.mosqueDome:
        return 'assets/images/icons3d/icon_3d_home_mosque.png';
      case SacredIconType.kaabah:
        return 'assets/images/icons3d/icon_3d_kaabah.png';
      case SacredIconType.mihrab:
        return 'assets/images/icons3d/icon_3d_lantern.png';
      case SacredIconType.mushaf:
        return 'assets/images/icons3d/icon_3d_quran.png';
      case SacredIconType.hilalCalendar:
        return 'assets/images/icons3d/icon_3d_calendar.png';
      case SacredIconType.tasbih:
        return 'assets/images/icons3d/icon_3d_tasbih.png';
      case SacredIconType.sliders:
        return 'assets/images/icons3d/icon_3d_settings.png';
      case SacredIconType.adzanWave:
        return 'assets/images/icons3d/icon_3d_adzan.png';
      case SacredIconType.khatamStar:
        return 'assets/images/icons3d/icon_3d_star.png';
      case SacredIconType.qiblaPin:
        return 'assets/images/icons3d/icon_3d_location.png';
      case SacredIconType.sunrise:
        return 'assets/images/icons3d/icon_3d_subuh.png';
      case SacredIconType.sunset:
        return 'assets/images/icons3d/icon_3d_maghrib.png';
      case SacredIconType.moonNight:
        return 'assets/images/icons3d/icon_3d_moon_mode.png';
      case SacredIconType.sunDay:
        return 'assets/images/icons3d/icon_3d_sun_mode.png';
      case SacredIconType.checkCircle:
        return filled ? 'assets/images/icons3d/icon_3d_check.png' : null;
      case SacredIconType.audioPlay:
      case SacredIconType.audioPause:
      case SacredIconType.meaningBook:
      case SacredIconType.swipeHint:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final asset3D = asset3DFor(type, filled: filled);
    if (asset3D != null) {
      // Sedikit diperbesar secara optik (+12%) agar siluet 3D sepadan dengan kotak ikon UI
      final visualSize = size * 1.12;
      return SizedBox(
        width: visualSize,
        height: visualSize,
        child: Image.asset(
          asset3D,
          width: visualSize,
          height: visualSize,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          cacheWidth: 160,
          isAntiAlias: true,
          errorBuilder: (_, _, _) => _buildVectorFallback(),
        ),
      );
    }

    return _buildVectorFallback();
  }

  Widget _buildVectorFallback() {
    final nativeGlyph = _nativeGlyphFor(type, filled);
    if (nativeGlyph != null) {
      return Icon(nativeGlyph, size: size, color: color);
    }

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SacredIconPainter(
          type: type,
          color: color,
          fillAccent: (fillAccent ?? color).withValues(alpha: filled ? 0.24 : 0.10),
          filled: filled,
        ),
      ),
    );
  }

  static IconData? _nativeGlyphFor(SacredIconType type, bool filled) {
    switch (type) {
      case SacredIconType.hilalCalendar:
        return filled ? Icons.calendar_month_rounded : Icons.calendar_today_rounded;
      case SacredIconType.sliders:
        return Icons.tune_rounded;
      case SacredIconType.adzanWave:
        return Icons.notifications_active_rounded;
      case SacredIconType.qiblaPin:
        return Icons.location_on_rounded;
      case SacredIconType.audioPlay:
        return Icons.play_arrow_rounded;
      case SacredIconType.audioPause:
        return Icons.pause_rounded;
      case SacredIconType.meaningBook:
        return Icons.translate_rounded;
      case SacredIconType.sunrise:
        return Icons.wb_twilight_rounded;
      case SacredIconType.sunset:
        return Icons.wb_sunny_outlined;
      case SacredIconType.moonNight:
        return Icons.dark_mode_rounded;
      case SacredIconType.sunDay:
        return Icons.light_mode_rounded;
      case SacredIconType.swipeHint:
        return Icons.swipe_rounded;
      case SacredIconType.checkCircle:
        return filled
            ? Icons.check_circle_rounded
            : Icons.radio_button_unchecked_rounded;
      case SacredIconType.kaabah:
      case SacredIconType.mihrab:
      case SacredIconType.mosqueDome:
      case SacredIconType.mushaf:
      case SacredIconType.tasbih:
      case SacredIconType.khatamStar:
        return null;
    }
  }
}

class _SacredIconPainter extends CustomPainter {
  final SacredIconType type;
  final Color color;
  final Color fillAccent;
  final bool filled;

  _SacredIconPainter({
    required this.type,
    required this.color,
    required this.fillAccent,
    required this.filled,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.5;

    final stroke = Paint()
      ..isAntiAlias = true
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.072).clamp(1.3, 1.85)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final softFill = Paint()
      ..isAntiAlias = true
      ..color = fillAccent
      ..style = PaintingStyle.fill;

    final solidDot = Paint()
      ..isAntiAlias = true
      ..color = color
      ..style = PaintingStyle.fill;

    switch (type) {
      case SacredIconType.kaabah:
        // Kubus Ka'bah isometris bersih + sabuk Hizam emas
        final cube = Path()
          ..moveTo(cx, h * 0.14)
          ..lineTo(w * 0.84, h * 0.30)
          ..lineTo(w * 0.84, h * 0.72)
          ..lineTo(cx, h * 0.86)
          ..lineTo(w * 0.16, h * 0.72)
          ..lineTo(w * 0.16, h * 0.30)
          ..close();
        if (filled) canvas.drawPath(cube, softFill);
        canvas.drawPath(cube, stroke);
        canvas.drawLine(Offset(w * 0.16, h * 0.30), Offset(cx, h * 0.44), stroke);
        canvas.drawLine(Offset(cx, h * 0.44), Offset(w * 0.84, h * 0.30), stroke);
        canvas.drawLine(Offset(cx, h * 0.44), Offset(cx, h * 0.86), stroke);
        // Sabuk Hizam di sepertiga atas
        canvas.drawLine(Offset(w * 0.16, h * 0.44), Offset(cx, h * 0.58), stroke);
        canvas.drawLine(Offset(cx, h * 0.58), Offset(w * 0.84, h * 0.44), stroke);
        break;

      case SacredIconType.mihrab:
        // Lengkung Mihrab minimalis elegan + lentera gantung tunggal
        final arch = Path()
          ..moveTo(w * 0.18, h * 0.86)
          ..lineTo(w * 0.18, h * 0.46)
          ..quadraticBezierTo(w * 0.18, h * 0.20, cx, h * 0.12)
          ..quadraticBezierTo(w * 0.82, h * 0.20, w * 0.82, h * 0.46)
          ..lineTo(w * 0.82, h * 0.86)
          ..close();
        if (filled) canvas.drawPath(arch, softFill);
        canvas.drawPath(arch, stroke);
        canvas.drawLine(Offset(cx, h * 0.15), Offset(cx, h * 0.44), stroke);
        canvas.drawCircle(Offset(cx, h * 0.52), w * 0.085, solidDot);
        break;

      case SacredIconType.mosqueDome:
        // Kubah masjid minimalis + tiang hilal
        final dome = Path()
          ..moveTo(w * 0.16, h * 0.58)
          ..quadraticBezierTo(w * 0.18, h * 0.26, cx, h * 0.18)
          ..quadraticBezierTo(w * 0.82, h * 0.26, w * 0.84, h * 0.58)
          ..close();
        if (filled) canvas.drawPath(dome, softFill);
        canvas.drawPath(dome, stroke);
        canvas.drawLine(Offset(cx, h * 0.18), Offset(cx, h * 0.09), stroke);
        final base = RRect.fromRectAndRadius(
          Rect.fromLTRB(w * 0.16, h * 0.58, w * 0.84, h * 0.86),
          Radius.circular(w * 0.07),
        );
        if (filled) canvas.drawRRect(base, softFill);
        canvas.drawRRect(base, stroke);
        break;

      case SacredIconType.mushaf:
        // Mushaf Al-Qur'an terbuka bersih (tanpa garis kecil yang pecah)
        final leftPage = Path()
          ..moveTo(cx, h * 0.26)
          ..quadraticBezierTo(w * 0.30, h * 0.18, w * 0.13, h * 0.25)
          ..lineTo(w * 0.13, h * 0.74)
          ..quadraticBezierTo(w * 0.30, h * 0.67, cx, h * 0.76)
          ..close();
        final rightPage = Path()
          ..moveTo(cx, h * 0.26)
          ..quadraticBezierTo(w * 0.70, h * 0.18, w * 0.87, h * 0.25)
          ..lineTo(w * 0.87, h * 0.74)
          ..quadraticBezierTo(w * 0.70, h * 0.67, cx, h * 0.76)
          ..close();
        if (filled) {
          canvas.drawPath(leftPage, softFill);
          canvas.drawPath(rightPage, softFill);
        }
        canvas.drawPath(leftPage, stroke);
        canvas.drawPath(rightPage, stroke);
        // Penyangga Rehal sederhana
        canvas.drawLine(Offset(w * 0.32, h * 0.87), Offset(cx, h * 0.76), stroke);
        canvas.drawLine(Offset(w * 0.68, h * 0.87), Offset(cx, h * 0.76), stroke);
        break;

      case SacredIconType.tasbih:
        // Lingkaran 10 butir tasbih simetris tajam + rumbai bawah
        final r = w * 0.31;
        final center = Offset(cx, cy - h * 0.06);
        if (filled) canvas.drawCircle(center, r, softFill);
        const beadCount = 10;
        for (int i = 0; i < beadCount; i++) {
          final a = (i / beadCount) * math.pi * 2 - math.pi / 2;
          final pt = Offset(center.dx + math.cos(a) * r, center.dy + math.sin(a) * r);
          canvas.drawCircle(
            pt,
            i == 0 ? w * 0.072 : w * 0.056,
            i == 0 ? solidDot : (filled ? solidDot : stroke),
          );
        }
        canvas.drawLine(
          Offset(cx, center.dy + r + w * 0.06),
          Offset(cx, h * 0.90),
          stroke,
        );
        break;

      case SacredIconType.khatamStar:
        // Bintang Islami 8-sudut bersih
        final outerR = w * 0.40;
        final innerR = w * 0.22;
        final path = Path();
        for (int i = 0; i < 16; i++) {
          final r = i.isEven ? outerR : innerR;
          final a = (i * math.pi / 8) - math.pi / 2;
          final pt = Offset(cx + math.cos(a) * r, cy + math.sin(a) * r);
          if (i == 0) {
            path.moveTo(pt.dx, pt.dy);
          } else {
            path.lineTo(pt.dx, pt.dy);
          }
        }
        path.close();
        if (filled) canvas.drawPath(path, softFill);
        canvas.drawPath(path, stroke);
        break;

      default:
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _SacredIconPainter oldDelegate) {
    return oldDelegate.type != type ||
        oldDelegate.color != color ||
        oldDelegate.fillAccent != fillAccent ||
        oldDelegate.filled != filled;
  }
}

/// Medali Ikon 3D HD Waktu Sholat (iPhone iOS 26 Crystal Glass Orb + 3D Celestial Asset):
/// - `subuh`: Matahari fajar 3D & awan lembut
/// - `dzuhur` / `dhuha`: Matahari emas 3D bersinar penuh
/// - `ashar`: Matahari sore 3D hangat di balik awan krem
/// - `maghrib`: Bulan sabit emas 3D di atas awan senja koral
/// - `isya`: Bulan sabit perak-emas 3D & bintang-bintang
/// - `tahajud` / `witir`: Lentera Fanous 3D bercahaya
/// - `jenazah`: Ka'bah 3D HD
/// - `rawatib` / lainnya: Bintang Rub el-Hizb emas 3D
class PrayerTimeCelestialIcon extends StatelessWidget {
  final String prayerKey;
  final double size;
  final double? borderRadius;

  const PrayerTimeCelestialIcon({
    super.key,
    required this.prayerKey,
    this.size = 46,
    this.borderRadius,
  });

  static String asset3DForPrayer(String key) {
    switch (key) {
      case 'subuh':
        return 'assets/images/icons3d/icon_3d_subuh.png';
      case 'dzuhur':
      case 'dhuha':
        return 'assets/images/icons3d/icon_3d_dzuhur.png';
      case 'ashar':
        return 'assets/images/icons3d/icon_3d_ashar.png';
      case 'maghrib':
        return 'assets/images/icons3d/icon_3d_maghrib.png';
      case 'isya':
        return 'assets/images/icons3d/icon_3d_isya.png';
      case 'tahajud':
      case 'witir':
        return 'assets/images/icons3d/icon_3d_lantern.png';
      case 'jenazah':
        return 'assets/images/icons3d/icon_3d_kaabah.png';
      default:
        return 'assets/images/icons3d/icon_3d_star.png';
    }
  }

  static List<Color> _orbGradientFor(String key) {
    switch (key) {
      case 'subuh':
        return const [Color(0x552B3F75), Color(0x55E59A6E)];
      case 'dzuhur':
      case 'dhuha':
        return const [Color(0x552D8BD8), Color(0x55F7C95B)];
      case 'ashar':
        return const [Color(0x55B55D28), Color(0x55F3B55B)];
      case 'maghrib':
        return const [Color(0x553B245C), Color(0x55DF6A53)];
      case 'isya':
      case 'tahajud':
      case 'witir':
        return const [Color(0x66122147), Color(0x552A4785)];
      default:
        return const [Color(0x5519423C), Color(0x553C7A6D)];
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? (size * 0.34);
    final glow = _glowColorFor(prayerKey);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _orbGradientFor(prayerKey),
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.34),
          width: 0.95,
        ),
        boxShadow: [
          BoxShadow(
            color: glow.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Kilau lensa kaca iOS 26 di sudut kiri atas
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    stops: const [0.0, 0.45, 1.0],
                    colors: [
                      Colors.white.withValues(alpha: 0.28),
                      Colors.white.withValues(alpha: 0.04),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(size * 0.11),
              child: Image.asset(
                asset3DForPrayer(prayerKey),
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                cacheWidth: 160,
                isAntiAlias: true,
                errorBuilder: (_, _, _) => CustomPaint(
                  size: Size.square(size),
                  painter: _CelestialPrayerPainter(
                    prayerKey: prayerKey,
                    radius: radius,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Color _glowColorFor(String key) {
    switch (key) {
      case 'subuh':
        return const Color(0xFFE59A6E);
      case 'dzuhur':
      case 'dhuha':
        return const Color(0xFF4CA8E6);
      case 'ashar':
        return const Color(0xFFE3933A);
      case 'maghrib':
        return const Color(0xFFD96452);
      case 'isya':
      case 'tahajud':
      case 'witir':
        return const Color(0xFF365599);
      default:
        return const Color(0xFF6B85B6);
    }
  }
}

class _CelestialPrayerPainter extends CustomPainter {
  final String prayerKey;
  final double radius;

  _CelestialPrayerPainter({
    required this.prayerKey,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    // 1. Gradien atmosfer langit sesuai waktu sholat
    final bgPaint = Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: _skyGradientFor(prayerKey),
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // 2. Elemen langit (Matahari / Bulan Sabit / Bintang / Ufuk)
    switch (prayerKey) {
      case 'subuh':
        _drawSubuhDawn(canvas, w, h);
        break;
      case 'dzuhur':
        _drawDzuhurZenith(canvas, w, h);
        break;
      case 'dhuha':
        _drawDhuhaMorning(canvas, w, h);
        break;
      case 'ashar':
        _drawAsharAfternoon(canvas, w, h);
        break;
      case 'maghrib':
        _drawMaghribDuskMoon(canvas, w, h);
        break;
      case 'isya':
      case 'tahajud':
      case 'witir':
        _drawNightMoonAndStars(canvas, w, h, deepNight: prayerKey != 'witir');
        break;
      case 'jenazah':
        _drawJenazahCrescent(canvas, w, h);
        break;
      default:
        _drawRawatibDomeGlow(canvas, w, h);
        break;
    }

    // 3. Kilau lensa kaca tipis + garis tepi spekular 0.85px
    final glossPaint = Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0.0, 0.45, 1.0],
        colors: [
          Colors.white.withValues(alpha: 0.24),
          Colors.white.withValues(alpha: 0.03),
          Colors.transparent,
        ],
      ).createShader(rect);
    canvas.drawRect(rect, glossPaint);

    final rimPaint = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..color = Colors.white.withValues(alpha: 0.26);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(0.45), Radius.circular(radius)),
      rimPaint,
    );
  }

  List<Color> _skyGradientFor(String key) {
    switch (key) {
      case 'subuh':
        return const [Color(0xFF19274C), Color(0xFF475C8F), Color(0xFFE7A275)];
      case 'dzuhur':
        return const [Color(0xFF1868A8), Color(0xFF399AD9), Color(0xFF7ACAF4)];
      case 'dhuha':
        return const [Color(0xFF2478B8), Color(0xFF56B1E6), Color(0xFFF6D28B)];
      case 'ashar':
        return const [Color(0xFF9C4B24), Color(0xFFDA8436), Color(0xFFF5C672)];
      case 'maghrib':
        return const [Color(0xFF1B163C), Color(0xFF5C2858), Color(0xFFD96747)];
      case 'isya':
        return const [Color(0xFF0A1128), Color(0xFF14244C), Color(0xFF21396D)];
      case 'tahajud':
        return const [Color(0xFF070B1C), Color(0xFF101C3D), Color(0xFF1C3060)];
      case 'witir':
        return const [Color(0xFF111838), Color(0xFF233263), Color(0xFF3A4D86)];
      case 'jenazah':
        return const [Color(0xFF18202C), Color(0xFF2B384A), Color(0xFF44556B)];
      default:
        return const [Color(0xFF173D38), Color(0xFF266158), Color(0xFF448B7B)];
    }
  }

  void _drawSubuhDawn(Canvas canvas, double w, double h) {
    final horizonY = h * 0.68;
    final sunCenter = Offset(w * 0.5, horizonY);

    // Pendar cahaya fajar
    canvas.drawCircle(
      sunCenter,
      w * 0.34,
      Paint()
        ..isAntiAlias = true
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFE5A3).withValues(alpha: 0.72),
            const Color(0xFFFFB870).withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: w * 0.34)),
    );

    // Matahari setengah terbit di atas ufuk
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, 0, w, horizonY));
    canvas.drawCircle(
      sunCenter,
      w * 0.21,
      Paint()
        ..isAntiAlias = true
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF4C8), Color(0xFFFFC168)],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: w * 0.21)),
    );
    canvas.restore();

    // Sinar fajar halus (5 berkas)
    final rayPaint = Paint()
      ..isAntiAlias = true
      ..color = const Color(0xFFFFF0C2).withValues(alpha: 0.78)
      ..strokeWidth = (w * 0.032).clamp(1.0, 1.8)
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 5; i++) {
      final a = math.pi + (i + 1) * (math.pi / 6);
      canvas.drawLine(
        Offset(sunCenter.dx + math.cos(a) * w * 0.27, sunCenter.dy + math.sin(a) * w * 0.27),
        Offset(sunCenter.dx + math.cos(a) * w * 0.36, sunCenter.dy + math.sin(a) * w * 0.36),
        rayPaint,
      );
    }

    // Garis ufuk lembut + bayangan bawah ufuk
    canvas.drawRect(
      Rect.fromLTRB(0, horizonY, w, h),
      Paint()
        ..isAntiAlias = true
        ..color = const Color(0xFF1A223D).withValues(alpha: 0.62),
    );
    canvas.drawLine(
      Offset(w * 0.14, horizonY),
      Offset(w * 0.86, horizonY),
      Paint()
        ..isAntiAlias = true
        ..color = const Color(0xFFFFE5AE).withValues(alpha: 0.80)
        ..strokeWidth = (w * 0.03).clamp(1.0, 1.5)
        ..strokeCap = StrokeCap.round,
    );

    // Bintang fajar kecil di kiri atas
    _drawSparkleStar(canvas, Offset(w * 0.25, h * 0.24), w * 0.065, const Color(0xFFFFF5D6));
  }

  void _drawDzuhurZenith(Canvas canvas, double w, double h) {
    final c = Offset(w * 0.5, h * 0.5);
    // Halo korona hangat
    canvas.drawCircle(
      c,
      w * 0.40,
      Paint()
        ..isAntiAlias = true
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF3B0).withValues(alpha: 0.55),
            const Color(0xFFFFD166).withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: w * 0.40)),
    );

    // 8 sinar simetris tajam
    final rayPaint = Paint()
      ..isAntiAlias = true
      ..color = const Color(0xFFFFF5C8).withValues(alpha: 0.90)
      ..strokeWidth = (w * 0.038).clamp(1.2, 2.0)
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 8; i++) {
      final a = (i / 8) * math.pi * 2;
      canvas.drawLine(
        Offset(c.dx + math.cos(a) * w * 0.25, c.dy + math.sin(a) * w * 0.25),
        Offset(c.dx + math.cos(a) * w * 0.35, c.dy + math.sin(a) * w * 0.35),
        rayPaint,
      );
    }

    // Cakram matahari penuh
    canvas.drawCircle(
      c,
      w * 0.19,
      Paint()
        ..isAntiAlias = true
        ..shader = const RadialGradient(
          center: Alignment(-0.25, -0.25),
          colors: [Color(0xFFFFFBE6), Color(0xFFFFD15C), Color(0xFFF5A623)],
        ).createShader(Rect.fromCircle(center: c, radius: w * 0.19)),
    );
  }

  void _drawDhuhaMorning(Canvas canvas, double w, double h) {
    final c = Offset(w * 0.50, h * 0.44);
    canvas.drawCircle(
      c,
      w * 0.36,
      Paint()
        ..isAntiAlias = true
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF0B8).withValues(alpha: 0.60),
            const Color(0xFFFFC966).withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: w * 0.36)),
    );
    canvas.drawCircle(
      c,
      w * 0.19,
      Paint()
        ..isAntiAlias = true
        ..shader = const RadialGradient(
          colors: [Color(0xFFFFFBE8), Color(0xFFFFCE63)],
        ).createShader(Rect.fromCircle(center: c, radius: w * 0.19)),
    );
    // Garis awan pagi halus di bawah
    final cloudPaint = Paint()
      ..isAntiAlias = true
      ..color = Colors.white.withValues(alpha: 0.52);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.22, h * 0.68, w * 0.78, h * 0.79),
        Radius.circular(w * 0.08),
      ),
      cloudPaint,
    );
  }

  void _drawAsharAfternoon(Canvas canvas, double w, double h) {
    final c = Offset(w * 0.56, h * 0.46);
    canvas.drawCircle(
      c,
      w * 0.38,
      Paint()
        ..isAntiAlias = true
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFE09E).withValues(alpha: 0.58),
            const Color(0xFFE88F38).withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: w * 0.38)),
    );

    final rayPaint = Paint()
      ..isAntiAlias = true
      ..color = const Color(0xFFFFEAC0).withValues(alpha: 0.78)
      ..strokeWidth = (w * 0.032).clamp(1.1, 1.8)
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 6; i++) {
      final a = -math.pi * 0.95 + (i * math.pi * 0.22);
      canvas.drawLine(
        Offset(c.dx + math.cos(a) * w * 0.23, c.dy + math.sin(a) * w * 0.23),
        Offset(c.dx + math.cos(a) * w * 0.31, c.dy + math.sin(a) * w * 0.31),
        rayPaint,
      );
    }

    canvas.drawCircle(
      c,
      w * 0.19,
      Paint()
        ..isAntiAlias = true
        ..shader = const RadialGradient(
          center: Alignment(-0.2, -0.2),
          colors: [Color(0xFFFFF4D1), Color(0xFFFFB84D), Color(0xFFE57A25)],
        ).createShader(Rect.fromCircle(center: c, radius: w * 0.19)),
    );

    // Siluet awan senja lembut di kiri bawah
    final cloud = Path()
      ..moveTo(w * 0.16, h * 0.74)
      ..quadraticBezierTo(w * 0.28, h * 0.60, w * 0.44, h * 0.66)
      ..quadraticBezierTo(w * 0.58, h * 0.62, w * 0.68, h * 0.74)
      ..close();
    canvas.drawPath(
      cloud,
      Paint()
        ..isAntiAlias = true
        ..color = Colors.white.withValues(alpha: 0.30),
    );
  }

  /// Maghrib: Senja matahari terbenam di ufuk bawah + Bulan Sabit (Hilal) muncul menandai masuk malam.
  void _drawMaghribDuskMoon(Canvas canvas, double w, double h) {
    final horizonY = h * 0.76;

    // Pendar jingga-merah matahari terbenam di garis ufuk bawah
    final horizonGlow = Offset(w * 0.5, horizonY);
    canvas.drawCircle(
      horizonGlow,
      w * 0.44,
      Paint()
        ..isAntiAlias = true
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFF9B63).withValues(alpha: 0.72),
            const Color(0xFFD95848).withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: horizonGlow, radius: w * 0.44)),
    );

    // Garis ufuk senja tipis
    canvas.drawRect(
      Rect.fromLTRB(0, horizonY, w, h),
      Paint()
        ..isAntiAlias = true
        ..color = const Color(0xFF17122D).withValues(alpha: 0.68),
    );
    canvas.drawLine(
      Offset(w * 0.14, horizonY),
      Offset(w * 0.86, horizonY),
      Paint()
        ..isAntiAlias = true
        ..color = const Color(0xFFFFBC8A).withValues(alpha: 0.65)
        ..strokeWidth = (w * 0.028).clamp(1.0, 1.5)
        ..strokeCap = StrokeCap.round,
    );

    // Bulan sabit (Hilal) bercahaya di langit senja
    _drawCrispCrescent(
      canvas,
      center: Offset(w * 0.46, h * 0.42),
      radius: w * 0.21,
      color: const Color(0xFFFFEFC6),
      haloColor: const Color(0xFFFFD89B),
    );

    // Bintang senja di kanan atas
    _drawSparkleStar(canvas, Offset(w * 0.72, h * 0.28), w * 0.075, const Color(0xFFFFF3D1));
  }

  void _drawNightMoonAndStars(
    Canvas canvas,
    double w,
    double h, {
    bool deepNight = true,
  }) {
    _drawCrispCrescent(
      canvas,
      center: Offset(w * 0.46, h * 0.50),
      radius: w * 0.23,
      color: deepNight ? const Color(0xFFF6F2DC) : const Color(0xFFFFEBC2),
      haloColor: const Color(0xFF9AC5FF),
    );

    _drawSparkleStar(canvas, Offset(w * 0.73, h * 0.28), w * 0.08, const Color(0xFFFFF7DC));
    _drawSparkleStar(canvas, Offset(w * 0.24, h * 0.24), w * 0.055, const Color(0xFFD8E8FF));
    canvas.drawCircle(
      Offset(w * 0.74, h * 0.68),
      w * 0.028,
      Paint()
        ..isAntiAlias = true
        ..color = const Color(0xFFDCEBFF).withValues(alpha: 0.85),
    );
  }

  void _drawJenazahCrescent(Canvas canvas, double w, double h) {
    _drawCrispCrescent(
      canvas,
      center: Offset(w * 0.50, h * 0.50),
      radius: w * 0.22,
      color: const Color(0xFFE8EEF5),
      haloColor: const Color(0xFFB4C8DE),
    );
  }

  void _drawRawatibDomeGlow(Canvas canvas, double w, double h) {
    final c = Offset(w * 0.5, h * 0.46);
    canvas.drawCircle(
      c,
      w * 0.34,
      Paint()
        ..isAntiAlias = true
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFE4A3).withValues(alpha: 0.45),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: c, radius: w * 0.34)),
    );
    _drawSparkleStar(canvas, c, w * 0.22, const Color(0xFFFFECC2));
  }

  void _drawCrispCrescent(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color color,
    required Color haloColor,
  }) {
    // Halo lembut bulan
    canvas.drawCircle(
      center,
      radius * 1.55,
      Paint()
        ..isAntiAlias = true
        ..shader = RadialGradient(
          colors: [
            haloColor.withValues(alpha: 0.34),
            haloColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 1.55)),
    );

    // Bulan sabit geometris tajam via Path.combine(difference)
    final fullMoon = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    final cutout = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(center.dx + radius * 0.44, center.dy - radius * 0.16),
          radius: radius * 0.88,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, fullMoon, cutout);
    canvas.drawPath(
      crescent,
      Paint()
        ..isAntiAlias = true
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  void _drawSparkleStar(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..isAntiAlias = true
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _CelestialPrayerPainter oldDelegate) =>
      oldDelegate.prayerKey != prayerKey || oldDelegate.radius != radius;
}
