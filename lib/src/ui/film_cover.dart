import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';

class FilmCover extends StatelessWidget {
  const FilmCover({
    super.key,
    this.posterPath,
    this.durationLabel,
    required this.onPlay,
  });

  final String? posterPath;
  final String? durationLabel;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final poster = posterPath;
    final hasPoster = poster != null && poster.isNotEmpty && File(poster).existsSync();
    return Material(
      color: Colors.black,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPlay,
        child: SizedBox(
          height: 220,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hasPoster)
                Image.file(File(poster), fit: BoxFit.cover)
              else
                const ColoredBox(color: Colors.black),
              const Center(
                child: Icon(
                  Icons.play_arrow,
                  size: 56,
                  color: Colors.white,
                ),
              ),
              if (durationLabel != null)
                Positioned(
                  right: 12,
                  bottom: 10,
                  child: Text(
                    durationLabel!,
                    style: TextStyle(
                      color: context.reel.text,
                      shadows: [Shadow(blurRadius: 6, color: Colors.black)],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

String filmDurationLabel(BuildContext context, int outputDurationUs) {
  if (outputDurationUs <= 0) return '';
  final secs = outputDurationUs / 1e6;
  final rounded = secs.roundToDouble();
  if ((secs - rounded).abs() < 0.05) {
    return context.l10n.monthFilmSummarySecondsValue(rounded.toInt());
  }
  return '${secs.toStringAsFixed(1)} s';
}
