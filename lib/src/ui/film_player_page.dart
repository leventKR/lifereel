import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lifereel/src/services/orientation_policy.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/friendly_error.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';
import 'package:lifereel/src/ui/upright_video.dart';
import 'package:video_player/video_player.dart';

class FilmPlayerPage extends StatefulWidget {
  const FilmPlayerPage({
    super.key,
    required this.path,
    required this.title,
    this.onUpgrade,
    this.onWatched,
  });

  final String path;
  final String title;

  /// When set (free user, watermarked film) the film plays once and ends on
  /// a card offering Plus; otherwise it loops.
  final Future<void> Function(BuildContext context)? onUpgrade;

  /// Called once when playback reaches 85% of the film.
  final VoidCallback? onWatched;

  @override
  State<FilmPlayerPage> createState() => _FilmPlayerPageState();
}

class _FilmPlayerPageState extends State<FilmPlayerPage> {
  VideoPlayerController? _controller;
  String? _error;
  bool _ended = false;
  bool _watched = false;

  void _onTick() {
    final c = _controller;
    if (c == null || !mounted) return;
    final v = c.value;
    if (!_watched &&
        v.isInitialized &&
        v.duration > Duration.zero &&
        v.position.inMilliseconds >= v.duration.inMilliseconds * 0.85) {
      _watched = true;
      widget.onWatched?.call();
    }
    final ended = v.isInitialized &&
        !v.isPlaying &&
        v.duration > Duration.zero &&
        v.position >= v.duration - const Duration(milliseconds: 150);
    if (ended != _ended) setState(() => _ended = ended);
  }

  Future<void> _replay() async {
    final c = _controller;
    if (c == null) return;
    await c.seekTo(Duration.zero);
    await c.play();
    if (mounted) setState(() => _ended = false);
  }

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    // Films may be watched sideways even on phones.
    OrientationPolicy.holdFree();
    _open();
  }

  Future<void> _open() async {
    final controller = VideoPlayerController.file(File(widget.path));
    try {
      await controller.initialize();
      await controller.setLooping(widget.onUpgrade == null);
      controller.addListener(_onTick);
      await controller.play();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _controller = controller);
    } catch (e) {
      await controller.dispose();
      if (mounted) setState(() => _error = friendlyError(e, context.l10n));
    }
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    OrientationPolicy.releaseFree();
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: context.l10n.closeTooltip,
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
                Expanded(
                  child: Text(
                    widget.title,
                    style: TextStyle(color: context.reel.accent),
                  ),
                ),
              ],
            ),
            Expanded(
              child: controller == null
                  ? Center(
                      child: _error == null
                          ? const CircularProgressIndicator()
                          : Text(_error!, style: const TextStyle(color: Colors.white)),
                    )
                  : Semantics(
                      button: true,
                      label: controller.value.isPlaying
                          ? context.l10n.playerPause
                          : context.l10n.playerPlay,
                      child: GestureDetector(
                      onTap: () {
                        if (controller.value.isPlaying) {
                          controller.pause();
                        } else {
                          controller.play();
                        }
                        setState(() {});
                      },
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Center(child: UprightVideo(controller: controller)),
                          if (_ended && widget.onUpgrade != null)
                            _EndCard(
                              onReplay: _replay,
                              onUpgrade: () => widget.onUpgrade!(context),
                            )
                          else if (!controller.value.isPlaying)
                            const Icon(
                              Icons.play_arrow,
                              size: 64,
                              color: Colors.white70,
                            ),
                        ],
                      ),
                    ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EndCard extends StatelessWidget {
  const _EndCard({required this.onReplay, required this.onUpgrade});

  final VoidCallback onReplay;
  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Positioned.fill(
      // Swallow taps on the backdrop so they do not toggle playback.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: ColoredBox(
        color: Colors.black.withValues(alpha: 0.72),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.filmEndCardTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'CormorantGaramond',
                      fontSize: 30,
                      fontWeight: FontWeight.w600,
                      color: context.reel.accent,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.filmEndCardBody,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Figtree',
                      fontSize: 15,
                      color: Colors.white,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: onUpgrade,
                      child: Text(l10n.filmEndCardUpgrade),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onReplay,
                    icon: const Icon(Icons.replay, color: Colors.white70),
                    label: Text(
                      l10n.filmEndCardReplay,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}
