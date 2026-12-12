import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:just_audio/just_audio.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../theme/app_settings_controller.dart';
import 'prayer_time_service.dart';

/// Pilihan suara Adzan merdu & autentik yang tertanam offline di aplikasi
/// sekaligus terdaftar sebagai suara notifikasi Android (res/raw/*.mp3).
class AdzanVoiceOption {
  final String id;
  final String name;
  final String muadzin;
  final String origin;
  final String assetPath;
  final String rawResourceName;
  final String channelId;

  const AdzanVoiceOption({
    required this.id,
    required this.name,
    required this.muadzin,
    required this.origin,
    required this.assetPath,
    required this.rawResourceName,
    required this.channelId,
  });
}

const List<AdzanVoiceOption> kAdzanVoiceCatalog = [
  AdzanVoiceOption(
    id: 'adzan_makkah',
    name: 'Adzan Masjidil Haram',
    muadzin: 'Muadzin Makkah Al-Mukarramah',
    origin: 'Makkah',
    assetPath: 'assets/audio/adzan/adzan_makkah.mp3',
    rawResourceName: 'adzan_makkah',
    channelId: 'adzan_channel_makkah_v2',
  ),
  AdzanVoiceOption(
    id: 'adzan_madinah',
    name: 'Adzan Masjid Nabawi',
    muadzin: 'Muadzin Madinah Al-Munawwarah',
    origin: 'Madinah',
    assetPath: 'assets/audio/adzan/adzan_madinah.mp3',
    rawResourceName: 'adzan_madinah',
    channelId: 'adzan_channel_madinah_v2',
  ),
  AdzanVoiceOption(
    id: 'adzan_mishary',
    name: 'Adzan Misyari Al-Afasy',
    muadzin: 'Syaikh Misyari Rasyid Al-Afasy',
    origin: 'Kuwait • Merdu',
    assetPath: 'assets/audio/adzan/adzan_mishary.mp3',
    rawResourceName: 'adzan_mishary',
    channelId: 'adzan_channel_mishary_v2',
  ),
  AdzanVoiceOption(
    id: 'adzan_alaqsa',
    name: 'Adzan Masjidil Aqsa',
    muadzin: 'Muadzin Baitul Maqdis',
    origin: 'Al-Quds',
    assetPath: 'assets/audio/adzan/adzan_alaqsa.mp3',
    rawResourceName: 'adzan_alaqsa',
    channelId: 'adzan_channel_alaqsa_v2',
  ),
  AdzanVoiceOption(
    id: 'adzan_qatami',
    name: 'Adzan Nasser Al-Qatami',
    muadzin: 'Syaikh Nasser Al-Qatami',
    origin: 'Riyadh • Khusyuk',
    assetPath: 'assets/audio/adzan/adzan_qatami.mp3',
    rawResourceName: 'adzan_qatami',
    channelId: 'adzan_channel_qatami_v2',
  ),
  AdzanVoiceOption(
    id: 'adzan_mesir',
    name: 'Adzan Kairo Klasik',
    muadzin: 'Muadzin Masjid Kairo',
    origin: 'Mesir',
    assetPath: 'assets/audio/adzan/adzan_mesir.mp3',
    rawResourceName: 'adzan_mesir',
    channelId: 'adzan_channel_mesir_v2',
  ),
];

/// Handler background ketika pengguna menekan tombol "Matikan Adzan Saat Ini"
/// pada notifikasi Android saat aplikasi sedang tertutup/di background.
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  if (response.actionId == HapticAndReminderService.stopAdzanActionId) {
    final plugin = FlutterLocalNotificationsPlugin();
    if (response.id != null) {
      plugin.cancel(response.id!);
    }
  }
}

class HapticAndReminderService {
  HapticAndReminderService._();
  static final HapticAndReminderService instance = HapticAndReminderService._();

  static const String stopAdzanActionId = 'stop_adzan_now';
  static const String _warningChannelId = 'prayer_end_warning_v1';

  static const MethodChannel _hapticChannel =
      MethodChannel('com.tuntunansholat/haptics');

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  final AudioPlayer _adzanPreviewPlayer = AudioPlayer();
  final ValueNotifier<bool> isAdzanPlayingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<String?> playingAdzanIdNotifier =
      ValueNotifier<String?>(null);

  bool _initialized = false;
  int _previewSessionId = 0;

