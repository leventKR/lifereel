import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifereel/src/data/app_database.dart';
import 'package:lifereel/src/providers.dart';
import 'package:lifereel/src/services/app_settings.dart';
import 'package:lifereel/src/services/daily_reminder.dart';
import 'package:lifereel/src/services/moment_ingest.dart';
import 'package:lifereel/src/services/paywall_placement.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/add_moment_page.dart';
import 'package:lifereel/src/ui/channel_bar.dart';
import 'package:lifereel/src/ui/film_grain.dart';
import 'package:lifereel/src/ui/friendly_error.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';
import 'package:lifereel/src/ui/moment_page.dart';
import 'package:lifereel/src/ui/month_film_page.dart';
import 'package:lifereel/src/ui/month_grid.dart';
import 'package:lifereel/src/ui/month_name_strip.dart';
import 'package:lifereel/src/ui/paywall_sheet.dart';
import 'package:lifereel/src/ui/settings_page.dart';
import 'package:lifereel/src/ui/thumb_cache.dart';
import 'package:lifereel/src/ui/tr_dates.dart';
import 'package:lifereel/src/ui/year_film_page.dart';
import 'package:lifereel/src/ui/year_month_list.dart';

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage>
    with WidgetsBindingObserver {
  late List<DateTime> _months;
  late int _initialIndex;
  late int _focusIndex;
  late final PageController _pageController;
  final Set<int> _monthPrefetched = {};
  Map<String, DayMoment>? _lastPrefetchMoments;
  int _jumpToken = 0;
  String? _reminderSignature;
  bool _reminderOfferDone = false;
  bool _reminderOfferBusy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final now = DateTime.now();
    _months = [
      for (var m = 1; m <= 12; m++) DateTime(now.year, m, 1),
    ];
    _initialIndex = (now.month - 1).clamp(0, _months.length - 1);
    _focusIndex = _initialIndex;
    _pageController = PageController(initialPage: _initialIndex);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _focusCurrentMonth();
  }

  void _focusCurrentMonth() {
    final now = DateTime.now();
    if (now.year != _months.first.year) {
      _months = [
        for (var m = 1; m <= 12; m++) DateTime(now.year, m, 1),
      ];
      _monthPrefetched.clear();
      _lastPrefetchMoments = null;
    }
    final target = (now.month - 1).clamp(0, _months.length - 1);
    setState(() {
      _initialIndex = target;
      _focusIndex = target;
      _jumpToken++;
    });
    if (_pageController.hasClients) {
      _pageController.jumpToPage(target);
    }
  }

  void _prefetchMonthNeighbors(
    int index,
    Map<String, DayMoment> moments,
  ) {
    if (!mounted) return;
    if (!identical(moments, _lastPrefetchMoments)) {
      _monthPrefetched.clear();
      _lastPrefetchMoments = moments;
    }
    final width = MediaQuery.sizeOf(context).width;
    final cellWidth = monthCellWidth(width);
    for (final i in [index - 1, index, index + 1]) {
      if (i < 0 || i >= _months.length) continue;
      if (!_monthPrefetched.add(i)) continue;
      precacheMonthThumbs(
        context,
        _months[i],
        moments,
        cellWidth: cellWidth,
      );
    }
  }

  Future<void> _openDay({
    required DateTime day,
    required int channelId,
    required Color color,
    required Map<String, DayMoment> moments,
  }) async {
    final id = dayIdOf(day);
    final moment = moments[id];
    if (moment == null) {
      await _openAdd(day, channelId);
      return;
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 380),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (context, animation, secondary) {
          return FadeTransition(
            opacity: animation,
            child: MomentPage(
              moment: moment,
              channelColor: color,
              onReplace: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => AddMomentPage(day: day, channelId: channelId),
                  ),
                );
              },
              onDelete: () => _deleteMoment(moment),
            ),
          );
        },
      ),
    );
  }

  Future<void> _deleteMoment(DayMoment moment) async {
    final removed = await ref.read(databaseProvider).deleteMoment(moment.id);
    for (final path in [removed.clipPath, removed.thumbPath]) {
      if (path == null) continue;
      final file = File(path);
      if (!file.existsSync()) continue;
      try {
        file.deleteSync();
      } catch (_) {}
    }
  }

  Future<void> _openAdd(DateTime day, int channelId) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddMomentPage(day: day, channelId: channelId),
      ),
    );
    if (saved == true) await _maybeFirstMomentPaywall();
  }

  /// Paywall A/B, `afterFirstMoment` arm: once the first moment's thumbnail
  /// is in the calendar, offer Plus once.
  Future<void> _maybeFirstMomentPaywall() async {
    if (ref.read(plusProvider)) return;
    if (!await takeFirstMomentPaywallSlot()) return;
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    await showPaywall(context, ref, fromOnboarding: true);
  }

  Future<void> _openFilm(String which, DateTime month, int channelId) async {
    if (which == 'year') {
      final db = ref.read(databaseProvider);
      final caches = await db.cachesInYear(channelId, month.year);
      final hasReadyMonth = caches.any((c) =>
          c.outputPath != null &&
          c.outputPath!.isNotEmpty &&
          File(c.outputPath!).existsSync());

      if (!mounted) return;
      if (!hasReadyMonth) {
        await _showEmptyYearAlert(month, channelId);
        return;
      }
    } else {
      final yearMonth = '${month.year.toString().padLeft(4, '0')}-'
          '${month.month.toString().padLeft(2, '0')}';
      final moments = await ref.read(databaseProvider).momentsInMonth(
            channelId: channelId,
            yearMonth: yearMonth,
          );
      if (!mounted) return;
      if (moments.isEmpty) {
        await _showEmptyMonthAlert(month, channelId);
        return;
      }
    }

    final page = switch (which) {
      'year' => YearFilmPage(channelId: channelId, year: month.year),
      _ => MonthFilmPage(channelId: channelId, month: month),
    };
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }

  Future<void> _showEmptyYearAlert(DateTime month, int channelId) async {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final year = month.year;
    final yearMonth = '${month.year.toString().padLeft(4, '0')}-'
        '${month.month.toString().padLeft(2, '0')}';
    final moments = await ref.read(databaseProvider).momentsInMonth(
          channelId: channelId,
          yearMonth: yearMonth,
        );
    final hasMonthMoments = moments.isNotEmpty;

    if (!mounted) return;
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: context.reel.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: context.reel.accent.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.movie_filter_outlined,
                  color: context.reel.accent,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.calendarYearFilmUnavailableTitle(year),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.calendarYearFilmUnavailableBody,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.reel.text,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.calendarYearFilmUnavailableHint(year),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.reel.muted,
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 24),
              if (hasMonthMoments)
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: () => Navigator.pop(ctx, 'create_month'),
                  icon: const Icon(Icons.movie_creation_outlined),
                  label: Text(
                    l10n.calendarCreateMonthFilmCta(
                      formatMonth(month, locale),
                    ),
                  ),
                )
              else
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: () => Navigator.pop(ctx, 'add_moment'),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.calendarAddSecondToday),
                ),
              const SizedBox(height: 10),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => Navigator.pop(ctx, 'cancel'),
                child: Text(l10n.cancel),
              ),
            ],
          ),
        ),
      ),
    );

    if (!mounted) return;
    if (action == 'create_month') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MonthFilmPage(channelId: channelId, month: month),
        ),
      );
    } else if (action == 'add_moment') {
      await _openAdd(DateTime.now(), channelId);
    }
  }

  Future<void> _showEmptyMonthAlert(DateTime month, int channelId) async {
    final l10n = context.l10n;
    final monthName = formatMonth(month, Localizations.localeOf(context));
    final add = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: context.reel.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: context.reel.accent.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.calendar_today_outlined,
                  color: context.reel.accent,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.calendarEmptyMonthTitle(monthName),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.calendarEmptyMonthBody,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.reel.text,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.calendarEmptyMonthHint,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.reel.muted,
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => Navigator.pop(ctx, true),
                icon: const Icon(Icons.add),
                label: Text(l10n.calendarAddSecondToday),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
            ],
          ),
        ),
      ),
    );

    if (add == true && mounted) {
      await _openAdd(DateTime.now(), channelId);
    }
  }

  static String _todayId() {
    final d = DateTime.now();
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  /// Keeps the next week of reminders in step with the calendar: today's
  /// reminder is dropped as soon as today has a moment.
  void _syncReminder(ReminderSettings reminder, Map<String, DayMoment> moments) {
    final today = _todayId();
    final hasToday = moments.containsKey(today);
    final sig = '${reminder.enabled}|${reminder.minutes}|$today|$hasToday|'
        '${Localizations.localeOf(context).languageCode}';
    if (sig == _reminderSignature) return;
    _reminderSignature = sig;
    final l10n = context.l10n;
    DailyReminder.instance.reschedule(
      settings: reminder,
      hasMomentToday: hasToday,
      l10n: l10n,
    );
  }

  /// One-time offer right after the first moment is saved, when the user has
  /// just seen the value. Never shown again, whatever the answer.
  Future<void> _maybeOfferReminder(
    ReminderSettings reminder,
    Map<String, DayMoment> moments,
  ) async {
    if (_reminderOfferDone || _reminderOfferBusy) return;
    if (moments.isEmpty || reminder.enabled) return;
    _reminderOfferBusy = true;
    try {
      if (await isReminderPromptSeen()) {
        _reminderOfferDone = true;
        return;
      }
      // Wait until the calendar is on top (not under the editor or paywall).
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      _reminderOfferDone = true;
      await markReminderPromptSeen();
      if (!mounted) return;
      final l10n = context.l10n;
      final time = reminder.time;
      final yes = await showModalBottomSheet<bool>(
        context: context,
        backgroundColor: context.reel.surface,
        isScrollControlled: true,
        builder: (ctx) => SafeArea(
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.notifications_none,
                      color: ctx.reel.accent,
                      size: 32,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.reminderSheetTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(ctx).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.reminderSheetBody,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: ctx.reel.muted, height: 1.35),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(
                        l10n.reminderSheetConfirm(time.format(ctx)),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text(
                        l10n.notNow,
                        style: TextStyle(color: ctx.reel.muted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      if (yes == true) {
        // Permission is asked only now; a "no" just leaves it off.
        await ref.read(reminderProvider.notifier).enable();
      }
    } finally {
      _reminderOfferBusy = false;
    }
  }

  /// "3 days captured this month · 2-day streak". The streak part is left
  /// out below 2 days so a broken run is never called out.
  String? _progressText(BuildContext context, Map<String, DayMoment> moments) {
    if (moments.isEmpty) return null;
    final l10n = context.l10n;
    final today = DateUtils.dateOnly(DateTime.now());
    String id(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    final monthPrefix = id(today).substring(0, 8);
    final monthCount = moments.keys.where((k) => k.startsWith(monthPrefix)).length;
    if (monthCount == 0) return null;
    // A run counts up to today, or up to yesterday while today is still open.
    var cursor = moments.containsKey(id(today))
        ? today
        : today.subtract(const Duration(days: 1));
    var streak = 0;
    while (moments.containsKey(id(cursor))) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    final parts = [
      l10n.calendarProgressMonth(monthCount),
      if (streak >= 2) l10n.calendarProgressStreak(streak),
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final channelAsync = ref.watch(resolvedChannelProvider);
    final plus = ref.watch(plusProvider);

    return Scaffold(
      body: Stack(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  context.reel.scrimTop,
                  context.reel.bg,
                  context.reel.scrimBottom,
                ],
              ),
            ),
            child: SizedBox.expand(),
          ),
          const FilmGrain(opacity: 0.04),
          channelAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(friendlyError(e, l10n))),
            data: (channel) {
              final calendarYear = _months.first.year;
              final momentsAsync = ref.watch(
                momentsByDayInYearProvider(
                  (channelId: channel.id, year: calendarYear),
                ),
              );
              final moments = momentsAsync.valueOrNull ?? {};
              final reminder = ref.watch(reminderProvider);
              if (momentsAsync.hasValue) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  _syncReminder(reminder, moments);
                  _maybeOfferReminder(reminder, moments);
                });
              }
              final color = Color(channel.colorArgb);
              final inkColor = channelInk(context, color);
              final jobs = ref.watch(ingestProvider);
              final busyDays = jobs.entries
                  .where((e) => e.value.running)
                  .map((e) => e.key)
                  .toSet();
              final banner = jobs.values.where((j) => j.message.isNotEmpty);
              final showEmpty = momentsAsync.hasValue && moments.isEmpty;

              return SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
                      child: Row(
                        children: [
                          Text(
                            l10n.appTitle,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(color: inkColor, height: 1),
                          ),
                          const Spacer(),
                          if (!plus)
                            Container(
                              margin: const EdgeInsets.only(right: 6),
                              child: InkWell(
                                onTap: () => showPaywall(context, ref),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: context.reel.accent.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: context.reel.accent.withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Text(
                                    l10n.plusLabel,
                                    style: TextStyle(
                                      color: context.reel.accent,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          IconButton(
                            tooltip: l10n.settingsTitle,
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const SettingsPage(),
                                ),
                              );
                            },
                            icon: Icon(Icons.more_vert, color: context.reel.text),
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 8, bottom: 4),
                      child: ChannelBar(),
                    ),
                    if (showEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                        child: Text(
                          l10n.calendarEmptyChannelHint,
                          style: TextStyle(
                            color: context.reel.muted,
                            height: 1.35,
                          ),
                        ),
                      )
                    else if (_progressText(context, moments) case final p?)
                      // Takes the empty-hint slot once there are moments, so
                      // the calendar does not get a new row.
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 2, 20, 4),
                        child: Text(
                          p,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: context.reel.muted,
                            fontSize: 13,
                            height: 1.3,
                          ),
                        ),
                      ),
                    Expanded(
                      child: Stack(
                        children: [
                          Positioned.fill(child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                          child: KeyedSubtree(
                          key: ValueKey(channel.id),
                          child: momentsAsync.when(
                            loading: () => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            error: (e, _) =>
                                Center(child: Text(friendlyError(e, l10n))),
                            data: (_) {
                              final layout = ref.watch(appSettingsProvider).layout;
                              if (layout == CalendarLayout.month) {
                                final needsPrefetch =
                                    !identical(moments, _lastPrefetchMoments) ||
                                    [
                                      _focusIndex - 1,
                                      _focusIndex,
                                      _focusIndex + 1,
                                    ].any(
                                      (i) =>
                                          i >= 0 &&
                                          i < _months.length &&
                                          !_monthPrefetched.contains(i),
                                    );
                                if (needsPrefetch) {
                                  WidgetsBinding.instance
                                      .addPostFrameCallback((_) {
                                    if (mounted) {
                                      _prefetchMonthNeighbors(
                                        _focusIndex,
                                        moments,
                                      );
                                    }
                                  });
                                }
                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    SizedBox(
                                      height: 76,
                                      child: MonthNameStrip(
                                        months: _months,
                                        selectedIndex: _focusIndex,
                                        color: color,
                                        onSelected: (index) {
                                          setState(() => _focusIndex = index);
                                          _prefetchMonthNeighbors(
                                            index,
                                            moments,
                                          );
                                          if (_pageController.hasClients) {
                                            _pageController.animateToPage(
                                              index,
                                              duration: const Duration(
                                                milliseconds: 280,
                                              ),
                                              curve: Curves.easeOut,
                                            );
                                          }
                                        },
                                      ),
                                    ),
                                    Expanded(
                                      child: PageView.builder(
                                        controller: _pageController,
                                        itemCount: _months.length,
                                        onPageChanged: (index) {
                                          setState(() => _focusIndex = index);
                                          _prefetchMonthNeighbors(
                                            index,
                                            moments,
                                          );
                                        },
                                        itemBuilder: (context, index) {
                                          final month = _months[index];
                                          return Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.stretch,
                                              children: [
                                                ColoredBox(
                                                  color: context.reel.bg,
                                                  child: MonthHeading(
                                                    month: month,
                                                    color: color,
                                                    onSelected: (which) =>
                                                        _openFilm(
                                                      which,
                                                      month,
                                                      channel.id,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: LayoutBuilder(
                                                    builder: (context, box) =>
                                                        SingleChildScrollView(
                                                      child: MonthGrid(
                                                        month: month,
                                                        channelId: channel.id,
                                                        momentsByDay: moments,
                                                        channelColor: color,
                                                        busyDayIds: busyDays,
                                                        availableHeight:
                                                            box.maxHeight,
                                                        revealToday: true,
                                                        onDayTap: (day) =>
                                                            _openDay(
                                                          day: day,
                                                          channelId: channel.id,
                                                          color: color,
                                                          moments: moments,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                );
                              }
                              return YearMonthList(
                                months: _months,
                                initialIndex: _focusIndex,
                                channelId: channel.id,
                                momentsByDay: moments,
                                channelColor: color,
                                busyDayIds: busyDays,
                                onDayTap: (day) => _openDay(
                                  day: day,
                                  channelId: channel.id,
                                  color: color,
                                  moments: moments,
                                ),
                                onFilmSelected: (month, which) =>
                                    _openFilm(which, month, channel.id),
                                onMonthVisible: (index) => _focusIndex = index,
                                jumpToken: _jumpToken,
                              );
                            },
                          ),
                        ),
                      )),
                          // Overlay so ingest progress never shifts the grid
                          // under the user's finger.
                          if (banner.isNotEmpty)
                            Positioned(
                              left: 12,
                              right: 12,
                              bottom: 12,
                              child: Material(
                                color: context.reel.surface,
                                elevation: 3,
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                    for (final job in banner)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.calendarBannerJobMessage(
                                  job.dayId,
                                  job.message,
                                ),
                                style: TextStyle(
                                  color: job.running
                                      ? context.reel.muted
                                      : context.reel.danger,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            if (!job.running)
                              IconButton(
                                onPressed: () => ref
                                    .read(ingestProvider.notifier)
                                    .dismiss(job.dayId),
                                tooltip: l10n.closeTooltip,
                                icon: const Icon(Icons.close, size: 16),
                              ),
                          ],
                        ),
                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: FilledButton.icon(
                        onPressed: () => _openAdd(DateTime.now(), channel.id),
                        icon: const Icon(Icons.add),
                        label: Text(l10n.calendarAddSecondTodayLower),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

