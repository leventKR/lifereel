import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifereel/src/data/app_database.dart';
import 'package:lifereel/src/platform/render_api.g.dart';
import 'package:lifereel/src/providers.dart';
import 'package:lifereel/src/services/analytics.dart';
import 'package:lifereel/src/services/clip_durations.dart';
import 'package:lifereel/src/services/film_paths.dart';
import 'package:lifereel/src/services/onboarding_prefs.dart';
import 'package:lifereel/src/services/review_prompt.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/add_moment_page.dart';
import 'package:lifereel/src/ui/film_cover.dart';
import 'package:lifereel/src/ui/film_player_page.dart';
import 'package:lifereel/src/ui/film_stepper.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';
import 'package:lifereel/src/ui/music_picker.dart';
import 'package:lifereel/src/ui/music_scrubber.dart';
import 'package:lifereel/src/ui/paywall_sheet.dart';
import 'package:lifereel/src/ui/share_origin.dart';
import 'package:lifereel/src/ui/tr_dates.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

enum FilmWizardStep { idle, dayCheck, musicPick, rendering }

class MonthFilmPage extends ConsumerStatefulWidget {
  const MonthFilmPage({
    super.key,
    required this.channelId,
    required this.month,
  });

  final int channelId;
  final DateTime month;

  @override
  ConsumerState<MonthFilmPage> createState() => _MonthFilmPageState();
}

class _MonthFilmPageState extends ConsumerState<MonthFilmPage> {
  late DateTime _selectedMonth;
  List<DayMoment> _moments = [];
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
  FilmWizardStep _wizardStep = FilmWizardStep.idle;

  String get _yearMonth =>
      '${_selectedMonth.year.toString().padLeft(4, '0')}-'
      '${_selectedMonth.month.toString().padLeft(2, '0')}';

  String _title(BuildContext context) =>
      formatMonth(_selectedMonth, Localizations.localeOf(context));

  int get _daysInMonth =>
      DateUtils.getDaysInMonth(_selectedMonth.year, _selectedMonth.month);

  int get _missing => _daysInMonth - _moments.length;

  bool get _running => _status?.state == 'running';

  bool get _hasFile => _playPath != null && File(_playPath!).existsSync();

  String? get _musicPath =>
      musicKeyFor(choice: _musicChoice, pickedPath: _pickedPath);

  /// Days can have different clip lengths (Plus), so the film is their sum.
  int get _filmDurationMs => ClipDurations.totalMs(
        _moments.map((m) => m.durationMs),
      ).clamp(1000, 1 << 30);

  int get _filmSeconds => (_filmDurationMs / 1000).round();

  @override
  void initState() {
    super.initState();
    _selectedMonth = widget.month;
    _load();
  }