  static AdzanVoiceOption voiceById(String? id) {
    if (id == null || id.isEmpty) return kAdzanVoiceCatalog.first;
    for (final v in kAdzanVoiceCatalog) {
      if (v.id == id) return v;
    }
    return kAdzanVoiceCatalog.first;
  }

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    try {
      tz_data.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    } catch (_) {}

    try {
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const settings = InitializationSettings(android: androidInit);
      await _notifications.initialize(
        settings,
        onDidReceiveNotificationResponse: _handleNotificationResponse,
        onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
      );

      final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();

      // Daftarkan channel notifikasi Android terpisah untuk tiap pilihan suara Adzan
      // agar pergantian suara Adzan langsung aktif di notifikasi Android 8+.
      for (final voice in kAdzanVoiceCatalog) {
        final channel = AndroidNotificationChannel(
          voice.channelId,
          'Adzan • ${voice.name}',
          description:
              'Pengingat waktu sholat dengan suara ${voice.name} (${voice.muadzin}).',
          importance: Importance.max,
          playSound: true,
          sound: RawResourceAndroidNotificationSound(voice.rawResourceName),
          audioAttributesUsage: AudioAttributesUsage.alarm,
        );
        await androidPlugin?.createNotificationChannel(channel);
      }
    } catch (_) {
      // Aman diabaikan saat unit/widget test non-Android
    }

