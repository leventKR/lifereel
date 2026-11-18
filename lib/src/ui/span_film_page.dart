import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifereel/src/platform/render_api.g.dart';
import 'package:lifereel/src/providers.dart';
import 'package:lifereel/src/services/film_paths.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/film_cover.dart';
import 'package:lifereel/src/ui/film_player_page.dart';
import 'package:lifereel/src/ui/film_stepper.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';
import 'package:lifereel/src/ui/music_picker.dart';
import 'package:lifereel/src/ui/music_scrubber.dart';
import 'package:lifereel/src/ui/paywall_sheet.dart';
import 'package:lifereel/src/ui/share_origin.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

enum SpanWizardStep { idle, dayCheck, musicPick, rendering }

class SpanSource {
  const SpanSource({
    required this.clipPaths,
    required this.labels,
    required this.body,
    this.missingLabels = const [],
    this.maxClips = 0,
    this.posterPath,
  });

  final List<String> clipPaths;
  final List<String> labels;
  final List<String> missingLabels;
  final String body;
  final int maxClips;
  final String? posterPath;
}

typedef SpanLoader = Future<SpanSource> Function(WidgetRef ref);

class SpanFilmPage extends ConsumerStatefulWidget {
  const SpanFilmPage({
    super.key,
    required this.channelId,
    required this.spanId,
    required this.title,
    required this.fileName,
    required this.variableDuration,
    required this.plusRequired,
    required this.load,
    this.plusReason,
    this.onSuccess,
    this.onPreviousYear,
    this.onNextYear,
  });

  final int channelId;
  final String spanId;
  final String title;
  final String fileName;
  final bool variableDuration;
  final bool plusRequired;
  final SpanLoader load;
  final String? plusReason;
  final Future<void> Function(WidgetRef ref, String dryPath)? onSuccess;
  final VoidCallback? onPreviousYear;
  final VoidCallback? onNextYear;

  @override
  ConsumerState<SpanFilmPage> createState() => _SpanFilmPageState();
}

class _SpanFilmPageState extends ConsumerState<SpanFilmPage> {
  SpanSource? _source;
  MonthRenderStatus? _status;
  String? _dryPath;
  String? _playPath;
  bool _loading = true;
  String? _error;
  Timer? _poll;
  String _musicChoice = 'none';
  String? _pickedPath;
  String? _pickedLabel;
  int _musicStartMs = 0;
  int? _probedDurationMs;
  int _start = 0;
  SpanWizardStep _wizardStep = SpanWizardStep.idle;

  bool get _running => _status?.state == 'running';
  bool get _hasFile => _playPath != null && File(_playPath!).existsSync();

  String? get _musicPath =>
      musicKeyFor(choice: _musicChoice, pickedPath: _pickedPath);

  int get _filmDurationMs {
    if (widget.variableDuration) {
      return (_probedDurationMs ?? (_slice.length * 1000)).clamp(1000, 1 << 30);
    }
    return (_slice.length * 1000).clamp(1000, 1 << 30);
  }

  List<String> get _slice {
    final source = _source;
    if (source == null) return const [];
    final paths = source.clipPaths;
    final max = source.maxClips;
    if (max <= 0 || paths.length <= max) return paths;
    final start = _start.clamp(0, paths.length - max);
    return paths.sublist(start, start + max);
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final source = await widget.load(ref);
    final dry = await lifereelFilmPath(widget.fileName);
    final status = await ref
        .read(renderApiProvider)
        .getSpanRenderStatus(widget.channelId, widget.spanId);
    if (!mounted) return;
    final max = source.maxClips;
    final start = max > 0 && source.clipPaths.length > max
        ? source.clipPaths.length - max
        : 0;
    setState(() {
      _source = source;
      _start = start;
      _dryPath = dry;
      _playPath = _resolvePlay(dry, status);
      _status = status;
      _loading = false;
      if (status.state == 'running') {
        _wizardStep = SpanWizardStep.rendering;
      }
    });
    if (status.state == 'running') _startPoll();
    if (status.state == 'succeeded' && status.outputPath.isNotEmpty) {
      await widget.onSuccess?.call(ref, status.outputPath);
    }
  }

  String _resolvePlay(String dry, MonthRenderStatus status) {
    final playback = status.playbackPath;
    if (playback.isNotEmpty && File(playback).existsSync()) return playback;
    final wm = p.join(
      p.dirname(dry),
      '${p.basenameWithoutExtension(dry)}_wm.mp4',
    );
    if (File(wm).existsSync()) return wm;
    return dry;
  }

