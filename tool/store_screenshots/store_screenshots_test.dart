// App Store screenshots: renders the real LifeReel screens headlessly at
// iPhone 6.9" size (440 x 956 pt @3x = 1320 x 2868 px).
//
//   flutter test tool/store_screenshots/store_screenshots_test.dart \
//     --dart-define=SHOT_IMAGES=<folder of jpg moments> \
//     --dart-define=SHOT_OUT=<output folder> --dart-define=SHOT_LANG=en
//
// Then tool/store_screenshots/compose.py adds headlines and the background.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifereel/l10n/app_localizations.dart';
import 'package:lifereel/src/data/app_database.dart';
import 'package:lifereel/src/platform/render_api.g.dart';
import 'package:lifereel/src/providers.dart';
import 'package:lifereel/src/services/app_settings.dart';
import 'package:lifereel/src/services/clip_durations.dart';
import 'package:lifereel/src/services/plus_controller.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/calendar_page.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';
import 'package:lifereel/src/ui/micro_scrubber.dart';
import 'package:lifereel/src/ui/month_film_page.dart';
import 'package:lifereel/src/ui/onboarding_page.dart';
import 'package:lifereel/src/ui/tr_dates.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

const _imagesDir = String.fromEnvironment('SHOT_IMAGES');
const _outDir = String.fromEnvironment('SHOT_OUT');
const _lang = String.fromEnvironment('SHOT_LANG', defaultValue: 'en');

class _FixedPlus extends PlusController {
  _FixedPlus(bool value) : super() {
    state = value;
  }
}

class _FixedSettings extends AppSettingsController {
  _FixedSettings(AppSettings initial) : super() {
    state = initial;
  }
}

class _FakeRenderApi extends RenderHostApi {
  _FakeRenderApi(this.status);
  MonthRenderStatus status;

  @override
  Future<MonthRenderStatus> getMonthRenderStatus(int c, String ym) async =>
      status;

  @override
  Future<MonthRenderStatus> enqueueMonthRender(MonthRenderRequest r) async =>
      status;
}

class _FakeVideo extends ValueNotifier<VideoPlayerValue>
    implements VideoPlayerController {
  _FakeVideo(Duration d)
      : super(VideoPlayerValue(
          duration: d,
          isInitialized: true,
          size: const Size(1080, 1920),
        ));

  @override
  Future<void> seekTo(Duration position) async =>
      value = value.copyWith(position: position);
  @override
  Future<void> play() async => value = value.copyWith(isPlaying: true);
  @override
  Future<void> pause() async => value = value.copyWith(isPlaying: false);
  @override
  Future<void> dispose() async => super.dispose();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      final f = File(path);
      if (f.existsSync()) {
        final bytes = await f.readAsBytes();
        loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      }
    }
    await loader.load();
  }

  await load('CormorantGaramond', ['assets/fonts/CormorantGaramond-SemiBold.ttf']);
  await load('Figtree', ['assets/fonts/Figtree-Regular.ttf']);
  final flutterRoot = p.dirname(p.dirname(Platform.resolvedExecutable));
  final candidates = [
    p.join(flutterRoot, 'artifacts', 'material_fonts'),
    r'C:\src\flutter\bin\cache\artifacts\material_fonts',
  ];
  final mf = candidates.firstWhere(
    (d) => Directory(d).existsSync(),
    orElse: () => candidates.last,
  );
  await load('MaterialIcons', [p.join(mf, 'materialicons-regular.otf')]);
  await load('Roboto', [
    p.join(mf, 'roboto-regular.ttf'),
    p.join(mf, 'roboto-medium.ttf'),
    p.join(mf, 'roboto-bold.ttf'),
  ]);
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3.0);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final out = File(p.join(_outDir, '$name.png'));
    out.parent.createSync(recursive: true);
    await out.writeAsBytes(bytes!.buffer.asUint8List(), flush: true);
    image.dispose();
  });
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 150)),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }
}

