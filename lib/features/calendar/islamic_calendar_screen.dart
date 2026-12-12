import 'package:flutter/material.dart';

import '../../core/services/islamic_calendar_api_service.dart';
import '../../core/theme/app_settings_controller.dart';
import '../../core/theme/sacred_glass_theme.dart';
import '../../core/utils/hijri_date.dart';
import '../../core/widgets/liquid_glass_widgets.dart';
import '../../core/widgets/sacred_icons.dart';

/// Kalender Islam 100% Bahasa Indonesia (Sinkronisasi Langsung API AlAdhan).
class IslamicCalendarScreen extends StatefulWidget {
  final AppSettingsController settings;
  final SacredGlassPalette palette;

  const IslamicCalendarScreen({
    super.key,
    required this.settings,
    required this.palette,
  });

  @override
  State<IslamicCalendarScreen> createState() => _IslamicCalendarScreenState();
}

class _IslamicCalendarScreenState extends State<IslamicCalendarScreen> {
  late int _year;
  late int _month;
  IslamicCalendarMonthResult? _monthData;
  IslamicCalendarDay? _selectedDay;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _year = now.year;
    _month = now.month;
    _loadMonth();
  }

  Future<void> _loadMonth() async {
    setState(() => _loading = true);
    final res = await IslamicCalendarApiService.fetchMonth(
      year: _year,
      month: _month,
    );
    if (!mounted) return;
    final now = DateTime.now();
    IslamicCalendarDay? initialSelected;
    for (final d in res.days) {
      if (d.gregorianDate.year == now.year &&
          d.gregorianDate.month == now.month &&
          d.gregorianDate.day == now.day) {
        initialSelected = d;
        break;
      }
    }
    setState(() {
      _monthData = res;
      _selectedDay =
          initialSelected ?? (res.days.isNotEmpty ? res.days.first : null);
      _loading = false;
    });
  }

  void _shiftMonth(int delta) {
    final dt = DateTime(_year, _month + delta, 1);
    _year = dt.year;
    _month = dt.month;
    _loadMonth();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = widget.settings;
    final monthName = HijriDateInfo.indonesianMonths[(_month - 1).clamp(0, 11)];
    final data = _monthData;

    String hijriHeaderRange = '';
    if (data != null && data.days.isNotEmpty) {
      final first = data.days.first;
      final last = data.days.last;
      if (first.hijriMonth == last.hijriMonth) {
        hijriHeaderRange = '${first.hijriMonthNameId} ${first.hijriYear} H';
      } else {
        hijriHeaderRange =
            '${first.hijriMonthNameId} – ${last.hijriMonthNameId} ${last.hijriYear} H';
      }
    }

    final importantDays = (data?.days ?? const <IslamicCalendarDay>[])
        .where((d) => d.events.isNotEmpty)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 108),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kalender Hijriah',
                    style: p.uiStyle(fontSize: 22, weight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    data == null
                        ? 'Menyinkronkan kalender...'
                        : data.isFromLiveApi
                            ? 'Tersinkron Live • Indonesia'
                            : 'Mode Offline • Lokal',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: p.uiStyle(
                      fontSize: 11.8,
                      color: p.iconPrimary,
                      weight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            LiquidGlassPillButton(
              label: 'Hari Ini',
              palette: p,
              selected: true,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
              onTap: () {
                final now = DateTime.now();
                _year = now.year;
                _month = now.month;
                _loadMonth();
              },
            ),
          ],
        ),
        const SizedBox(height: 12),

        LiquidGlassCard(
          palette: p,
          blurSigma: s.glassBlur,
          opacity: s.glassOpacity,
          borderRadius: 24,
          elevated: true,
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.chevron_left_rounded, color: p.accent),
                    onPressed: () => _shiftMonth(-1),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          '$monthName $_year',
                          style: p.uiStyle(fontSize: 16.5, weight: FontWeight.w800),
                        ),
                        if (hijriHeaderRange.isNotEmpty)
                          Text(
                            hijriHeaderRange,
                            style: p.uiStyle(
                              fontSize: 12.2,
                              weight: FontWeight.w700,
                              color: p.gold,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.chevron_right_rounded, color: p.accent),
                    onPressed: () => _shiftMonth(1),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Row(
                children: ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Ahad']
                    .map(
                      (h) => Expanded(
                        child: Center(
                          child: Text(
                            h,
                            style: p.uiStyle(
                              fontSize: 11,
                              weight: FontWeight.w700,
                              color: h == 'Jum' ? p.accent : p.inkSecondary,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),

              if (_loading)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: CircularProgressIndicator(color: p.gold),
                )
              else if (data != null)
                _buildCalendarGrid(data.days, p),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (_selectedDay != null) ...[
          LiquidGlassCard(
            palette: p,
            blurSigma: s.glassBlur,
            opacity: s.glassOpacity,
            borderRadius: 22,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SacredIcon(
                      SacredIconType.hilalCalendar,
                      size: 20,
                      color: p.gold,
                      filled: true,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        HijriDateInfo.formatGregorianIndonesian(
                          _selectedDay!.gregorianDate,
                        ),
                        style: p.uiStyle(fontSize: 14.5, weight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Tanggal Hijriyah: ${_selectedDay!.hijriFormatted}',
                  style: p.uiStyle(
                    fontSize: 13.5,
                    weight: FontWeight.w700,
                    color: p.accent,
                  ),
                ),
                if (_selectedDay!.events.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _selectedDay!.events
                        .map(
                          (e) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: p.gold.withValues(alpha: 0.2),
                              border: Border.all(
                                color: p.gold.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Text(
                              e,
                              style: p.uiStyle(
                                fontSize: 11.8,
                                weight: FontWeight.w700,
                                color: p.gold,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ] else ...[
                  const SizedBox(height: 6),
                  Text(
                    _selectedDay!.gregorianDate.weekday == DateTime.monday ||
                            _selectedDay!.gregorianDate.weekday == DateTime.thursday
                        ? 'Hari Sunnah: Dianjurkan Puasa Sunnah Senin–Kamis.'
                        : _selectedDay!.gregorianDate.weekday == DateTime.friday
                            ? 'Hari Jumat Mubarak: Perbanyak shalawat dan membaca Surah Al-Kahfi.'
                            : 'Tidak ada peringatan hari besar khusus pada tanggal ini.',
                    style: p.uiStyle(fontSize: 12, color: p.inkSecondary),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        Text(
          'Hari Besar & Puasa Sunnah Bulan Ini',
          style: p.uiStyle(fontSize: 15.5, weight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        if (importantDays.isEmpty)
          LiquidGlassCard(
            palette: p,
            blurSigma: s.glassBlur,
            opacity: s.glassOpacity,
            borderRadius: 18,
            padding: const EdgeInsets.all(14),
            child: Text(
              'Puasa sunnah Senin dan Kamis tetap dianjurkan setiap pekan.',
              style: p.uiStyle(fontSize: 12.5, color: p.inkSecondary),
            ),
          )
        else
          ...importantDays.map((day) {
            return LiquidGlassCard(
              palette: p,
              blurSigma: s.glassBlur,
              opacity: s.glassOpacity,
              borderRadius: 18,
              useBackdropBlur: false,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              onTap: () => setState(() => _selectedDay = day),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      color: (day.isAyyamulBidh ? p.accent : p.gold)
                          .withValues(alpha: 0.18),
                    ),
                    child: Text(
                      '${day.gregorianDate.day}',
                      style: p.uiStyle(
                        fontSize: 15,
                        weight: FontWeight.w800,
                        color: day.isAyyamulBidh ? p.accent : p.gold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          day.events.join(' • '),
                          style: p.uiStyle(fontSize: 13.5, weight: FontWeight.w700),
                        ),
                        Text(
                          '${HijriDateInfo.formatGregorianIndonesian(day.gregorianDate)}  •  ${day.hijriFormatted}',
                          style: p.uiStyle(fontSize: 11.2, color: p.inkSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _buildCalendarGrid(List<IslamicCalendarDay> days, SacredGlassPalette p) {
    if (days.isEmpty) return const SizedBox.shrink();
    final firstWeekday = days.first.gregorianDate.weekday;
    final leadingBlanks = firstWeekday - 1;
    final totalCells = leadingBlanks + days.length;
    final now = DateTime.now();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 6,
        crossAxisSpacing: 4,
        childAspectRatio: 0.94,
      ),
      itemCount: totalCells,
      itemBuilder: (_, idx) {
        if (idx < leadingBlanks) return const SizedBox.shrink();
        final day = days[idx - leadingBlanks];
        final isToday = day.gregorianDate.year == now.year &&
            day.gregorianDate.month == now.month &&
            day.gregorianDate.day == now.day;
        final isSelected = _selectedDay?.gregorianDate == day.gregorianDate;
        final hasEvent = day.events.isNotEmpty;
        final isFriday = day.gregorianDate.weekday == DateTime.friday;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _selectedDay = day),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: isSelected
                  ? p.accent
                  : isToday
                      ? p.iconPrimary.withValues(alpha: p.isDark ? 0.20 : 0.14)
                      : Colors.transparent,
              border: isToday && !isSelected
                  ? Border.all(
                      color: p.iconPrimary.withValues(alpha: 0.55),
                      width: 1.0,
                    )
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${day.gregorianDate.day}',
                  style: p.uiStyle(
                    fontSize: 13.2,
                    weight:
                        isToday || isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected
                        ? (p.isDark ? const Color(0xFF0A0E14) : Colors.white)
                        : isFriday
                            ? p.iconPrimary
                            : p.inkPrimary,
                  ),
                ),
                Text(
                  '${day.hijriDay}',
                  style: p.uiStyle(
                    fontSize: 9.6,
                    weight: FontWeight.w600,
                    color: isSelected
                        ? (p.isDark
                            ? const Color(0xFF0A0E14).withValues(alpha: 0.78)
                            : Colors.white.withValues(alpha: 0.88))
                        : p.inkSecondary,
                  ),
                ),
                if (hasEvent)
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? (p.isDark ? const Color(0xFF0A0E14) : Colors.white)
                          : p.iconSecondary,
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
