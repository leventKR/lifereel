import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'lifereel',
    dartOut: 'lib/src/platform/render_api.g.dart',
    dartOptions: DartOptions(),
    kotlinOut:
        'android/app/src/main/kotlin/com/turtek/lifereel/platform/RenderApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.turtek.lifereel.platform'),
    swiftOut: 'ios/Runner/RenderApi.g.swift',
    swiftOptions: SwiftOptions(),
  ),
)
class NormalizeRequest {
  NormalizeRequest({
    required this.inputPath,
    required this.outputPath,
    required this.isPhoto,
    required this.startMs,
    required this.dayId,
    this.previousEffectId,
    required this.dateLabel,
    this.extraPhotoPaths,
    this.durationMs = 1000,
  });

  String inputPath;
  String outputPath;
  bool isPhoto;
  int startMs;
  String dayId;
  int? previousEffectId;
  String dateLabel;

  /// Additional photos sharing the same clip (max 4; total ≤ 5).
  List<String>? extraPhotoPaths;

  /// Clip length. Snapped to whole 30 fps frames (1000, 1200, 1500, 2000, 2500).
  int durationMs;
}

class CodecFingerprintDto {
  CodecFingerprintDto({
    required this.videoMime,
    required this.width,
    required this.height,
    required this.audioMime,
    required this.sampleRate,
    required this.channelCount,
    required this.csd0Hash,
    this.profileLevel,
  });

  String videoMime;
  int width;
  int height;
  String audioMime;
  int sampleRate;
  int channelCount;
  String csd0Hash;
  String? profileLevel;
}

class NormalizeResult {
  NormalizeResult({
    required this.outputPath,
    required this.elapsedMs,
    required this.effectId,
    required this.hasVideoTrack,
    required this.hasAudioTrack,
    required this.fingerprint,
    required this.durationUs,
  });

  String outputPath;
  int elapsedMs;
  int effectId;
  bool hasVideoTrack;
  bool hasAudioTrack;
  CodecFingerprintDto fingerprint;
  int durationUs;
}

class RemuxRequest {
  RemuxRequest({
    required this.clipPaths,
    required this.outputPath,
    required this.forceFallback,
  });

  List<String> clipPaths;
  String outputPath;
  bool forceFallback;
}

class RemuxResult {
  RemuxResult({
    required this.outputPath,
    required this.elapsedMs,
    required this.usedFallback,
    required this.outputDurationUs,
  });

  String outputPath;
  int elapsedMs;
  bool usedFallback;
  int outputDurationUs;
}

class PreparePocInputsResult {
  PreparePocInputsResult({
    required this.photoPaths,
    required this.videoPath,
    required this.workDir,
  });

  List<String> photoPaths;
  String videoPath;
  String workDir;
}

class ThumbnailRequest {
  ThumbnailRequest({
    required this.clipPath,
    required this.outputPath,
    required this.maxWidth,
    required this.maxHeight,
    required this.quality,
    this.atMs,
  });

  String clipPath;
  String outputPath;
  int maxWidth;
  int maxHeight;
  int quality;

  /// Frame position; null means the first frame.
  int? atMs;
}

class ThumbnailResult {
  ThumbnailResult({
    required this.outputPath,
    required this.width,
    required this.height,
  });

  String outputPath;
  int width;
  int height;
}

class MonthRenderRequest {
  MonthRenderRequest({
    required this.channelId,
    required this.yearMonth,
    required this.title,
    required this.clipPaths,
    required this.outputPath,
    this.musicPath,
    this.musicStartMs = 0,
    this.watermark = true,
    this.clipDurationsMs,
  });

  int channelId;
  String yearMonth;
  String title;
  List<String> clipPaths;
  String outputPath;

  /// `bed:amber` | `bed:gece` | `bed:nefes` | absolute audio file.
  /// Null keeps the dry remux.
  String? musicPath;

  /// Start offset into [musicPath] in milliseconds. Beds use 0.
  int musicStartMs;

  /// Free tier burns a LifeReel mark on [playbackPath]. Default true (fail-closed).
  bool watermark;

  /// Per-clip slot lengths, same order as [clipPaths]. Null keeps the 1s grid.
  List<int>? clipDurationsMs;
}

class MonthRenderStatus {
  MonthRenderStatus({
    required this.state,
    required this.outputPath,
    required this.elapsedMs,
    required this.usedFallback,
    required this.outputDurationUs,
    required this.message,
    required this.playbackPath,
  });

  /// idle | running | succeeded | failed
  String state;

  /// Dry remux. Month cache stores this path.
  String outputPath;
  int elapsedMs;
  bool usedFallback;
  int outputDurationUs;
  String message;

  /// File to play and share. Equals [outputPath] without music.
  String playbackPath;
}

class SpanRenderRequest {
  SpanRenderRequest({
    required this.channelId,
    required this.spanId,
    required this.title,
    required this.clipPaths,
    required this.outputPath,
    required this.variableDuration,
    this.musicPath,
    this.musicStartMs = 0,
    this.watermark = true,
  });

  int channelId;

  /// `y2026` for a year, `short` for the 30s export.
  String spanId;
  String title;
  List<String> clipPaths;
  String outputPath;

  /// Month files use real durations. Day clips stay on the 1s grid.
  bool variableDuration;
  String? musicPath;

  /// Start offset into [musicPath] in milliseconds. Beds use 0.
  int musicStartMs;

  /// Free tier burns a LifeReel mark on [playbackPath]. Default true (fail-closed).
  bool watermark;
}

@HostApi()
abstract class RenderHostApi {
  String ping();

  @async
  PreparePocInputsResult preparePocInputs();

  @async
  NormalizeResult normalize(NormalizeRequest request);

  @async
  RemuxResult remuxMonth(RemuxRequest request);

  @async
  ThumbnailResult extractThumbnail(ThumbnailRequest request);

  @async
  MonthRenderStatus enqueueMonthRender(MonthRenderRequest request);

  @async
  MonthRenderStatus getMonthRenderStatus(int channelId, String yearMonth);

  @async
  MonthRenderStatus enqueueSpanRender(SpanRenderRequest request);

  @async
  MonthRenderStatus getSpanRenderStatus(int channelId, String spanId);
}