  void _startPoll() {
    _poll?.cancel();
    _poll = Timer.periodic(const Duration(milliseconds: 700), (_) => _refresh());
  }

  Future<void> _refresh() async {
    final status = await ref
        .read(renderApiProvider)
        .getSpanRenderStatus(widget.channelId, widget.spanId);
    if (!mounted) return;
    if (status.state == 'succeeded') {
      _poll?.cancel();
      if (status.outputPath.isNotEmpty) {
        await widget.onSuccess?.call(ref, status.outputPath);
      }
      final dry = status.outputPath.isNotEmpty
          ? status.outputPath
          : (_dryPath ?? await lifereelFilmPath(widget.fileName));
      if (!mounted) return;
      setState(() {
        _status = status;
        _dryPath = dry;
        _playPath = _resolvePlay(dry, status);
        _wizardStep = SpanWizardStep.idle;
      });
    } else {
      if (status.state == 'failed') _poll?.cancel();
      setState(() => _status = status);
    }
  }

  String _musicReason(BuildContext context) => context.l10n.plusReasonMusic;

  String _gateReason(BuildContext context) {
    if (widget.plusRequired && widget.plusReason != null) {
      return widget.plusReason!;
    }
    if (_musicChoice == 'file') return _musicReason(context);
    return widget.plusReason ??
        '${context.l10n.appTitle} ${context.l10n.paywallTitlePlus}';
  }

  Future<void> _choose(String choice) async {
    // Bundled soundtracks are free; only music picked from the device is Plus.
    if (choice == 'file' &&
        !await ensurePlus(context, ref, reason: _musicReason(context))) {
      return;
    }
    if (!mounted) return;
    setState(() {
      _musicChoice = choice;
      if (choice != 'file') _musicStartMs = 0;
    });
  }

  Future<void> _pickFile() async {
    if (!await ensurePlus(context, ref, reason: _musicReason(context))) return;
    final picked = await pickDeviceMusic();
    if (!mounted || picked == null) return;
    setState(() {
      _musicChoice = 'file';
      _pickedPath = picked.path;
      _pickedLabel = picked.label;
      _musicStartMs = 0;
      _error = null;
    });
    await _probeFilmDuration();
  }

  void _goMusicPick() {
    setState(() => _wizardStep = SpanWizardStep.musicPick);
    _probeFilmDuration();
  }

  Future<void> _probeFilmDuration() async {
    if (!widget.variableDuration) {
      if (_probedDurationMs != null) setState(() => _probedDurationMs = null);
      return;
    }
    final clips = _slice;
    if (clips.isEmpty) {
      setState(() => _probedDurationMs = 1000);
      return;
    }
    var total = 0;
    for (final path in clips) {
      final file = File(path);
      if (!file.existsSync()) continue;
      final controller = VideoPlayerController.file(file);
      try {
        await controller.initialize();
        total += controller.value.duration.inMilliseconds;
      } catch (_) {
        total += 1000;
      } finally {
        await controller.dispose();
      }
    }
    if (!mounted) return;
    setState(() => _probedDurationMs = total.clamp(1000, 1 << 30));
  }

