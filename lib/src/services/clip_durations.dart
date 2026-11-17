/// Per-day clip lengths. Every option is a whole number of 30 fps frames
/// (30, 36, 45, 60, 75) so audio and video stay the same length in each clip.
class ClipDurations {
  ClipDurations._();

  static const int defaultMs = 1000;
  static const int frameRate = 30;

  /// 1.0 s is free; the rest are Plus.
  static const List<int> optionsMs = [1000, 1200, 1500, 2000, 2500];

  static bool isFree(int ms) => ms == defaultMs;

  static int frames(int ms) => ms * frameRate ~/ 1000;

  /// Longest option that still fits a video of [videoMs], never above [preferredMs].
  static int fitToVideo(int preferredMs, int videoMs) {
    var best = defaultMs;
    for (final option in optionsMs) {
      if (option <= preferredMs && option <= videoMs) best = option;
    }
    return best;
  }

  /// Sum of clip lengths; null entries (old rows) count as 1 s.
  static int totalMs(Iterable<int?> durations) =>
      durations.fold(0, (sum, d) => sum + (d ?? defaultMs));

  /// `1`, `1.2`, `1.5`, `2`, `2.5`
  static String label(int ms) {
    final s = ms / 1000;
    return s == s.roundToDouble() ? s.toStringAsFixed(0) : s.toStringAsFixed(1);
  }
}
