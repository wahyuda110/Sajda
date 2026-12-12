import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/services/quran_offline_repository.dart';
import 'core/theme/app_settings_controller.dart';
import 'core/theme/sacred_glass_theme.dart';
import 'core/widgets/liquid_glass_widgets.dart';
import 'core/widgets/sacred_icons.dart';
import 'features/calendar/islamic_calendar_screen.dart';
import 'features/dzikir/dzikir_screen.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/sholat/sholat_screen.dart';
import 'features/splash/sajda_splash_screen.dart';
import 'features/surah/surah_doa_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final settings = AppSettingsController();
  // Langsung tampilkan animasi Splash HD Sajda di frame pertama (<150ms)
  // sementara layanan inti, preferensi, dan Al-Qur'an 30 Juz diinisialisasi mulus di latar.
  runApp(
    BelajarSholatApp(
      settings: settings,
      showSplash: true,
      bootstrapOnSplash: true,
    ),
  );
}

/// ScrollBehavior stabil tanpa StretchingOverscrollIndicator (Android 12+)
/// agar BackdropFilter pada LiquidGlassCard tidak pernah berubah transparan
/// atau berkedip saat layar digeser ke bawah maupun ditarik.
class SacredScrollBehavior extends MaterialScrollBehavior {
  const SacredScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const ClampingScrollPhysics();
  }
}

class BelajarSholatApp extends StatefulWidget {
  final AppSettingsController settings;
  final bool showSplash;
  final bool bootstrapOnSplash;

  const BelajarSholatApp({
    super.key,
    required this.settings,
    this.showSplash = false,
    this.bootstrapOnSplash = false,
  });

  @override
  State<BelajarSholatApp> createState() => _BelajarSholatAppState();
}

class _BelajarSholatAppState extends State<BelajarSholatApp> {
  late bool _showingSplash;

  @override
  void initState() {
    super.initState();
    _showingSplash = widget.showSplash;
    if (!_showingSplash) {
      QuranOfflineRepository.instance.loadAllSurahs();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) {
        final palette = widget.settings.palette;

        SystemChrome.setSystemUIOverlayStyle(
          SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent,
            statusBarIconBrightness: _showingSplash || palette.isDark
                ? Brightness.light
                : Brightness.dark,
            systemNavigationBarIconBrightness: _showingSplash || palette.isDark
                ? Brightness.light
                : Brightness.dark,
          ),
        );

        final Widget activeHome = _showingSplash
            ? SajdaLaunchSplash(
                key: const ValueKey('sajda_splash'),
                settings: widget.settings,
                bootstrapServices: widget.bootstrapOnSplash,
                onCompleted: () {
                  if (mounted) setState(() => _showingSplash = false);
                },
              )
            : (widget.settings.hasCompletedOnboarding
                ? MainNavigationShell(
                    key: const ValueKey('sajda_main'),
                    settings: widget.settings,
                    palette: palette,
                  )
                : OnboardingScreen(
                    key: const ValueKey('sajda_onboarding'),
                    settings: widget.settings,
                    palette: palette,
                  ));

        return MaterialApp(
          title: 'Sajda',
          debugShowCheckedModeBanner: false,
          scrollBehavior: const SacredScrollBehavior(),
          theme: palette.buildThemeData(),
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: activeHome,
          ),
        );
      },
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  final AppSettingsController settings;
  final SacredGlassPalette palette;

  const MainNavigationShell({
    super.key,
    required this.settings,
    required this.palette,
  });

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentTab = 0;

  static const List<SacredNavItemData> _navItems = [
    SacredNavItemData(label: 'Beranda', iconType: SacredIconType.mihrab),
    SacredNavItemData(label: 'Sholat', iconType: SacredIconType.kaabah),
    SacredNavItemData(label: 'Al-Qur\'an', iconType: SacredIconType.mushaf),
    SacredNavItemData(label: 'Kalender', iconType: SacredIconType.hilalCalendar),
    SacredNavItemData(label: 'Dzikir', iconType: SacredIconType.tasbih),
  ];

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(settings: widget.settings),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = widget.settings;

    final screens = [
      HomeScreen(
        settings: s,
        palette: p,
        isVisible: _currentTab == 0,
        onNavigateTab: (idx) => setState(() => _currentTab = idx),
        onOpenSettings: _openSettings,
      ),
      SholatScreen(settings: s, palette: p),
      SurahDoaScreen(settings: s, palette: p),
      IslamicCalendarScreen(settings: s, palette: p),
      DzikirScreen(settings: s, palette: p),
    ];

    return SacredLiquidBackground(
      palette: p,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _currentTab,
            children: screens,
          ),
        ),
        bottomNavigationBar: LiquidGlassBottomNav(
          currentIndex: _currentTab,
          onChanged: (idx) => setState(() => _currentTab = idx),
          palette: p,
          settings: s,
          items: _navItems,
        ),
      ),
    );
  }
}