String _img(String name) => p.join(_imagesDir, '$name.jpg');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final tmp = Directory.systemTemp.createTempSync('lifereel_shots');

  setUpAll(() async {
    await _loadFonts();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => tmp.path,
    );
  });

  testWidgets('store screenshots', timeout: const Timeout(Duration(minutes: 3)),
      (tester) async {
    expect(_imagesDir, isNotEmpty, reason: 'pass --dart-define=SHOT_IMAGES');
    expect(_outDir, isNotEmpty, reason: 'pass --dart-define=SHOT_OUT');
    final tr = _lang == 'tr';
    final locale = Locale(_lang);

    tester.view.devicePixelRatio = 3.0;
    tester.view.physicalSize = const Size(440 * 3, 956 * 3);
    tester.view.padding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
    tester.view.viewPadding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
    PaintingBinding.instance.imageCache
      ..maximumSize = 2000
      ..maximumSizeBytes = 512 << 20;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({
      'reminder_prompt_seen': true,
      'reminder_enabled': false,
      'onboarding_seen': true,
      'soft_teaser_seen': true,
      'calendar_layout': 'month',
      'theme_mode': 'dark',
      'app_locale': _lang,
    });

    final now = DateTime.now();
    final prev = DateTime(now.year, now.month - 1, 1);
    final prevDays = DateUtils.getDaysInMonth(prev.year, prev.month);
    String dayId(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

    // Previous month complete (the hero film has no skipped days), current month full so far.
    const pool = [
      'family_sunset', 'coffee_pour', 'beach_waves', 'friends_cafe',
      'smiling_dog', 'hiking_couple', 'birthday_candles', 'baby_hands',
      'sunset_road', 'white_puppies_cuddle', 'mother_spinning', 'city_night',
      'toddler_grass', 'couple_sunset', 'baby_clapping', 'rain_window',
      'white_river_splash', 'baby_smile', 'warm_smile', 'fireworks_beach',
      'flow_3_baby_first_steps', 'white_bed_play', 'baby_raised', 'mother_bed',
      'white_sleeping', 'flow_2_baby_tiny_hand',
    ];
    final entries = <DateTime, String>{};
    var k = 0;
    for (var d = 1; d <= prevDays; d++) {
      entries[DateTime(prev.year, prev.month, d)] = pool[k++ % pool.length];
    }
    for (var d = 1; d <= now.day; d++) {
      entries[DateTime(now.year, now.month, d)] = pool[(k++ + 5) % pool.length];
    }

    final db = (await tester.runAsync(() async {
      final db = AppDatabase(NativeDatabase.memory());
      final main = await db.defaultChannel();
      await db.createChannel(name: tr ? 'Bebek' : 'Baby', colorArgb: 0xFFE8A0B4);
      await db.createChannel(name: tr ? 'Seyahat' : 'Travel', colorArgb: 0xFF7EB6D9);
      await db.createChannel(name: 'Max', colorArgb: 0xFFE07A5F);
      for (final e in entries.entries) {
        final path = _img(e.value);
        await db.upsertMoment(DayMomentsCompanion.insert(
          channelId: main.id,
          dayId: dayId(e.key),
          sourceKind: 'video',
          effectId: e.key.day % 3,
          clipPath: path,
          thumbPath: path,
          durationMs: const Value(1000),
        ));
      }
      return db;
    }))!;
    addTearDown(() async => tester.runAsync(db.close));

    // Warm the image cache so thumbnails paint on the first frame.
    await tester.pumpWidget(MaterialApp(
      theme: buildLifeReelTheme(LifeReelPalette.dark),
      home: const SizedBox.shrink(),
    ));
    final warm = tester.element(find.byType(SizedBox));
    await tester.runAsync(() async {
      for (final name in pool.toSet()) {
        final base = FileImage(File(_img(name)));
        await precacheImage(base, warm);
        for (var w = 120; w <= 200; w++) {
          await precacheImage(ResizeImage(base, width: w), warm);
        }
      }
    });

    Widget app(GlobalKey key, Widget home, {RenderHostApi? api}) {
      return ProviderScope(
        key: UniqueKey(),
        overrides: [
          databaseProvider.overrideWithValue(db),
          plusProvider.overrideWith((_) => _FixedPlus(true)),
          appSettingsProvider.overrideWith((_) => _FixedSettings(AppSettings(
                layout: CalendarLayout.month,
                themeMode: ThemeMode.dark,
                channelDisplayMode: ChannelDisplayMode.name,
                locale: locale,
              ))),
          if (api != null) renderApiProvider.overrideWithValue(api),
        ],
        child: RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildLifeReelTheme(LifeReelPalette.dark),
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: home,
          ),
        ),
      );
    }

    // 0. Onboarding (privacy promise).
    {
      final key = GlobalKey();
      await tester.pumpWidget(app(key, const OnboardingPage()));
      await tester.runAsync(() async {
        await precacheImage(
          const AssetImage('assets/images/onboarding_1.jpg'),
          tester.element(find.byType(OnboardingPage)),
        );
      });
      await _settle(tester);
      await _capture(tester, key, '06_onboarding');
    }

    final prevShort = monthsShortFor(locale)[prev.month - 1];

    // 1. Calendar, previous (full) month.
    {
      final key = GlobalKey();
      await tester.pumpWidget(app(key, const CalendarPage()));
      await _settle(tester);
      final tab = find.text(prevShort);
      if (tab.evaluate().isNotEmpty) {
        await tester.tap(tab.first);
        await tester.pump(const Duration(milliseconds: 600));
        await _settle(tester);
      }
      await _capture(tester, key, '02_calendar');
    }

    // 2. MicroScrubber on a video.
    {
      final controller = _FakeVideo(const Duration(milliseconds: 5200));
      addTearDown(controller.dispose);
      final strip = [
        for (final n in const [
          'mother_spinning', 'mother_spinning', 'mother_spinning',
          'mother_spinning', 'mother_spinning', 'mother_spinning',
          'mother_spinning',
        ])
          _img(n),
      ];
      final key = GlobalKey();
      await tester.pumpWidget(app(
        key,
        _ScrubberHarness(
          day: DateTime(prev.year, prev.month, 14), // same month as the other shots
          preview: _img('mother_spinning'),
          controller: controller,
          startMs: 1900,
          strip: strip,
        ),
      ));
      await _settle(tester);
      await _capture(tester, key, '03_scrubber');
    }

    // 2b. Film player, mid-playback (a decoded frame stands in for the video).
    {
      final key = GlobalKey();
      await tester.pumpWidget(app(
        key,
        _PlayerHarness(
          title: formatMonth(prev, locale),
          frame: _img('flow_3_baby_first_steps'),
        ),
      ));
      await _settle(tester);
      await _capture(tester, key, '01_player');
    }

    // 3–4. Month film: ready poster, then music step.
    {
      final channels = await tester.runAsync(() => db.select(db.channels).get());
      final mainCh = channels!.first;
      final film = File(p.join(tmp.path, 'ready.mp4'))..writeAsBytesSync([0, 1]);
      final api = _FakeRenderApi(MonthRenderStatus(
        state: 'succeeded',
        message: 'Ready',
        outputPath: film.path,
        playbackPath: film.path,
        elapsedMs: 1800,
        usedFallback: false,
        outputDurationUs: prevDays * 1000000,
      ));
      final key = GlobalKey();
      await tester.pumpWidget(app(
        key,
        MonthFilmPage(channelId: mainCh.id, month: prev),
        api: api,
      ));
      await _settle(tester);
      await _capture(tester, key, '04_film_ready');

      final l10n = lookupAppLocalizations(locale);
      final recreate = find.textContaining(l10n.recreateFilm);
      if (recreate.evaluate().isNotEmpty) {
        await tester.tap(recreate.first);
        await tester.pumpAndSettle();
        final cont = find.text(l10n.continueButton).evaluate().isNotEmpty ? find.text(l10n.continueButton) : find.text(l10n.continueAction);
        if (cont.evaluate().isNotEmpty) {
          await tester.tap(cont.first);
          await tester.pumpAndSettle();
          final golden = find.text('Golden Hour');
          if (golden.evaluate().isNotEmpty) {
            await tester.tap(golden.first);
            await tester.pumpAndSettle();
          }
          await _capture(tester, key, '05_music');
        }
      }
    }
  });
}