    _adzanPreviewPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        isAdzanPlayingNotifier.value = false;
        playingAdzanIdNotifier.value = null;
      }
    });
  }

  void _handleNotificationResponse(NotificationResponse response) {
    if (response.actionId == stopAdzanActionId) {
      stopCurrentAdzan(notificationId: response.id);
    }
  }

  /// Memutar / menghentikan preview langsung suara Adzan di dalam aplikasi (offline instan).
  Future<void> togglePreviewAdzan(String adzanId) async {
    await init();
    if (playingAdzanIdNotifier.value == adzanId && isAdzanPlayingNotifier.value) {
      await stopCurrentAdzan();
      return;
    }

    final voice = voiceById(adzanId);
    final session = ++_previewSessionId;
    try {
      await _adzanPreviewPlayer.stop();
      if (session != _previewSessionId) return;
      playingAdzanIdNotifier.value = voice.id;
      isAdzanPlayingNotifier.value = true;
      await _adzanPreviewPlayer.setAudioSource(
        AudioSource.asset(voice.assetPath),
      );
      if (session != _previewSessionId) return;
      await _adzanPreviewPlayer.play();
    } catch (_) {
      if (session == _previewSessionId) {
        playingAdzanIdNotifier.value = null;
        isAdzanPlayingNotifier.value = false;
      }
    }
  }

  /// Menghentikan suara Adzan yang sedang berbunyi untuk waktu sholat saat ini saja
  /// (tanpa menonaktifkan jadwal Adzan sholat berikutnya).
  Future<void> stopCurrentAdzan({int? notificationId}) async {
    _previewSessionId++;
    try {
      await _adzanPreviewPlayer.stop();
    } catch (_) {}
    isAdzanPlayingNotifier.value = false;
    playingAdzanIdNotifier.value = null;
    try {
      if (notificationId != null) {
        await _notifications.cancel(notificationId);
      } else {
        await _notifications.cancel(9100);
      }
    } catch (_) {}
  }

  AndroidNotificationDetails _buildAdzanAndroidDetails(AdzanVoiceOption voice) {
    return AndroidNotificationDetails(
      voice.channelId,
      'Adzan • ${voice.name}',
      channelDescription:
          'Memutar kumandang ${voice.name} saat masuk waktu sholat disertai tombol Matikan Adzan Saat Ini.',
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      sound: RawResourceAndroidNotificationSound(voice.rawResourceName),
      audioAttributesUsage: AudioAttributesUsage.alarm,
      autoCancel: true,
      actions: const <AndroidNotificationAction>[
        AndroidNotificationAction(
          stopAdzanActionId,
          'Matikan Adzan Saat Ini',
          cancelNotification: true,
          showsUserInterface: false,
        ),
      ],
    );
  }

  /// Memicu notifikasi pengingat Adzan langsung + memutar preview suara Adzan pilihan
  /// sehingga pengguna langsung mendengar suara & bisa menguji tombol "Matikan Adzan Saat Ini".
  Future<void> triggerAdzanPreviewNotification({
    required String userName,
    required String prayerName,
    required String regionName,
    required String endTimeFormatted,
    String adzanId = 'adzan_makkah',
  }) async {
    await init();
    final voice = voiceById(adzanId);
    final details = NotificationDetails(android: _buildAdzanAndroidDetails(voice));
    try {
      await _notifications.show(
        9100,
        'Allahu Akbar — Masuk Waktu Sholat $prayerName',
        '$userName • ${voice.name} • $regionName (Batas akhir $endTimeFormatted). Ketuk "Matikan Adzan Saat Ini" untuk berhenti.',
        details,
      );
    } catch (_) {}

    // Pastikan suara preview Adzan langsung terdengar di aplikasi juga
    if (playingAdzanIdNotifier.value != voice.id || !isAdzanPlayingNotifier.value) {
      await togglePreviewAdzan(voice.id);
    }
  }

  /// Menjadwalkan Adzan untuk 5 waktu sholat sesuai pilihan suara Adzan aktif
  /// (masing-masing dengan tombol "Matikan Adzan Saat Ini") serta pengingat 20 menit sebelum berakhir.
  Future<void> scheduleAdzanPrayerReminders({
    required String userName,
    required String regionName,
    required DailySyafiiSchedule schedule,
    required Map<String, bool> enabledMap,
    String adzanId = 'adzan_makkah',
  }) async {
    await init();
    await cancelAllReminders();

    final voice = voiceById(adzanId);
    final adzanDetails = NotificationDetails(
      android: _buildAdzanAndroidDetails(voice),
    );

    const warningDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        _warningChannelId,
        'Pengingat Batas Akhir Sholat',
        channelDescription:
            'Pengingat 20 menit sebelum batas akhir waktu sholat (Matahari Terbit/Terbenam).',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    final now = DateTime.now();
    int notifId = 200;

    for (final p in schedule.prayers) {
      if (enabledMap[p.key] == false) continue;

      if (p.startTime.isAfter(now)) {
        try {
          await _notifications.zonedSchedule(
            notifId++,
            'Allahu Akbar — Waktunya Sholat ${p.name}',
            '$userName • $regionName (${PrayerTimeService.formatTime(p.startTime)}). ${p.endTimeLabel} pukul ${PrayerTimeService.formatTime(p.endTime)}.',
            tz.TZDateTime.from(p.startTime, tz.local),
            adzanDetails,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        } catch (_) {}
      }

      final warningTime = p.endTime.subtract(const Duration(minutes: 20));
      if (warningTime.isAfter(now)) {
        try {
          await _notifications.zonedSchedule(
            notifId++,
            '20 Menit Menuju Batas Akhir Sholat ${p.name}',
            '$userName, ${p.endTimeLabel} pukul ${PrayerTimeService.formatTime(p.endTime)}. Mari segera tunaikan sholat.',
            tz.TZDateTime.from(warningTime, tz.local),
            warningDetails,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        } catch (_) {}
      }
    }
  }

  Future<void> cancelAllReminders() async {
    try {
      await _notifications.cancelAll();
    } catch (_) {}
  }

  /// Getaran nyata seperti ketukan butir tasbih asli melalui Android VibrationEffect.
  Future<void> triggerTasbihTick(HapticLevel level) async {
    if (level == HapticLevel.off) return;
    final int durationMs;
    final int amplitude;
    switch (level) {
      case HapticLevel.soft:
        durationMs = 12;
        amplitude = 65;
      case HapticLevel.medium:
        durationMs = 20;
        amplitude = 135;
      case HapticLevel.strong:
        durationMs = 30;
        amplitude = 220;
      case HapticLevel.off:
        return;
    }

    try {
      await _hapticChannel.invokeMethod('tick', {
        'durationMs': durationMs,
        'amplitude': amplitude,
      });
    } catch (_) {
      switch (level) {
        case HapticLevel.soft:
          await HapticFeedback.selectionClick();
        case HapticLevel.medium:
          await HapticFeedback.lightImpact();
        case HapticLevel.strong:
          await HapticFeedback.mediumImpact();
        case HapticLevel.off:
          break;
      }
    }
  }

  /// Getaran ganda tegas saat mencapai target 33 / 99 / 100 dzikir.
  Future<void> triggerTasbihMilestone(HapticLevel level) async {
    if (level == HapticLevel.off) return;
    try {
      await _hapticChannel.invokeMethod('milestone');
    } catch (_) {
      await HapticFeedback.heavyImpact();
    }
  }
}
