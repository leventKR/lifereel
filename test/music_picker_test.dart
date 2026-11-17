import 'package:flutter_test/flutter_test.dart';
import 'package:lifereel/src/ui/music_picker.dart';

void main() {
  group('music_picker beds & keys', () {
    test('contains English tracks and no legacy tracks', () {
      expect(
        musicBeds,
        containsAll(['none', 'memories', 'golden_hour', 'uplift']),
      );

      // Verify old tracks are removed
      expect(musicBeds.contains('amber'), isFalse);
      expect(musicBeds.contains('gece'), isFalse);
      expect(musicBeds.contains('nefes'), isFalse);
    });

    test('musicKeyFor resolves correctly for new tracks', () {
      expect(musicKeyFor(choice: 'memories'), 'bed:memories');
      expect(musicKeyFor(choice: 'golden_hour'), 'bed:golden_hour');
      expect(musicKeyFor(choice: 'uplift'), 'bed:uplift');
      expect(
        musicKeyFor(choice: 'file', pickedPath: '/path/to/my_song.mp3'),
        '/path/to/my_song.mp3',
      );
      expect(musicKeyFor(choice: 'none'), isNull);

      // Old keys should return null
      expect(musicKeyFor(choice: 'amber'), isNull);
    });
  });
}
