import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  });

  final String path;
  final String title;

  @override
  State<FilmPlayerPage> createState() => _FilmPlayerPageState();
}

class _FilmPlayerPageState extends State<FilmPlayerPage> {
  VideoPlayerController? _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _open();
  }

  Future<void> _open() async {
    final controller = VideoPlayerController.file(File(widget.path));
    try {
      await controller.initialize();
      await controller.setLooping(true);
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
                          if (!controller.value.isPlaying)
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
