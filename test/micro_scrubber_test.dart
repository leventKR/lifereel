import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifereel/src/services/clip_durations.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/micro_scrubber.dart';
import 'package:video_player/video_player.dart';

import 'test_l10n.dart';

/// Initialised controller with a fixed duration; no platform player behind it.
class _FakeVideoController extends ValueNotifier<VideoPlayerValue>
    implements VideoPlayerController {
  _FakeVideoController(Duration duration)
    : super(VideoPlayerValue(duration: duration, isInitialized: true));

  @override
  Future<void> seekTo(Duration position) async {
    value = value.copyWith(position: position);
  }

  @override
  Future<void> play() async => value = value.copyWith(isPlaying: true);

  @override
  Future<void> pause() async => value = value.copyWith(isPlaying: false);

  @override
  Future<void> dispose() async => super.dispose();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _durationMs = 15300;
const _timelineWidth = 400.0;

/// Hosts a [MicroScrubber] the way the add-moment page does: the parent owns startMs.
class _Harness extends StatefulWidget {
  const _Harness({
    required this.controller,
    required this.initialStartMs,
    this.windowMs = 1000,
    this.width = _timelineWidth,
    this.textScale = 1.0,
  });

  final VideoPlayerController controller;
  final int initialStartMs;
  final int windowMs;
  final double width;
  final double textScale;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  late int startMs = widget.initialStartMs;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(textScaler: TextScaler.linear(widget.textScale)),
      child: Scaffold(
        body: Center(
          child: SizedBox(
            width: widget.width,
            child: MicroScrubber(
              controller: widget.controller,
              startMs: startMs,
              windowMs: widget.windowMs,
              includeVideo: false,
              onStartMs: (ms) => setState(() => startMs = ms),
            ),
          ),
        ),
      ),
    );
  }
}

Future<_HarnessState> _pump(
  WidgetTester tester, {
  int startMs = 5000,
  int windowMs = 1500,
  int durationMs = _durationMs,
  double width = _timelineWidth,
  double textScale = 1.0,
  Locale locale = const Locale('en'),
}) async {
  final controller = _FakeVideoController(Duration(milliseconds: durationMs));
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    l10nApp(
      theme: buildLifeReelTheme(),
      locale: locale,
      home: _Harness(
        controller: controller,
        initialStartMs: startMs,
        windowMs: windowMs,
        width: width,
        textScale: textScale,
      ),
    ),
  );
  return tester.state<_HarnessState>(find.byType(_Harness));
}

/// Global position of [ms] on the timeline (the 54 px strip under the labels).
Offset _timelinePoint(WidgetTester tester, int ms) {
  final strip = find
      .descendant(
        of: find.byType(MicroScrubber),
        matching: find.byType(GestureDetector),
      )
      .first;
  final rect = tester.getRect(strip);
  return Offset(rect.left + ms / _durationMs * rect.width, rect.center.dy);
}

double _pxToMs(double px) => px / _timelineWidth * _durationMs;

void main() {
  testWidgets('touching inside the window does not move it', (tester) async {
    final host = await _pump(tester, startMs: 5000, windowMs: 1500);
    // Middle of the selected window.
    final gesture = await tester.startGesture(_timelinePoint(tester, 5750));
    await tester.pump(const Duration(milliseconds: 150));
    expect(host.startMs, 5000);
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 100));
    expect(host.startMs, 5000);
  });

  testWidgets('dragging from inside the window follows the finger 1:1', (
    tester,
  ) async {
    final host = await _pump(tester, startMs: 5000, windowMs: 1500);
    final gesture = await tester.startGesture(_timelinePoint(tester, 5750));
    await tester.pump();
    // Many small moves, like a slow, precise thumb.
    for (var i = 0; i < 40; i++) {
      await gesture.moveBy(const Offset(1.3, 0));
      await tester.pump(const Duration(milliseconds: 8));
    }
    final expected = 5000 + _pxToMs(40 * 1.3);
    expect(host.startMs, closeTo(expected, 40));
    // And back again to where it started.
    for (var i = 0; i < 40; i++) {
      await gesture.moveBy(const Offset(-1.3, 0));
      await tester.pump(const Duration(milliseconds: 8));
    }
    expect(host.startMs, closeTo(5000, 40));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('tapping outside the window centres it on the tap', (
    tester,
  ) async {
    final host = await _pump(tester, startMs: 1000, windowMs: 1500);
    await tester.tapAt(_timelinePoint(tester, 10000));
    await tester.pump(const Duration(milliseconds: 100));
    expect(host.startMs, closeTo(10000 - 750, 40));
  });

  testWidgets('no selected-section sentence above the timeline', (
    tester,
  ) async {
    await _pump(tester, startMs: 10500, windowMs: 1500);
    expect(find.textContaining('Selected Section:'), findsNothing);
    expect(find.textContaining('15.3s'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
  });

  // Small phones (320-360 dp) with large text, in every app language and clip
  // length: nothing above or below the timeline may overflow.
  group('fits', () {
    for (final locale in const [Locale('en'), Locale('tr')]) {
      for (final width in const [296.0, 336.0]) {
        for (final textScale in const [1.0, 1.3]) {
          testWidgets(
            '${locale.languageCode} · ${width.toInt()} px · text x$textScale',
            (tester) async {
              for (final windowMs in ClipDurations.optionsMs) {
                await _pump(
                  tester,
                  startMs: 10500,
                  windowMs: windowMs,
                  width: width,
                  textScale: textScale,
                  locale: locale,
                );
                expect(
                  tester.takeException(),
                  isNull,
                  reason: 'overflow at ${ClipDurations.label(windowMs)} s',
                );
              }
              // Video shorter than the clip: the explanation must wrap, not overflow.
              await _pump(
                tester,
                startMs: 0,
                windowMs: 2500,
                durationMs: 800,
                width: width,
                textScale: textScale,
                locale: locale,
              );
              expect(
                tester.takeException(),
                isNull,
                reason: 'too-short message',
              );
              await tester.pump(const Duration(milliseconds: 100));
            },
          );
        }
      }
    }
  });
}