  Future<void> _render() async {
    final clips = _slice;
    if (clips.isEmpty || _running) return;
    if ((widget.plusRequired || _musicChoice == 'file') &&
        !await ensurePlus(context, ref, reason: _gateReason(context))) {
      return;
    }
    if (!mounted) return;
    setState(() {
      _error = null;
      _wizardStep = SpanWizardStep.rendering;
    });
    final output = _dryPath ?? await lifereelFilmPath(widget.fileName);
    final watermark = !ref.read(plusProvider);
    try {
      final status = await ref.read(renderApiProvider).enqueueSpanRender(
            SpanRenderRequest(
              channelId: widget.channelId,
              spanId: widget.spanId,
              title: widget.title,
              clipPaths: clips,
              outputPath: output,
              variableDuration: widget.variableDuration,
              musicPath: _musicPath,
              musicStartMs: _musicChoice == 'file' ? _musicStartMs : 0,
              watermark: watermark,
            ),
          );
      if (!mounted) return;
      setState(() {
        _status = status;
        _dryPath = output;
      });
      _startPoll();
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = context.l10n.filmRenderQueueError);
    }
  }

  Future<void> _share() async {
    final path = _playPath;
    if (path == null || !File(path).existsSync()) return;
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path)],
        text: widget.title,
        sharePositionOrigin: shareOriginOf(context),
      ),
    );
  }

  void _play() {
    final path = _playPath;
    if (path == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FilmPlayerPage(path: path, title: widget.title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.onPreviousYear != null)
              IconButton(
                icon: const Icon(Icons.chevron_left),
                tooltip: l10n.spanPrevYearTooltip,
                onPressed: (_running || _wizardStep != SpanWizardStep.idle)
                    ? null
                    : widget.onPreviousYear,
              ),
            Flexible(
              child: Text(
                widget.title,
                style: Theme.of(context).textTheme.headlineSmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (widget.onNextYear != null)
              IconButton(
                icon: const Icon(Icons.chevron_right),
                tooltip: l10n.spanNextYearTooltip,
                onPressed: (_running || _wizardStep != SpanWizardStep.idle)
                    ? null
                    : widget.onNextYear,
              ),
          ],
        ),
        centerTitle: true,
      ),
      body: _loading || _source == null
          ? const Center(child: CircularProgressIndicator())
          : _buildCurrentView(context),
    );
  }

  Widget _buildCurrentView(BuildContext context) {
    final l10n = context.l10n;
    if (_wizardStep == SpanWizardStep.idle) {
      return _buildIdleView(context);
    }

    final currentStep = switch (_wizardStep) {
      SpanWizardStep.dayCheck => FilmStep.check,
      SpanWizardStep.musicPick => FilmStep.music,
      _ => FilmStep.render,
    };

    final failed = _status?.state == 'failed' || _error != null;

    return Column(
      children: [
        FilmStepper(
          current: currentStep,
          labels: [l10n.filmStepMonths, l10n.filmStepMusic, l10n.filmStepCreate],
          failed: failed,
          onStepTap: _running
              ? null
              : (step) {
                  if (step == FilmStep.check) {
                    setState(() => _wizardStep = SpanWizardStep.dayCheck);
                  } else {
                    _goMusicPick();
                  }
                },
        ),
        Expanded(
          child: FilmStepSwitcher(
            currentStep: currentStep,
            child: switch (_wizardStep) {
              SpanWizardStep.dayCheck => _buildDayCheckView(context),
              SpanWizardStep.musicPick => _buildMusicPickView(context),
              _ => _buildRenderingView(context),
            },
          ),
        ),
      ],
    );
  }

  /// DURUM A / DURUM B: Ana Ekran
  Widget _buildIdleView(BuildContext context) {
    final l10n = context.l10n;
    final source = _source!;
    final ready = _hasFile;
    final duration = filmDurationLabel(context, _status?.outputDurationUs ?? 0);
    final empty = source.clipPaths.isEmpty;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text(
          ready ? l10n.spanReadyTitle(widget.title) : widget.title,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: context.reel.accent,
              ),
        ),
        const SizedBox(height: 12),
        if (ready) ...[
          FilmCover(
            posterPath: source.posterPath,
            durationLabel: duration.isEmpty ? null : duration,
            onPlay: _play,
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              l10n.tapPosterToWatch,
              style: TextStyle(color: context.reel.muted, fontSize: 12),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Text(
          source.body,
          style: TextStyle(color: context.reel.text, height: 1.35),
        ),
        const SizedBox(height: 24),
        if (empty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.reel.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.reel.border),
            ),
            child: Text(
              l10n.yearFilmNoReadyMonthsBody(
                int.tryParse(widget.spanId.replaceFirst('y', '')) ??
                    DateTime.now().year,
              ),
              style: TextStyle(color: context.reel.muted, height: 1.35),
            ),
          )
        else if (ready) ...[
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: _share,
            icon: const Icon(Icons.share_outlined),
            label: Text(l10n.shareFilm),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: () => setState(() => _wizardStep = SpanWizardStep.dayCheck),
            icon: const Icon(Icons.refresh),
            label: Text(l10n.recreateFilm),
          ),
        ] else
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: () => setState(() => _wizardStep = SpanWizardStep.dayCheck),
            child: Text(l10n.createFilm),
          ),
      ],
    );
  }

  /// 1. AŞAMA: Ay Kontrolü ve Onay
  Widget _buildDayCheckView(BuildContext context) {
    final l10n = context.l10n;
    final source = _source!;
    final readyCount = source.clipPaths.length;
    final missingCount = source.missingLabels.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Text(
          l10n.spanCheckTitle,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: context.reel.accent,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.spanCheckBody,
          style: TextStyle(color: context.reel.muted, height: 1.3),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: context.reel.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.reel.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.calendar_today, color: context.reel.accent, size: 28),
                  const SizedBox(width: 12),
                  Text(
                    l10n.spanSummaryTitle(widget.title),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
                  ),
                ],
              ),
              const Divider(height: 28),
              _buildSummaryRow(
                context,
                icon: Icons.check_circle_outline,
                color: context.reel.success,
                label: l10n.spanSummaryReadyMonths,
                value: l10n.spanSummaryReadyMonthsValue(
                  readyCount,
                  source.labels.join(', '),
                ),
              ),
              const SizedBox(height: 12),
              _buildSummaryRow(
                context,
                icon: Icons.highlight_off,
                color: missingCount > 0 ? context.reel.warning : context.reel.muted,
                label: l10n.spanSummaryMissingMonths,
                value: missingCount > 0
                    ? l10n.spanSummaryMissingMonthsValue(
                        missingCount,
                        source.missingLabels.join(', '),
                      )
                    : l10n.spanSummaryMissingMonthsNone,
              ),
              const SizedBox(height: 12),
              _buildSummaryRow(
                context,
                icon: Icons.timelapse,
                color: context.reel.accent,
                label: l10n.spanSummaryMergeFormat,
                value: l10n.spanSummaryMergeFormatValue,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          missingCount > 0
              ? l10n.spanProceedWithMissingMonths(
                  missingCount,
                  source.missingLabels.join(', '),
                  readyCount,
                )
              : l10n.spanProceedComplete,
          style: TextStyle(color: context.reel.text, height: 1.4),
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: () => setState(() => _wizardStep = SpanWizardStep.idle),
                child: Text(l10n.cancel),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: _goMusicPick,
                child: Text(l10n.continueAction),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryRow(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        SizedBox(
          width: 110,
          child: Text(label, style: TextStyle(color: context.reel.text)),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ),
      ],
    );
  }

  /// 2. AŞAMA: Müzik Seçimi
  Widget _buildMusicPickView(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Text(
          l10n.spanMusicTitle,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: context.reel.accent,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.spanMusicBody,
          style: TextStyle(color: context.reel.muted, height: 1.3),
        ),
        const SizedBox(height: 20),
        MusicPicker(
          choice: _musicChoice,
          fileLabel: _pickedLabel,
          enabled: true,
          onChoice: _choose,
          onPickFile: _pickFile,
          pickedPath: _pickedPath,
          fileLocked: !ref.watch(plusProvider),
        ),
        if (_musicChoice == 'file' && _pickedPath != null) ...[
          const SizedBox(height: 16),
          MusicScrubber(
            audioPath: _pickedPath!,
            windowMs: _filmDurationMs,
            startMs: _musicStartMs,
            onStartMs: (ms) => setState(() => _musicStartMs = ms),
            fileLabel: _pickedLabel,
            onPickOther: _pickFile,
          ),
        ],
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: () => setState(() => _wizardStep = SpanWizardStep.dayCheck),
                child: Text(l10n.back),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: _render,
                child: Text(l10n.create),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 3. AŞAMA: İlerleme & Birleştirme
  Widget _buildRenderingView(BuildContext context) {
    final l10n = context.l10n;
    final failed = _status?.state == 'failed';
    final hasErr = _error != null;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 20, 28, 36),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: context.reel.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: failed || hasErr ? context.reel.danger : context.reel.accent,
                  width: 2,
                ),
              ),
              child: Icon(
                failed || hasErr ? Icons.error_outline : Icons.movie_filter_outlined,
                size: 40,
                color: failed || hasErr ? context.reel.danger : context.reel.accent,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              failed || hasErr
                  ? l10n.filmRenderFailedTitle
                  : l10n.spanRenderingTitle(widget.title),
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            if (failed || hasErr) ...[
              Text(
                _error ?? _status?.message ?? l10n.spanRenderErrorMessage,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.reel.danger, height: 1.35),
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: () => setState(() => _wizardStep = SpanWizardStep.dayCheck),
                child: Text(l10n.retry),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => setState(() => _wizardStep = SpanWizardStep.idle),
                child: Text(l10n.goBack),
              ),
            ] else ...[
              Text(
                _status?.message ?? l10n.spanPreparingMessage,
                style: TextStyle(color: context.reel.muted, fontSize: 15),
              ),
              const SizedBox(height: 24),
              const LinearProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                Platform.isIOS
                    ? l10n.filmBackgroundContinueInfoIos
                    : l10n.filmBackgroundContinueInfo,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.reel.muted, height: 1.35, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