  void _changeMonth(DateTime newMonth) {
    if (_selectedMonth.year == newMonth.year &&
        _selectedMonth.month == newMonth.month) {
      return;
    }
    _poll?.cancel();
    setState(() {
      _selectedMonth = newMonth;
      _loading = true;
      _status = null;
      _dryPath = null;
      _playPath = null;
      _error = null;
      _wizardStep = FilmWizardStep.idle;
    });
    _load();
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final db = ref.read(databaseProvider);
    final api = ref.read(renderApiProvider);
    final moments = await db.momentsInMonth(
      channelId: widget.channelId,
      yearMonth: _yearMonth,
    );
    final dry = await _filmPath();
    final status = await api.getMonthRenderStatus(widget.channelId, _yearMonth);
    if (!mounted) return;
    final play = _resolvePlay(dry, status);
    setState(() {
      _moments = moments;
      _dryPath = dry;
      _playPath = play;
      _status = status;
      _loading = false;
      if (status.state == 'running') {
        _wizardStep = FilmWizardStep.rendering;
      }
    });
    if (status.state == 'running') _startPoll();
    if (status.state == 'succeeded' && status.outputPath.isNotEmpty) {
      await db.saveMonthRender(
        channelId: widget.channelId,
        yearMonth: _yearMonth,
        outputPath: status.outputPath,
      );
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

  Future<String> _filmPath() =>
      lifereelFilmPath('c${widget.channelId}_$_yearMonth.mp4');

  void _startPoll() {
    _poll?.cancel();
    _poll = Timer.periodic(const Duration(milliseconds: 700), (_) => _refresh());
  }

  Future<void> _refresh() async {
    final status = await ref
        .read(renderApiProvider)
        .getMonthRenderStatus(widget.channelId, _yearMonth);
    if (!mounted) return;
    if (status.state == 'succeeded') {
      _poll?.cancel();
      if (status.outputPath.isNotEmpty) {
        await ref.read(databaseProvider).saveMonthRender(
              channelId: widget.channelId,
              yearMonth: _yearMonth,
              outputPath: status.outputPath,
            );
      }
      final dry = status.outputPath.isNotEmpty
          ? status.outputPath
          : (_dryPath ?? await _filmPath());
      final play = _resolvePlay(dry, status);
      if (!mounted) return;
      setState(() {
        _status = status;
        _dryPath = dry;
        _playPath = play;
        _wizardStep = FilmWizardStep.idle;
      });
      await _maybeSoftTeaser();
    } else if (status.state == 'failed') {
      _poll?.cancel();
      setState(() => _status = status);
    } else {
      setState(() => _status = status);
    }
  }

  Future<void> _startRender() async {
    if (_moments.isEmpty || _running) return;
    if (_musicChoice == 'file' && _pickedPath == null) return;
    // Bundled soundtracks are free; only music picked from the device is Plus.
    if (_musicChoice == 'file' &&
        !await ensurePlus(context, ref, reason: context.l10n.plusReasonMusic)) {
      return;
    }
    if (!mounted) return;
    setState(() {
      _error = null;
      _wizardStep = FilmWizardStep.rendering;
    });
    final title = _title(context);
    final output = _dryPath ?? await _filmPath();
    final watermark = !ref.read(plusProvider);
    try {
      final status = await ref.read(renderApiProvider).enqueueMonthRender(
            MonthRenderRequest(
              channelId: widget.channelId,
              yearMonth: _yearMonth,
              title: title,
              clipPaths: _moments.map((m) => m.clipPath).toList(),
              clipDurationsMs: _moments.map((m) => m.durationMs).toList(),
              outputPath: output,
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
      Analytics.log('film_render_start', {
        'kind': 'month',
        'clips': _moments.length,
        'music': _musicChoice,
        'watermark': watermark ? 1 : 0,
      });
    } catch (e, stack) {
      Analytics.recordError(e, stack, reason: 'month_render_enqueue');
      if (!mounted) return;
      setState(() => _error = context.l10n.filmRenderQueueError);
    }
  }

  Future<void> _chooseMusic(String choice) async {
    if (choice == 'file' &&
        !await ensurePlus(context, ref, reason: context.l10n.plusReasonMusic)) {
      return;
    }
    if (!mounted) return;
    setState(() {
      _musicChoice = choice;
      if (choice != 'file') _musicStartMs = 0;
    });
  }

  Future<void> _pickMusic() async {
    if (!await ensurePlus(context, ref, reason: context.l10n.plusReasonMusic)) {
      return;
    }
    final picked = await pickDeviceMusic();
    if (!mounted) return;
    if (picked == null) {
      setState(() => _error = null);
      return;
    }
    setState(() {
      _musicChoice = 'file';
      _pickedPath = picked.path;
      _pickedLabel = picked.label;
      _musicStartMs = 0;
      _error = null;
    });
  }

  Future<void> _share() async {
    final path = _playPath;
    if (path == null || !File(path).existsSync()) return;
    Analytics.log('film_share', {'kind': 'month'});
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path)],
        text: _title(context),
        sharePositionOrigin: shareOriginOf(context),
      ),
    );
  }

