import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../../data/models/islamic_content_models.dart';
import '../services/offline_resource_service.dart';
import '../theme/app_settings_controller.dart';
import '../theme/sacred_glass_theme.dart';
import 'liquid_glass_widgets.dart';
import 'sacred_icons.dart';

/// Pemutar Bacaan & Voice Over Suara Manusia Asli (100% Real Human Voice — NOL TTS/AI):
/// - Hanya menampilkan 2 kontrol inti: **Putar Suara** & **Lihat Arti** (tampilan Arab/Latin diatur di Setelan).
/// - Mendukung audio rekaman manusia asli bawaan (`asset:///assets/audio/human/...` — langsung offline),
///   audio hasil unduhan offline (`OfflineResourceService`), dan stream studio Qari/Syaikh asli.
/// - Mengikuti lirik & otomatis menggulir halus ke kalimat/ayat yang sedang dibaca (`auto-follow`).
class VoLyricPlayerCard extends StatefulWidget {
  final RecitationItem recitation;
  final AppSettingsController settings;
  final SacredGlassPalette palette;
  final bool isActiveStep;

  const VoLyricPlayerCard({
    super.key,
    required this.recitation,
    required this.settings,
    required this.palette,
    this.isActiveStep = true,
  });

  @override
  State<VoLyricPlayerCard> createState() => _VoLyricPlayerCardState();
}

