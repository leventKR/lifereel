import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';
import 'package:lifereel/src/platform/render_api.g.dart';
import 'package:video_player/video_player.dart';

class PocPage extends StatefulWidget {
  const PocPage({super.key});

  @override
  State<PocPage> createState() => _PocPageState();
}

class _PocPageState extends State<PocPage> {
  final RenderHostApi _api = RenderHostApi();

  String _ping = '…';
  String _status = '';
  String _log = '';
  bool _running = false;
  VideoPlayerController? _player;

  @override
  void initState() {
    super.initState();
    _status = '';
    _warmPing();
    if (const bool.fromEnvironment('AUTO_POC')) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _runPoc();
      });
    }
  }

  Future<void> _warmPing() async {
    try {
      final result = await _api.ping();
      if (!mounted) return;
      setState(() => _ping = result);
    } catch (e) {
      if (!mounted) return;
      setState(() => _ping = context.l10n.pocError('$e'));
    }
  }

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  void _append(String line) {
    setState(() {
      _log = '$_log$line\n';
      _status = line;
    });
  }

  Future<void> _runPoc({bool forceFallback = false}) async {
    final l10n = context.l10n;
    if (_running) return;
    setState(() {
      _running = true;
      _log = '';
      _status = l10n.seedStarting;
    });
    await _player?.dispose();
    _player = null;

    try {
      _append(l10n.pocPreparingInputs);
      final inputs = await _api.preparePocInputs();
      final clipsDir = Directory('${inputs.workDir}/clips');
      if (!clipsDir.existsSync()) {
        clipsDir.createSync(recursive: true);
      }

      final clipPaths = <String>[];
      final elapsed = <int>[];
      var previousEffectId = -1;
      var allHaveAudio = true;
      var allHaveVideo = true;

      for (var i = 0; i < 30; i++) {
        final isPhoto = i % 3 == 0;
        final dayId = '2026-10-${(i + 1).toString().padLeft(2, '0')}';
        final dateLabel = 'Oct ${(i + 1).toString().padLeft(2, '0')}';
        final outputPath = '${clipsDir.path}/clip_${i.toString().padLeft(2, '0')}.mp4';
        final inputPath = isPhoto
            ? inputs.photoPaths[i % inputs.photoPaths.length]
            : inputs.videoPath;
        final startMs = isPhoto ? 0 : (i % 4) * 1000;

        _append(
          l10n.pocNormalizeProgress(
            i + 1,
            30,
            isPhoto ? l10n.pocMediaTypePhoto : l10n.pocMediaTypeVideo,
          ),
        );
        final result = await _api.normalize(
          NormalizeRequest(
            inputPath: inputPath,
            outputPath: outputPath,
            isPhoto: isPhoto,
            startMs: startMs,
            dayId: dayId,
            previousEffectId: previousEffectId < 0 ? null : previousEffectId,
            dateLabel: dateLabel,
          ),
        );
        previousEffectId = result.effectId;
        clipPaths.add(result.outputPath);
        elapsed.add(result.elapsedMs);
        allHaveAudio = allHaveAudio && result.hasAudioTrack;
        allHaveVideo = allHaveVideo && result.hasVideoTrack;
        _append(
          l10n.pocNormalizeStats(
            result.effectId,
            result.elapsedMs,
            '${result.hasVideoTrack}',
            '${result.hasAudioTrack}',
          ),
        );
      }

      final avg = elapsed.reduce((a, b) => a + b) / elapsed.length;
      final worst = elapsed.reduce((a, b) => a > b ? a : b);
      _append(l10n.pocNormalizeAverage(avg.toStringAsFixed(0), worst));

      final monthPath = '${inputs.workDir}/month.mp4';
      _append(forceFallback ? l10n.pocFallbackEncodeStart : l10n.pocRemuxStart);
      final remux = await _api.remuxMonth(
        RemuxRequest(
          clipPaths: clipPaths,
          outputPath: monthPath,
          forceFallback: forceFallback,
        ),
      );
      final durationSec = remux.outputDurationUs / 1e6;
      final durationOk =
          (remux.outputDurationUs - 30000000).abs() <= 50000;
      _append(
        l10n.pocRemuxResult(
          remux.elapsedMs,
          '${remux.usedFallback}',
          durationSec.toStringAsFixed(3),
          '$durationOk',
        ),
      );
      _append(l10n.pocTrackSummary('$allHaveVideo', '$allHaveAudio'));
      _append(l10n.pocGoalSummary);

      final report = StringBuffer()
        ..writeln('avgNormalizeMs=${avg.toStringAsFixed(0)}')
        ..writeln('worstNormalizeMs=$worst')
        ..writeln('remuxMs=${remux.elapsedMs}')
        ..writeln('usedFallback=${remux.usedFallback}')
        ..writeln('outputDurationUs=${remux.outputDurationUs}')
        ..writeln('durationOk=$durationOk')
        ..writeln('allHaveVideo=$allHaveVideo')
        ..writeln('allHaveAudio=$allHaveAudio')
        ..writeln('monthPath=$monthPath');
      final reportFile = File('${inputs.workDir}/poc_report.txt');
      await reportFile.writeAsString(report.toString());
      _append(l10n.pocReportPath(reportFile.path));

      final controller = VideoPlayerController.file(File(monthPath));
      await controller.initialize();
      await controller.setLooping(true);
      await controller.play();
      if (!mounted) return;
      setState(() {
        _player = controller;
        _status = l10n.pocStatusComplete(durationSec.toStringAsFixed(2));
      });
    } catch (e, st) {
      _append(l10n.pocError('$e'));
      debugPrintStack(stackTrace: st);
    } finally {
      if (mounted) {
        setState(() => _running = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.pocTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.pocBridge(_ping),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: _ping == 'pong'
                          ? const Color(0xFF6FCF97)
                          : const Color(0xFFEB5757),
                    ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _running ? null : () => _runPoc(),
                child: Text(_running ? l10n.pocRunButtonBusy : l10n.pocRunButton),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: _running
                    ? null
                    : () => _runPoc(forceFallback: true),
                child: Text(l10n.pocForceFallback),
              ),
              const SizedBox(height: 12),
              Text(
                _status.isEmpty ? l10n.developerReady : _status,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              if (_player != null && _player!.value.isInitialized)
                AspectRatio(
                  aspectRatio: _player!.value.aspectRatio,
                  child: VideoPlayer(_player!),
                ),
              const SizedBox(height: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF1F2937)),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      _log.isEmpty ? l10n.pocLogPlaceholder : _log,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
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
