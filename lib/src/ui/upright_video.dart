import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Shows a [VideoPlayer] in a 9:16 frame.
/// Landscape-coded files (rotation metadata ignored by Flutter) are rotated
/// a quarter turn so they match phone / TikTok viewing.
class UprightVideo extends StatelessWidget {
  const UprightVideo({
    super.key,
    required this.controller,
    this.fit = BoxFit.cover,
  });

  final VideoPlayerController controller;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (!controller.value.isInitialized) {
      return const ColoredBox(
        color: Colors.black,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final size = controller.value.size;
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) {
      return const ColoredBox(color: Colors.black);
    }
    final landscape = w > h;

    // SizedBox (not AspectRatio) under FittedBox — AspectRatio gets unbounded
    // constraints from FittedBox and collapses to zero size (audio only).
    Widget texture = SizedBox(
      width: w,
      height: h,
      child: VideoPlayer(controller),
    );
    if (landscape) {
      texture = RotatedBox(quarterTurns: 1, child: texture);
    }

    return AspectRatio(
      aspectRatio: 9 / 16,
      child: ColoredBox(
        color: Colors.black,
        child: ClipRect(
          child: FittedBox(
            fit: fit,
            child: texture,
          ),
        ),
      ),
    );
  }
}
