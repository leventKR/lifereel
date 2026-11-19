import 'dart:async';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lifereel/src/services/clip_durations.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';
import 'package:lifereel/src/ui/upright_video.dart';
import 'package:video_player/video_player.dart';

/// Clip window ([windowMs], default 1 s) dragged across a video. Haptic tick every 100 ms.
///
/// Touching the window never moves it; dragging moves it exactly with the
/// finger from the point it was grabbed. A tap outside the window centres it
/// on the tap.
class MicroScrubber extends StatefulWidget {
  const MicroScrubber({
    super.key,
    required this.controller,
    required this.startMs,
    required this.onStartMs,
    this.includeVideo = true,
    this.windowMs = minWindowMs,
    this.loadFrames,
  });

  final VideoPlayerController controller;
  final int startMs;
  final ValueChanged<int> onStartMs;
  final bool includeVideo;
  final int windowMs;

  /// Loads preview frames (file paths) shown behind the timeline. Without
  /// it the timeline shows only the time ruler.
  final Future<List<String>> Function()? loadFrames;

  /// Shortest clip; a video must be at least this long.
  static const minWindowMs = ClipDurations.defaultMs;

  @override
  State<MicroScrubber> createState() => _MicroScrubberState();
}

class _MicroScrubberState extends State<MicroScrubber> {
  Timer? _seek;
  int _lastTick = -1;
  bool _playingWindow = false;
  List<String> _frames = const [];
  int _framesRequest = 0;

  /// Where in the window (ms from its start) the finger grabbed it.
  int? _grabOffsetMs;