/// The AddMomentPage video editor chrome with the real [MicroScrubber];
/// a decoded frame stands in for the platform video texture.
class _ScrubberHarness extends StatelessWidget {
  const _ScrubberHarness({
    required this.day,
    required this.preview,
    required this.controller,
    required this.startMs,
    required this.strip,
  });

  final DateTime day;
  final String preview;
  final VideoPlayerController controller;
  final int startMs;
  final List<String> strip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reel = context.reel;
    return Scaffold(
      appBar: AppBar(
        leading: const IconButton(onPressed: null, icon: Icon(Icons.arrow_back)),
        title: Text(
          formatDayShortYear(day, Localizations.localeOf(context)),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        actions: [
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.refresh, size: 18),
            label: Text(l10n.replace),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AspectRatio(
                      aspectRatio: 9 / 16,
                      child: Image.file(File(preview), fit: BoxFit.cover),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.addMomentDurationLabel,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final ms in ClipDurations.optionsMs)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(l10n.addMomentDurationSeconds(
                              ClipDurations.label(ms))),
                          selected: ms == ClipDurations.defaultMs,
                          selectedColor: reel.accent.withValues(alpha: 0.22),
                          side: BorderSide(
                            color: ms == ClipDurations.defaultMs
                                ? reel.accent
                                : reel.border,
                          ),
                          showCheckmark: false,
                          onSelected: (_) {},
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              MicroScrubber(
                controller: controller,
                startMs: startMs,
                onStartMs: (_) {},
                includeVideo: false,
                windowMs: ClipDurations.defaultMs,
                loadFrames: () async => strip,
              ),
              const SizedBox(height: 10),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () {},
                child: Text(l10n.addMomentSaveSingle),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// FilmPlayerPage chrome while playing; a still frame replaces the texture.
class _PlayerHarness extends StatelessWidget {
  const _PlayerHarness({required this.title, required this.frame});

  final String title;
  final String frame;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                const IconButton(
                  onPressed: null,
                  icon: Icon(Icons.close, color: Colors.white),
                ),
                Expanded(
                  child: Text(title, style: TextStyle(color: context.reel.accent)),
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 9 / 16,
                  child: Image.file(File(frame), fit: BoxFit.cover),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