  Future<void> _play() async {
    final path = _playPath;
    if (path == null) return;
    // Free films carry a watermark: offer Plus after the film has played,
    // never before the user has seen it.
    final upsell = !ref.read(plusProvider);
    var watched = false;
    Analytics.log('film_play', {'kind': 'month', 'plus': upsell ? 0 : 1});
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FilmPlayerPage(
          path: path,
          title: _title(context),
          onUpgrade: upsell
              ? (playerContext) => showPaywall(
                    playerContext,
                    ref,
                    reason: playerContext.l10n.filmEndCardTitle,
                  )
              : null,
          onWatched: () => watched = true,
        ),
      ),
    );
    if (watched && mounted) {
      Analytics.log('film_watched', {'kind': 'month'});
      await maybeAskForReview();
    }
  }

  Future<void> _maybeSoftTeaser() async {
    if (!mounted) return;
    if (ref.read(plusProvider)) return;
    if (await isSoftTeaserSeen()) return;
    if (!mounted) return;
    await markSoftTeaserSeen();
    if (!mounted) return;
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.reel.surface,
        title: Text(context.l10n.monthFilmReadyUpsellTitle),
        content: Text(
          context.l10n.monthFilmReadyUpsellBody,
          style: TextStyle(height: 1.35),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.later),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.watchFilm),
          ),
        ],
      ),
    );
    if (go == true && mounted) {
      await _play();
    }
  }

  Future<void> _addMomentForMonth() async {
    final now = DateTime.now();
    final isCurrentMonth =
        _selectedMonth.year == now.year && _selectedMonth.month == now.month;
    final targetDay = isCurrentMonth
        ? now
        : DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddMomentPage(
          day: targetDay,
          channelId: widget.channelId,
        ),
      ),
    );
    if (mounted) {
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              tooltip: l10n.monthFilmPrevTooltip,
              onPressed: (_running || _wizardStep != FilmWizardStep.idle)
                  ? null
                  : () => _changeMonth(
                        DateTime(_selectedMonth.year, _selectedMonth.month - 1, 1),
                      ),
            ),
            Flexible(
              child: Text(
                _title(context),
                style: Theme.of(context).textTheme.headlineSmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              tooltip: l10n.monthFilmNextTooltip,
              onPressed: (_running || _wizardStep != FilmWizardStep.idle)
                  ? null
                  : () => _changeMonth(
                        DateTime(_selectedMonth.year, _selectedMonth.month + 1, 1),
                      ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _buildCurrentView(context),
    );
  }

  Widget _buildCurrentView(BuildContext context) {
    final l10n = context.l10n;
    if (_wizardStep == FilmWizardStep.idle) {
      return _buildIdleView(context);
    }

    final currentStep = switch (_wizardStep) {
      FilmWizardStep.dayCheck => FilmStep.check,
      FilmWizardStep.musicPick => FilmStep.music,
      _ => FilmStep.render,
    };

    final failed = _status?.state == 'failed' || _error != null;

    return Column(
      children: [
        FilmStepper(
          current: currentStep,
          labels: [l10n.filmStepCheck, l10n.filmStepMusic, l10n.filmStepCreate],
          failed: failed,
          onStepTap: _running
              ? null
              : (step) {
                  setState(() {
                    _wizardStep = step == FilmStep.check
                        ? FilmWizardStep.dayCheck
                        : FilmWizardStep.musicPick;
                  });
                },
        ),
        Expanded(
          child: FilmStepSwitcher(
            currentStep: currentStep,
            child: switch (_wizardStep) {
              FilmWizardStep.dayCheck => _buildDayCheckView(context),
              FilmWizardStep.musicPick => _buildMusicPickView(context),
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
    final ready = _hasFile;
    final duration = filmDurationLabel(context, _status?.outputDurationUs ?? 0);
    final poster = _moments.isEmpty ? null : _moments.first.thumbPath;
    final title = _title(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text(
          ready ? l10n.monthFilmTitleReady(title) : l10n.monthFilmTitlePlain(title),
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: context.reel.accent,
              ),
        ),
        const SizedBox(height: 12),
        if (ready) ...[
          FilmCover(
            posterPath: poster,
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
          _moments.isEmpty
              ? l10n.monthFilmNoMoments(title)
              : _missing == 0
                  ? l10n.monthFilmAllDaysFilled(_moments.length, _daysInMonth)
                  : l10n.monthFilmMissingDays(
                      _missing,
                      _moments.length,
                      _daysInMonth,
                    ),
          style: TextStyle(color: context.reel.text, height: 1.35),
        ),
        const SizedBox(height: 24),
        if (_moments.isEmpty)
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: _addMomentForMonth,
            icon: const Icon(Icons.add),
            label: Text(l10n.monthFilmAddMomentCta(title)),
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
            onPressed: () => setState(() => _wizardStep = FilmWizardStep.dayCheck),
            icon: const Icon(Icons.refresh),
            label: Text(l10n.recreateFilm),
          ),
        ] else
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: () => setState(() => _wizardStep = FilmWizardStep.dayCheck),
            child: Text(l10n.createFilm),
          ),
      ],
    );
  }

  /// 1. AŞAMA: Gün Kontrolü ve Onay
  Widget _buildDayCheckView(BuildContext context) {
    final l10n = context.l10n;
    final title = _title(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Text(
          l10n.monthFilmDayCheckTitle,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: context.reel.accent,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.monthFilmDayCheckBody,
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
                  Icon(Icons.calendar_month, color: context.reel.accent, size: 28),
                  const SizedBox(width: 12),
                  Text(
                    l10n.monthFilmSummaryTitle(title),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
                  ),
                ],
              ),
              const Divider(height: 28),
              _buildSummaryRow(
                context,
                icon: Icons.check_circle_outline,
                color: context.reel.success,
                label: l10n.monthFilmSummaryFilledDays,
                value: l10n.monthFilmSummaryDaysValue(_moments.length),
              ),
              const SizedBox(height: 12),
              _buildSummaryRow(
                context,
                icon: Icons.highlight_off,
                color: _missing > 0 ? context.reel.warning : context.reel.muted,
                label: l10n.monthFilmSummaryMissingDays,
                value: l10n.monthFilmSummaryDaysValue(_missing),
              ),
              const SizedBox(height: 12),
              _buildSummaryRow(
                context,
                icon: Icons.timelapse,
                color: context.reel.accent,
                label: l10n.monthFilmSummaryEstimatedDuration,
                value: l10n.monthFilmSummarySecondsValue(_filmSeconds),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          _missing > 0
              ? l10n.monthFilmProceedWithMissing(_missing, _filmSeconds)
              : l10n.monthFilmProceedComplete(_filmSeconds),
          style: TextStyle(color: context.reel.text, height: 1.4),
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: () => setState(() => _wizardStep = FilmWizardStep.idle),
                child: Text(l10n.cancel),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: () => setState(() => _wizardStep = FilmWizardStep.musicPick),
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
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label, style: TextStyle(color: context.reel.text)),
        ),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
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
          l10n.monthFilmMusicTitle,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: context.reel.accent,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.monthFilmMusicBody,
          style: TextStyle(color: context.reel.muted, height: 1.3),
        ),
        const SizedBox(height: 20),
        MusicPicker(
          choice: _musicChoice,
          fileLabel: _pickedLabel,
          enabled: true,
          onChoice: _chooseMusic,
          onPickFile: _pickMusic,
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
            onPickOther: _pickMusic,
          ),
        ],
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: () => setState(() => _wizardStep = FilmWizardStep.dayCheck),
                child: Text(l10n.back),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: _startRender,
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
    final title = _title(context);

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
                  : l10n.monthFilmRenderingTitle(title),
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            if (failed || hasErr) ...[
              Text(
                _error ?? _status?.message ?? l10n.monthFilmRenderErrorMessage,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.reel.danger, height: 1.35),
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: () => setState(() => _wizardStep = FilmWizardStep.dayCheck),
                child: Text(l10n.retry),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => setState(() => _wizardStep = FilmWizardStep.idle),
                child: Text(l10n.goBack),
              ),
            ] else ...[
              Text(
                _status?.message ?? l10n.monthFilmPreparingMessage,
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