  /// Extra px on each side of the window that still count as grabbing it.
  static const _grabSlopPx = 12.0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_clampPlayback);
    _loadFrames();
  }

  @override
  void didUpdateWidget(covariant MicroScrubber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_clampPlayback);
      widget.controller.addListener(_clampPlayback);
      _frames = const [];
      _loadFrames();
    }
  }

  Future<void> _loadFrames() async {
    final load = widget.loadFrames;
    if (load == null) return;
    final request = ++_framesRequest;
    try {
      final frames = await load();
      if (!mounted || request != _framesRequest) return;
      setState(() => _frames = frames);
    } catch (_) {}
  }

  @override
  void dispose() {
    _seek?.cancel();
    widget.controller.removeListener(_clampPlayback);
    super.dispose();
  }

  int get _durationMs =>
      widget.controller.value.duration.inMilliseconds.clamp(0, 1 << 30);

  int get _spanMs => (_durationMs - widget.windowMs).clamp(0, 1 << 30);

  void _clampPlayback() {
    if (!_playingWindow || !widget.controller.value.isPlaying) return;
    final pos = widget.controller.value.position.inMilliseconds;
    final end = widget.startMs + widget.windowMs;
    if (pos >= end - 40) {
      widget.controller.seekTo(Duration(milliseconds: widget.startMs));
    }
  }

  void _seekTo(int ms) {
    _seek?.cancel();
    _seek = Timer(const Duration(milliseconds: 40), () {
      if (!mounted) return;
      widget.controller.seekTo(Duration(milliseconds: ms));
    });
  }

  void _apply(int ms) {
    final clamped = ms.clamp(0, _spanMs);
    final tick = clamped ~/ 100;
    if (tick != _lastTick) {
      _lastTick = tick;
      HapticFeedback.selectionClick();
    }
    widget.onStartMs(clamped);
    _seekTo(clamped);
  }

  int _msAt(double dx, double width) => (dx / width * _durationMs).round();

  bool _insideWindow(double dx, double width) {
    // Same geometry as _TimelinePainter (window is at least 16 px wide).
    final left = widget.startMs / _durationMs * width;
    final w = (widget.windowMs / _durationMs * width).clamp(16.0, width);
    return dx >= left - _grabSlopPx && dx <= left + w + _grabSlopPx;
  }

  void _dragStart(DragStartDetails d, double width) {
    final dx = d.localPosition.dx;
    if (_insideWindow(dx, width)) {
      _grabOffsetMs = _msAt(dx, width) - widget.startMs;
    } else {
      // Grabbed outside the window: centre it under the finger, then follow.
      _grabOffsetMs = widget.windowMs ~/ 2;
      _apply(_msAt(dx, width) - _grabOffsetMs!);
    }
  }

  void _dragUpdate(DragUpdateDetails d, double width) {
    // Absolute position minus the grab point: no drift from summed deltas.
    final grab = _grabOffsetMs ?? widget.windowMs ~/ 2;
    _apply(_msAt(d.localPosition.dx, width) - grab);
  }

  void _tapUp(TapUpDetails d, double width) {
    final dx = d.localPosition.dx;
    if (_insideWindow(dx, width)) return;
    _apply(_msAt(dx, width) - widget.windowMs ~/ 2);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ready =
        widget.controller.value.isInitialized && _durationMs >= widget.windowMs;
    final totalSec = (_durationMs / 1000).toStringAsFixed(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.includeVideo) ...[
          UprightVideo(controller: widget.controller),
          const SizedBox(height: 14),
        ],
        // The window on the timeline already shows the selection; only the
        // total length is spelled out (or why the video can't be used).
        if (ready)
          Text(
            l10n.musicTotalDuration('${totalSec}s'),
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: context.reel.muted, fontSize: 12),
          )
        else
          Text(
            l10n.addMomentVideoTooShort,
            style: TextStyle(
              color: context.reel.accent,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final windowFrac = ready ? widget.windowMs / _durationMs : 1.0;
            final startFrac = ready && _spanMs > 0
                ? widget.startMs / _durationMs
                : 0.0;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              // Report the drag from the touch-down point, not after the slop.
              dragStartBehavior: DragStartBehavior.down,
              onHorizontalDragStart: ready ? (d) => _dragStart(d, width) : null,
              onHorizontalDragUpdate: ready
                  ? (d) => _dragUpdate(d, width)
                  : null,
              onHorizontalDragEnd: ready ? (_) => _grabOffsetMs = null : null,
              onHorizontalDragCancel: ready ? () => _grabOffsetMs = null : null,
              onTapUp: ready ? (d) => _tapUp(d, width) : null,
              child: Container(
                height: 54,
                decoration: BoxDecoration(
                  color: context.reel.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: context.reel.border),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_frames.isNotEmpty)
                        ExcludeSemantics(
                          child: Row(
                            children: [
                              for (final path in _frames)
                                Expanded(
                                  child: Image.file(
                                    File(path),
                                    fit: BoxFit.cover,
                                    cacheWidth: 160,
                                    gaplessPlayback: true,
                                    errorBuilder: (context, error, stack) =>
                                        const SizedBox.expand(),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      CustomPaint(
                        painter: _TimelinePainter(
                          hasFrames: _frames.isNotEmpty,
                          start: startFrac,
                          window: windowFrac,
                          border: context.reel.border,
                          accent: context.reel.accent,
                          surface: context.reel.surface,
                          durationSec: _durationMs / 1000,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: _playingWindow
                    ? context.reel.accent
                    : context.reel.border,
              ),
              backgroundColor: _playingWindow
                  ? context.reel.accent.withValues(alpha: 0.12)
                  : null,
            ),
            onPressed: ready
                ? () async {
                    if (widget.controller.value.isPlaying) {
                      await widget.controller.pause();
                      setState(() => _playingWindow = false);
                    } else {
                      await widget.controller.seekTo(
                        Duration(milliseconds: widget.startMs),
                      );
                      setState(() => _playingWindow = true);
                      await widget.controller.play();
                    }
                  }
                : null,
            icon: Icon(
              _playingWindow && widget.controller.value.isPlaying
                  ? Icons.pause
                  : Icons.play_arrow,
              size: 20,
            ),
            label: Text(
              _playingWindow && widget.controller.value.isPlaying
                  ? l10n.musicStop
                  : l10n.musicListenSelectedSection,
            ),
          ),
        ),
      ],
    );
  }
}

class _TimelinePainter extends CustomPainter {
  _TimelinePainter({
    required this.hasFrames,
    required this.start,
    required this.window,
    required this.border,
    required this.accent,
    required this.surface,
    required this.durationSec,
  });

  final bool hasFrames;
  final double start;
  final double window;
  final Color border;
  final Color accent;
  final Color surface;
  final double durationSec;

  @override
  void paint(Canvas canvas, Size size) {
    final left = (start * size.width).clamp(0.0, size.width);
    final w = (window * size.width).clamp(16.0, size.width);
    final boxRect = Rect.fromLTWH(
      left,
      2,
      w.clamp(16, size.width - left),
      size.height - 4,
    );
    if (hasFrames) {
      // Dim the frames outside the chosen window so it stands out.
      final scrim = Paint()..color = Colors.black.withValues(alpha: 0.55);
      canvas.drawRect(Rect.fromLTRB(0, 0, boxRect.left, size.height), scrim);
      canvas.drawRect(
        Rect.fromLTRB(boxRect.right, 0, size.width, size.height),
        scrim,
      );
    } else {
      _paintTicks(canvas, size);
    }
    _paintWindow(canvas, boxRect);
  }

  void _paintTicks(Canvas canvas, Size size) {
    // 1. Zaman cetveli dikey çizgileri (ticks)
    final tickPaint = Paint()
      ..color = border.withValues(alpha: 0.8)
      ..strokeWidth = 1.0;
    final subTickPaint = Paint()
      ..color = border.withValues(alpha: 0.4)
      ..strokeWidth = 1.0;

    final totalTicks = (durationSec * 2).clamp(4, 80).toInt();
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
  }

  void _paintWindow(Canvas canvas, Rect boxRect) {
    // 2. Seçili 1 saniyelik pencere
    final box = RRect.fromRectAndRadius(boxRect, const Radius.circular(6));

    // Pencere içi hafif saydam dolgu
    if (!hasFrames) {
      canvas.drawRRect(box, Paint()..color = accent.withValues(alpha: 0.22));
    }

    // Pencere dış kenar çerçevesi
    final framePaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawRRect(box, framePaint);

    // 3. Sol ve sağ tutamaç çubukları (Handles)
    const handleW = 7.0;
    final handlePaint = Paint()..color = accent;

    // Sol tutamaç
    final leftHandle = RRect.fromRectAndRadius(
      Rect.fromLTWH(boxRect.left, boxRect.top, handleW, boxRect.height),
      const Radius.circular(4),
    );
    canvas.drawRRect(leftHandle, handlePaint);

    // Sağ tutamaç
    final rightHandle = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        boxRect.right - handleW,
        boxRect.top,
        handleW,
        boxRect.height,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(rightHandle, handlePaint);

    // Tutamaçların üzerine minik dikey kavrama noktaları
    final gripPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.6)
      ..strokeWidth = 1.2;
    final midY = boxRect.center.dy;

    // Sol grip
    canvas.drawLine(
      Offset(boxRect.left + handleW / 2, midY - 6),
      Offset(boxRect.left + handleW / 2, midY + 6),
      gripPaint,
    );
    // Sağ grip
    canvas.drawLine(
      Offset(boxRect.right - handleW / 2, midY - 6),
      Offset(boxRect.right - handleW / 2, midY + 6),
      gripPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TimelinePainter oldDelegate) =>
      oldDelegate.hasFrames != hasFrames ||
      oldDelegate.start != start ||
      oldDelegate.window != window ||
      oldDelegate.border != border ||
      oldDelegate.accent != accent ||
      oldDelegate.durationSec != durationSec;
}
