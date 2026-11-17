import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';
import 'package:video_player/video_player.dart';

/// Cosine fade-out length for a film window (ms), capped at 2.5s or 25%.
int musicFadeOutMs(int windowMs) {
  final w = windowMs.clamp(1, 1 << 30);
  final cap = (w * 0.25).round();
  return math.min(MusicScrubber.fadeOutMs, cap).clamp(1, w);
}

/// Fixed-duration window dragged across a music file (film length).
/// Haptic tick every second. Preview fades out at the window end.
class MusicScrubber extends StatefulWidget {
  const MusicScrubber({
    super.key,
    required this.audioPath,
    required this.windowMs,
    required this.startMs,
    required this.onStartMs,
    this.fileLabel,
    this.onPickOther,
  });

  final String audioPath;
  final int windowMs;
  final int startMs;
  final ValueChanged<int> onStartMs;
  final String? fileLabel;
  final VoidCallback? onPickOther;

  static const fadeOutMs = 2500;

  @override
  State<MusicScrubber> createState() => _MusicScrubberState();
}

class _MusicScrubberState extends State<MusicScrubber> {
  VideoPlayerController? _player;
  Timer? _seek;
  Timer? _fadeTick;
  int _lastTick = -1;
  bool _playingWindow = false;
  bool _loading = true;
  String? _error;
  String? _loadedPath;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant MusicScrubber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.audioPath != widget.audioPath) {
      _load();
      return;
    }
    if (oldWidget.windowMs != widget.windowMs) {
      _clampStart();
    }
  }

  @override
  void dispose() {
    _seek?.cancel();
    _fadeTick?.cancel();
    _player?.removeListener(_onPlayback);
    _player?.dispose();
    super.dispose();
  }

  int get _durationMs =>
      (_player?.value.duration.inMilliseconds ?? 0).clamp(0, 1 << 30);

  int get _windowMs => widget.windowMs.clamp(1, 1 << 30);

  int get _spanMs => (_durationMs - _windowMs).clamp(0, 1 << 30);

  int get _fadeMs => musicFadeOutMs(_windowMs);

  Future<void> _load() async {
    _seek?.cancel();
    _fadeTick?.cancel();
    final old = _player;
    old?.removeListener(_onPlayback);
    setState(() {
      _loading = true;
      _error = null;
      _playingWindow = false;
      _player = null;
      _loadedPath = widget.audioPath;
    });
    await old?.dispose();

    final path = widget.audioPath;
    final file = File(path);
    if (!file.existsSync()) {
      if (!mounted || _loadedPath != path) return;
      setState(() {
        _loading = false;
        _error = context.l10n.musicFileMissing;
      });
      return;
    }

    final controller = VideoPlayerController.file(file);
    try {
      await controller.initialize();
      await controller.setVolume(1);
      controller.addListener(_onPlayback);
      if (!mounted || _loadedPath != path) {
        await controller.dispose();
        return;
      }
      setState(() {
        _player = controller;
        _loading = false;
      });
      _clampStart();
    } catch (e) {
      await controller.dispose();
      if (!mounted || _loadedPath != path) return;
      setState(() {
        _loading = false;
        _error = context.l10n.musicOpenFailed;
      });
    }
  }

  void _clampStart() {
    final clamped = widget.startMs.clamp(0, _spanMs);
    if (clamped != widget.startMs) {
      widget.onStartMs(clamped);
    }
  }

  void _onPlayback() {
    final player = _player;
    if (player == null || !_playingWindow || !player.value.isPlaying) return;
    final pos = player.value.position.inMilliseconds;
    final end = widget.startMs + _windowMs;
    final fadeStart = end - _fadeMs;
    if (pos >= fadeStart) {
      final t = ((pos - fadeStart) / _fadeMs).clamp(0.0, 1.0);
      final gain = math.sin((1.0 - t) * math.pi / 2);
      player.setVolume(gain.clamp(0.0, 1.0));
    } else {
      player.setVolume(1);
    }
    if (pos >= end - 40) {
      _stopPreview();
    }
  }

  void _seekTo(int ms) {
    final player = _player;
    if (player == null) return;
    _seek?.cancel();
    _seek = Timer(const Duration(milliseconds: 40), () {
      if (!mounted || _player != player) return;
      player.seekTo(Duration(milliseconds: ms));
    });
  }

  void _apply(int ms) {
    final clamped = ms.clamp(0, _spanMs);
    final tick = clamped ~/ 1000;
    if (tick != _lastTick) {
      _lastTick = tick;
      HapticFeedback.selectionClick();
    }
    widget.onStartMs(clamped);
    if (_playingWindow) {
      _stopPreview();
    }
    _seekTo(clamped);
  }

  String _clock(int ms) {
    final totalSec = (ms / 1000).floor();
    final m = totalSec ~/ 60;
    final s = totalSec % 60;
    final frac = ((ms % 1000) / 100).floor();
    final mm = m.toString().padLeft(2, '0');
    final ss = s.toString().padLeft(2, '0');
    return '$mm:$ss.$frac';
  }

  Future<void> _togglePreview() async {
    final player = _player;
    if (player == null || !player.value.isInitialized) return;
    if (_playingWindow && player.value.isPlaying) {
      await _stopPreview();
      return;
    }
    await player.setVolume(1);
    await player.seekTo(Duration(milliseconds: widget.startMs));
    setState(() => _playingWindow = true);
    await player.play();
  }

  Future<void> _stopPreview() async {
    _fadeTick?.cancel();
    final player = _player;
    if (player != null) {
      await player.pause();
      await player.setVolume(1);
    }
    if (mounted) setState(() => _playingWindow = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reel = context.reel;
    final ready =
        !_loading && _error == null && _player != null && _durationMs >= _windowMs;
    final endMs = widget.startMs + _windowMs;
    final windowSec = (_windowMs / 1000).round();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: reel.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: reel.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.audiotrack, size: 18, color: reel.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.fileLabel ?? l10n.musicSelectedFile,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: reel.text,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_loading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: reel.accent,
                  ),
                ),
              ),
            )
          else if (_error != null || !ready)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                _error ??
                    l10n.musicTooShortForFilm(windowSec),
                style: TextStyle(color: reel.muted, fontSize: 13),
              ),
            )
          else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    l10n.musicSelectedSection(
                      _clock(widget.startMs),
                      _clock(endMs),
                      '$windowSec',
                    ),
                    style: TextStyle(
                      color: reel.accent,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                Text(
                  l10n.musicTotalDuration(_clock(_durationMs)),
                  style: TextStyle(color: reel.muted, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final windowFrac = _windowMs / _durationMs;
                final startFrac =
                    _spanMs > 0 ? widget.startMs / _durationMs : 0.0;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragUpdate: (d) {
                    if (_durationMs <= 0) return;
                    final deltaMs = (d.delta.dx / width) * _durationMs;
                    _apply(widget.startMs + deltaMs.round());
                  },
                  onTapDown: (d) {
                    if (_durationMs <= 0) return;
                    final ms =
                        (d.localPosition.dx / width * _durationMs).round();
                    _apply(ms - _windowMs ~/ 2);
                  },
                  child: Container(
                    height: 54,
                    decoration: BoxDecoration(
                      color: reel.bg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: reel.border),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: CustomPaint(
                        painter: _MusicTimelinePainter(
                          start: startFrac,
                          window: windowFrac,
                          border: reel.border,
                          accent: reel.accent,
                          durationSec: _durationMs / 1000,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 6),
            Text(
              l10n.musicDragHint(windowSec, '${_fadeMs / 1000}'),
              style: TextStyle(color: reel.muted, fontSize: 11),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: _playingWindow ? reel.accent : reel.border,
                      ),
                      backgroundColor: _playingWindow
                          ? reel.accent.withValues(alpha: 0.12)
                          : null,
                    ),
                    onPressed: _togglePreview,
                    icon: Icon(
                      _playingWindow ? Icons.pause : Icons.play_arrow,
                      size: 20,
                    ),
                    label: Text(
                      _playingWindow ? l10n.musicStop : l10n.musicListenSelectedSection,
                    ),
                  ),
                ),
                if (widget.onPickOther != null) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: widget.onPickOther,
                      child: Text(l10n.musicChooseDifferentSong),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MusicTimelinePainter extends CustomPainter {
  _MusicTimelinePainter({
    required this.start,
    required this.window,
    required this.border,
    required this.accent,
    required this.durationSec,
  });

  final double start;
  final double window;
  final Color border;
  final Color accent;
  final double durationSec;

  @override
  void paint(Canvas canvas, Size size) {
    final tickPaint = Paint()
      ..color = border.withValues(alpha: 0.8)
      ..strokeWidth = 1.0;
    final subTickPaint = Paint()
      ..color = border.withValues(alpha: 0.4)
      ..strokeWidth = 1.0;

    final totalTicks = (durationSec / 5).clamp(4, 80).toInt();
    for (var i = 0; i <= totalTicks; i++) {
      final x = (i / totalTicks) * size.width;
      final isMajor = i % 2 == 0;
      final tickHeight = isMajor ? 14.0 : 8.0;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, tickHeight),
        isMajor ? tickPaint : subTickPaint,
      );
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x, size.height - tickHeight),
        isMajor ? tickPaint : subTickPaint,
      );
    }

    // Decorative waveform bars outside selection.
    final barPaint = Paint()..color = border.withValues(alpha: 0.55);
    final barCount = (size.width / 4).floor().clamp(20, 120);
    for (var i = 0; i < barCount; i++) {
      final x = (i + 0.5) / barCount * size.width;
      final h = 6.0 + (i % 5) * 3.0 + (i % 3) * 2.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x, size.height / 2),
            width: 2,
            height: h,
          ),
          const Radius.circular(1),
        ),
        barPaint,
      );
    }

    final left = (start * size.width).clamp(0.0, size.width);
    final w = (window * size.width).clamp(16.0, size.width);
    final boxRect =
        Rect.fromLTWH(left, 2, w.clamp(16, size.width - left), size.height - 4);
    final box = RRect.fromRectAndRadius(boxRect, const Radius.circular(6));

    canvas.drawRRect(
      box,
      Paint()..color = accent.withValues(alpha: 0.22),
    );
    canvas.drawRRect(
      box,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    const handleW = 7.0;
    final handlePaint = Paint()..color = accent;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(boxRect.left, boxRect.top, handleW, boxRect.height),
        const Radius.circular(4),
      ),
      handlePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          boxRect.right - handleW,
          boxRect.top,
          handleW,
          boxRect.height,
        ),
        const Radius.circular(4),
      ),
      handlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MusicTimelinePainter oldDelegate) =>
      oldDelegate.start != start ||
      oldDelegate.window != window ||
      oldDelegate.border != border ||
      oldDelegate.accent != accent ||
      oldDelegate.durationSec != durationSec;
}
