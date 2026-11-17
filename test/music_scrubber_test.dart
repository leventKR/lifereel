import 'package:flutter_test/flutter_test.dart';
import 'package:lifereel/src/ui/music_scrubber.dart';

void main() {
  group('musicFadeOutMs', () {
    test('uses 2.5s for films 10s and longer', () {
      expect(musicFadeOutMs(10_000), 2500);
      expect(musicFadeOutMs(22_000), 2500);
      expect(musicFadeOutMs(30_000), 2500);
    });

    test('caps at 25% for short films', () {
      expect(musicFadeOutMs(4000), 1000);
      expect(musicFadeOutMs(3000), 750);
      expect(musicFadeOutMs(2000), 500);
    });

    test('never exceeds window', () {
      expect(musicFadeOutMs(1), 1);
      expect(musicFadeOutMs(100), 25);
    });
  });
}