class _VoLyricPlayerCardState extends State<VoLyricPlayerCard> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<Duration>? _posSub;
  Completer<void>? _segmentDoneCompleter;

  bool _isPlaying = false;
  bool _isLoadingAudio = false;
  bool _showMeaning = false;
  int _activeSegmentIdx = -1;
  double _activeSegmentProgress = 0.0;
  int _activeSegmentDurationMs = 1;
  int _playSessionId = 0;

  final Map<int, GlobalKey> _segmentKeys = {};

  bool get _hasRealHumanAudio =>
      widget.recitation.segments.any((s) => s.audioUrl != null && s.audioUrl!.isNotEmpty);

  @override
  void initState() {
    super.initState();
    _showMeaning = widget.settings.readingMode == ReadingDisplayMode.all;
  }

  @override
  void didUpdateWidget(covariant VoLyricPlayerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recitation.id != widget.recitation.id) {
      _stopAll();
      _segmentKeys.clear();
    }
    if (oldWidget.isActiveStep && !widget.isActiveStep && _isPlaying) {
      _stopAll();
    }
    if (oldWidget.settings.readingMode != widget.settings.readingMode) {
      _showMeaning = widget.settings.readingMode == ReadingDisplayMode.all;
    }
  }

  @override
  void dispose() {
    _playSessionId++;
    final pending = _segmentDoneCompleter;
    _segmentDoneCompleter = null;
    if (pending != null && !pending.isCompleted) {
      pending.complete();
    }
    _stateSub?.cancel();
    _posSub?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  AudioSource? _sourceForSegment(RecitationSegment seg) {
    final raw = seg.audioUrl?.trim();
    if (raw == null || raw.isEmpty) return null;

    // 1. Audio rekaman manusia asli bawaan APK (100% offline instan)
    if (raw.startsWith('asset:///')) {
      final assetPath = raw.substring('asset:///'.length);
      return AudioSource.asset(assetPath);
    }

    // 2. Cek file unduhan offline permanen (jika pengguna sudah unduh di Setelan)
    final localFile = OfflineResourceService.instance.localFileForUrlSync(raw);
    if (localFile != null) {
      return AudioSource.file(localFile.path);
    }

    // 3. Stream studio Qari / Syaikh asli
    if (raw.startsWith('http')) {
      return AudioSource.uri(Uri.parse(raw));
    }
    return null;
  }

  Future<void> _playFromSegment(int startIndex) async {
    final segments = widget.recitation.segments;
    if (segments.isEmpty) return;

    final playablePairs = <(int, AudioSource)>[];
    int startPos = 0;

    for (int i = 0; i < segments.length; i++) {
      final src = _sourceForSegment(segments[i]);
      if (src != null) {
        if (i == startIndex) {
          startPos = playablePairs.length;
        }
        playablePairs.add((i, src));
      }
    }

    if (playablePairs.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            duration: Duration(seconds: 2),
            content: Text(
              'Niat ini cukup dihadirkan di dalam hati. Audio suara asli tersedia pada bacaan rukun & doa utama.',
            ),
          ),
        );
      }
      return;
    }

    final session = ++_playSessionId;
    await _stopAll(clearHighlight: false, bumpSession: false);
    if (!mounted || session != _playSessionId) return;

    try {
      for (int pos = startPos; pos < playablePairs.length; pos++) {
        if (!mounted || session != _playSessionId) return;

        final segIdx = playablePairs[pos].$1;
        final src = playablePairs[pos].$2;

        setState(() {
          _isLoadingAudio = (pos == startPos);
          _isPlaying = true;
          _activeSegmentIdx = segIdx;
          _activeSegmentProgress = 0.0;
        });
        _scrollToSegment(segIdx);

        await _stateSub?.cancel();
        _stateSub = null;
        await _posSub?.cancel();
        _posSub = null;

        final loadedDur = await _audioPlayer.setAudioSource(src);
        if (!mounted || session != _playSessionId) return;

        final fallbackMs =
            (segments[segIdx].endMs - segments[segIdx].startMs).abs();
        _activeSegmentDurationMs =
            (loadedDur?.inMilliseconds ?? (fallbackMs > 0 ? fallbackMs : 3000))
                .clamp(300, 600000);

        if (_isLoadingAudio) {
          setState(() => _isLoadingAudio = false);
        }

        final done = Completer<void>();
        _segmentDoneCompleter = done;

        _posSub = _audioPlayer.positionStream.listen((position) {
          if (!mounted || session != _playSessionId) return;
          final nextP =
              (position.inMilliseconds / _activeSegmentDurationMs).clamp(0.0, 1.0);
          if ((nextP - _activeSegmentProgress).abs() >= 0.015 || nextP >= 0.99) {
            setState(() => _activeSegmentProgress = nextP);
          }
        });

        _stateSub = _audioPlayer.playerStateStream.listen((state) {
          if (state.processingState == ProcessingState.completed &&
              !done.isCompleted) {
            if (mounted && session == _playSessionId) {
              setState(() => _activeSegmentProgress = 1.0);
            }
            done.complete();
          }
        });

        unawaited(_audioPlayer.play());
        await done.future;

        await _stateSub?.cancel();
        _stateSub = null;
        await _posSub?.cancel();
        _posSub = null;
        if (identical(_segmentDoneCompleter, done)) {
          _segmentDoneCompleter = null;
        }

        if (!mounted || session != _playSessionId) return;

        if (pos < playablePairs.length - 1) {
          await Future<void>.delayed(const Duration(milliseconds: 140));
        }
      }

      if (!mounted || session != _playSessionId) return;
      setState(() {
        _isPlaying = false;
        _isLoadingAudio = false;
        _activeSegmentIdx = -1;
        _activeSegmentProgress = 0.0;
      });
      try {
        await _audioPlayer.stop();
      } catch (_) {}
    } catch (_) {
      await _stateSub?.cancel();
      _stateSub = null;
      await _posSub?.cancel();
      _posSub = null;
      _segmentDoneCompleter = null;
      if (!mounted || session != _playSessionId) return;
      setState(() {
        _isLoadingAudio = false;
        _isPlaying = false;
        _activeSegmentIdx = -1;
        _activeSegmentProgress = 0.0;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Audio memerlukan koneksi internet atau silakan unduh paket offline di menu Setelan.',
          ),
        ),
      );
    }
  }

  Future<void> _togglePlay() async {
    if (_isLoadingAudio) return;
    if (_isPlaying) {
      await _stopAll(clearHighlight: false);
    } else {
      final startIdx = _activeSegmentIdx >= 0 &&
              _activeSegmentIdx < widget.recitation.segments.length
          ? _activeSegmentIdx
          : 0;
      await _playFromSegment(startIdx);
    }
  }

  Future<void> _stopAll({
    bool clearHighlight = true,
    bool bumpSession = true,
  }) async {
    if (bumpSession) _playSessionId++;
    final pending = _segmentDoneCompleter;
    _segmentDoneCompleter = null;
    if (pending != null && !pending.isCompleted) {
      pending.complete();
    }
    await _stateSub?.cancel();
    _stateSub = null;
    await _posSub?.cancel();
    _posSub = null;
    try {
      await _audioPlayer.stop();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _isPlaying = false;
      _isLoadingAudio = false;
      if (clearHighlight) {
        _activeSegmentIdx = -1;
        _activeSegmentProgress = 0.0;
      }
    });
  }

  void _scrollToSegment(int idx) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final key = _segmentKeys[idx];
      final ctx = key?.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 360),
          curve: Curves.easeOutCubic,
          alignment: 0.22,
        );
      }
    });
  }

  static final RegExp _arabicDiacriticsRe = RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED]');

  Widget _buildSyncedText({
    required String text,
    required TextStyle baseStyle,
    required Color spokenColor,
    required Color upcomingColor,
    required double progress,
    required TextAlign textAlign,
    bool isRtl = false,
  }) {
    final words = text.trim().split(RegExp(r'\s+'));
    if (words.length <= 1) {
      return Text(
        text,
        textAlign: textAlign,
        textDirection: isRtl ? TextDirection.rtl : null,
        style: baseStyle.copyWith(color: spokenColor, fontWeight: FontWeight.w700),
      );
    }

    final weights = words.map((w) {
      final clean = isRtl ? w.replaceAll(_arabicDiacriticsRe, '') : w;
      return clean.length.clamp(2, 18).toDouble();
    }).toList();
    final totalWeight = weights.fold<double>(0.0, (a, b) => a + b);
    final cursorWeight = progress.clamp(0.0, 1.0) * totalWeight;

    double acc = 0.0;
    final spans = <InlineSpan>[];
    for (int i = 0; i < words.length; i++) {
      final wStart = acc;
      acc += weights[i];
      final isSpoken = cursorWeight >= wStart || i == 0;
      final isCurrent = cursorWeight >= wStart && cursorWeight < acc;
      spans.add(
        TextSpan(
          text: i < words.length - 1 ? '${words[i]} ' : words[i],
          style: baseStyle.copyWith(
            color: isSpoken ? spokenColor : upcomingColor,
            fontWeight: isCurrent
                ? FontWeight.w800
                : isSpoken
                    ? FontWeight.w700
                    : FontWeight.w500,
            backgroundColor: isCurrent
                ? spokenColor.withValues(alpha: 0.14)
                : null,
          ),
        ),
      );
    }

    return Text.rich(
      TextSpan(children: spans),
      textAlign: textAlign,
      textDirection: isRtl ? TextDirection.rtl : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = widget.settings;
    final mode = s.readingMode;
    final showArabic = mode != ReadingDisplayMode.latinOnly;
    final showLatin = mode != ReadingDisplayMode.arabicOnly;
    final showMeaning = _showMeaning || mode == ReadingDisplayMode.all;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Bar Aksi Minimalis: Hanya "Putar Suara" (suara asli) & "Lihat Arti"
        Row(
          children: [
            if (_hasRealHumanAudio) ...[
              Expanded(
                child: GestureDetector(
                  onTap: _togglePlay,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: _isPlaying
                            ? [p.gold, p.accent]
                            : [p.accent, p.accent.withValues(alpha: 0.82)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: p.accent.withValues(alpha: 0.25),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (_isLoadingAudio)
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: p.isDark ? const Color(0xFF06100D) : Colors.white,
                            ),
                          )
                        else
                          SacredIcon(
                            _isPlaying
                                ? SacredIconType.audioPause
                                : SacredIconType.audioPlay,
                            size: 18,
                            color: p.isDark ? const Color(0xFF06100D) : Colors.white,
                            filled: true,
                          ),
                        const SizedBox(width: 8),
                        Text(
                          _isLoadingAudio
                              ? 'Memuat Suara...'
                              : _isPlaying
                                  ? 'Jeda Suara'
                                  : 'Putar Suara',
                          style: p.uiStyle(
                            fontSize: 13.5,
                            weight: FontWeight.w700,
                            color: p.isDark ? const Color(0xFF06100D) : Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: LiquidGlassCard(
                palette: p,
                blurSigma: s.glassBlur,
                opacity: s.glassOpacity,
                borderRadius: 18,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                accentBorderColor: showMeaning ? p.gold : null,
                onTap: () => setState(() => _showMeaning = !_showMeaning),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SacredIcon(
                      SacredIconType.meaningBook,
                      size: 18,
                      color: showMeaning ? p.gold : p.inkPrimary,
                      filled: showMeaning,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      showMeaning ? 'Tutup Arti' : 'Lihat Arti',
                      style: p.uiStyle(
                        fontSize: 13.5,
                        weight: FontWeight.w700,
                        color: showMeaning ? p.gold : p.inkPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Daftar Ayat / Bacaan dengan Sorotan Lirik Real-Time + Auto-Follow
        ...List.generate(widget.recitation.segments.length, (idx) {
          final seg = widget.recitation.segments[idx];
          final isActive = idx == _activeSegmentIdx;
          final segKey = _segmentKeys.putIfAbsent(idx, () => GlobalKey());

          return KeyedSubtree(
            key: segKey,
            child: LiquidGlassCard(
              palette: p,
              blurSigma: s.glassBlur,
              opacity: isActive
                  ? (s.glassOpacity + 0.14).clamp(0.50, 0.88)
                  : s.glassOpacity,
              borderRadius: 22,
              margin: const EdgeInsets.only(bottom: 11),
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              accentBorderColor: isActive ? p.gold : null,
              onTap: _hasRealHumanAudio ? () => _playFromSegment(idx) : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.recitation.segments.length > 1) ...[
                    Row(
                      children: [
                        RubElHizbVerseBadge(
                          number: seg.index,
                          palette: p,
                          active: isActive,
                        ),
                        const Spacer(),
                        if (isActive)
                          Text(
                            'Sedang dibaca',
                            style: p.uiStyle(
                              fontSize: 11,
                              weight: FontWeight.w700,
                              color: p.gold,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (isActive) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: _activeSegmentProgress.clamp(0.02, 1.0),
                        minHeight: 3,
                        backgroundColor: p.inkSecondary.withValues(alpha: 0.18),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          p.isDark ? p.gold : p.accent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (showArabic) ...[
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: isActive
                          ? _buildSyncedText(
                              text: seg.arabic,
                              baseStyle: p.arabicStyle(
                                fontSize: s.arabicFontSize,
                                color: p.inkPrimary,
                                weight: FontWeight.w600,
                              ),
                              spokenColor: p.isDark ? p.gold : p.accent,
                              upcomingColor:
                                  p.inkPrimary.withValues(alpha: 0.52),
                              progress: _activeSegmentProgress,
                              textAlign: TextAlign.right,
                              isRtl: true,
                            )
                          : Text(
                              seg.arabic,
                              textAlign: TextAlign.right,
                              style: p.arabicStyle(
                                fontSize: s.arabicFontSize,
                                color: p.inkPrimary,
                                weight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ],
                  if (showLatin) ...[
                    if (showArabic) const SizedBox(height: 10),
                    isActive
                        ? _buildSyncedText(
                            text: seg.latin,
                            baseStyle: p.uiStyle(
                              fontSize: s.latinFontSize,
                              weight: FontWeight.w500,
                              color: p.inkPrimary,
                              height: 1.55,
                            ),
                            spokenColor: p.accent,
                            upcomingColor: p.inkPrimary.withValues(alpha: 0.52),
                            progress: _activeSegmentProgress,
                            textAlign: TextAlign.left,
                          )
                        : Text(
                            seg.latin,
                            style: p.uiStyle(
                              fontSize: s.latinFontSize,
                              weight: FontWeight.w500,
                              color: p.inkPrimary.withValues(alpha: 0.90),
                              height: 1.55,
                            ),
                          ),
                  ],
                  if (showMeaning) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: p.accent.withValues(
                          alpha: p.isDark ? 0.14 : 0.06,
                        ),
                      ),
                      child: Text(
                        seg.meaning,
                        style: p.uiStyle(
                          fontSize: (s.latinFontSize - 1.2).clamp(12, 18),
                          color: p.inkSecondary,
                          height: 1.52,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
