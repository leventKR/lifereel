import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';

void main() {
  group('Theme Palette & channelInk Contrast Tests', () {
    testWidgets('channelInk darkens pastel colors in light theme for readability', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildLifeReelTheme(LifeReelPalette.light),
          home: Builder(
            builder: (context) {
              for (final colorInt in LifeReelColors.channelPalette) {
                final original = Color(colorInt);
                final ink = channelInk(context, original);
                final hsl = HSLColor.fromColor(ink);

                // In light mode, lightness should be <= 0.38 for dark ink contrast
                expect(
                  hsl.lightness,
                  lessThanOrEqualTo(0.381),
                  reason: 'Color 0x${colorInt.toRadixString(16)} should be readable on light background',
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      );
    });

    testWidgets('channelInk keeps original bright color in dark theme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildLifeReelTheme(LifeReelPalette.dark),
          home: Builder(
            builder: (context) {
              for (final colorInt in LifeReelColors.channelPalette) {
                final original = Color(colorInt);
                final ink = channelInk(context, original);
                expect(ink, equals(original));
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      );
    });

    test('onChannel returns high-contrast text color based on background luminance', () {
      // Light pastel colors -> dark text
      expect(onChannel(const Color(0xFFE8D5A3)), equals(const Color(0xFF111111)));
      expect(onChannel(const Color(0xFFF2CC8F)), equals(const Color(0xFF111111)));

      // Very dark color -> white text
      expect(onChannel(const Color(0xFF101010)), equals(Colors.white));
    });
  });
}
