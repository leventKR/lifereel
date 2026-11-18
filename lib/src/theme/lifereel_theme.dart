import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LifeReelPalette extends ThemeExtension<LifeReelPalette> {
  const LifeReelPalette({
    required this.brightness,
    required this.bg,
    required this.surface,
    required this.border,
    required this.text,
    required this.muted,
    required this.accent,
    required this.emptyCell,
    required this.emptyDay,
    required this.scrimTop,
    required this.scrimBottom,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onAccent,
  });

  final Brightness brightness;
  final Color bg;
  final Color surface;
  final Color border;
  final Color text;
  final Color muted;
  final Color accent;
  final Color emptyCell;
  final Color emptyDay;
  final Color scrimTop;
  final Color scrimBottom;
  final Color success;
  final Color warning;
  final Color danger;
  final Color onAccent;

  static const dark = LifeReelPalette(
    brightness: Brightness.dark,
    bg: Color(0xFF0A0C10),
    surface: Color(0xFF12151C),
    border: Color(0xFF1E2430),
    text: Color(0xFFF2EDE4),
    muted: Color(0xFF8B8790),
    accent: Color(0xFFE8D5A3),
    emptyCell: Color(0xFF161920),
    emptyDay: Color(0xFF1E2533),
    scrimTop: Color(0xFF141820),
    scrimBottom: Color(0xFF07080B),
    success: Color(0xFF5FBF7A),
    warning: Color(0xFFF2A93B),
    danger: Color(0xFFEB5757),
    onAccent: Color(0xFF000000),
  );

  static const light = LifeReelPalette(
    brightness: Brightness.light,
    bg: Color(0xFFF6F3EE),
    surface: Color(0xFFFFFCF8),
    border: Color(0xFFE4DDD2),
    text: Color(0xFF1C1915),
    muted: Color(0xFF7A756C),
    accent: Color(0xFF6F5A32),
    emptyCell: Color(0xFFECE7DF),
    emptyDay: Color(0xFFE7E1D6),
    scrimTop: Color(0xFFF3EFE6),
    scrimBottom: Color(0xFFE6DFD4),
    success: Color(0xFF2E7D4F),
    warning: Color(0xFFB36B00),
    danger: Color(0xFFC62F2F),
    onAccent: Color(0xFFF6F3EE),
  );

  @override
  LifeReelPalette copyWith({
    Brightness? brightness,
    Color? bg,
    Color? surface,
    Color? border,
    Color? text,
    Color? muted,
    Color? accent,
    Color? emptyCell,
    Color? emptyDay,
    Color? scrimTop,
    Color? scrimBottom,
    Color? success,
    Color? warning,
    Color? danger,
    Color? onAccent,
  }) {
    return LifeReelPalette(
      brightness: brightness ?? this.brightness,
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      emptyCell: emptyCell ?? this.emptyCell,
      emptyDay: emptyDay ?? this.emptyDay,
      scrimTop: scrimTop ?? this.scrimTop,
      scrimBottom: scrimBottom ?? this.scrimBottom,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      onAccent: onAccent ?? this.onAccent,
    );
  }

  @override
  LifeReelPalette lerp(ThemeExtension<LifeReelPalette>? other, double t) {
    if (other is! LifeReelPalette) return this;
    return LifeReelPalette(
      brightness: t < 0.5 ? brightness : other.brightness,
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      border: Color.lerp(border, other.border, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      emptyCell: Color.lerp(emptyCell, other.emptyCell, t)!,
      emptyDay: Color.lerp(emptyDay, other.emptyDay, t)!,
      scrimTop: Color.lerp(scrimTop, other.scrimTop, t)!,
      scrimBottom: Color.lerp(scrimBottom, other.scrimBottom, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LifeReelPalette &&
          runtimeType == other.runtimeType &&
          brightness == other.brightness &&
          bg == other.bg &&
          surface == other.surface &&
          border == other.border &&
          text == other.text &&
          muted == other.muted &&
          accent == other.accent &&
          emptyCell == other.emptyCell &&
          emptyDay == other.emptyDay &&
          scrimTop == other.scrimTop &&
          scrimBottom == other.scrimBottom &&
          success == other.success &&
          warning == other.warning &&
          danger == other.danger &&
          onAccent == other.onAccent;

  @override
  int get hashCode => Object.hash(
        brightness,
        bg,
        surface,
        border,
        text,
        muted,
        accent,
        emptyCell,
        emptyDay,
        scrimTop,
        scrimBottom,
        success,
        warning,
        danger,
        onAccent,
      );
}

extension LifeReelContext on BuildContext {
  LifeReelPalette get reel =>
      Theme.of(this).extension<LifeReelPalette>() ?? LifeReelPalette.dark;
}

/// Kanal renginin metin/ikon olarak okunabilir varyantı.
/// Açık temada pastel renkler koyulaştırılır; koyu temada açık kalır.
Color channelInk(BuildContext context, Color color) {
  if (context.reel.brightness == Brightness.dark) return color;
  final hsl = HSLColor.fromColor(color);
  if (hsl.lightness <= 0.38) return color;
  return hsl.withLightness(0.38).withSaturation(hsl.saturation.clamp(0.0, 0.85)).toColor();
}

/// Kanal rengi dolgusu üzerinde okunabilir metin rengi (siyah/beyaz).
Color onChannel(Color color) {
  return ThemeData.estimateBrightnessForColor(color) == Brightness.light
      ? const Color(0xFF111111)
      : Colors.white;
}

class LifeReelColors {
  static const channelPalette = <int>[
    0xFFE8D5A3,
    0xFF7EB6D9,
    0xFFE07A5F,
    0xFF81B29A,
    0xFFC9A0DC,
    0xFFF2CC8F,
  ];
}

ThemeData buildLifeReelTheme([LifeReelPalette palette = LifeReelPalette.dark]) {
  final onPrimary = palette.onAccent;
  final scheme = palette.brightness == Brightness.dark
      ? ColorScheme.dark(
          primary: palette.accent,
          onPrimary: onPrimary,
          surface: palette.surface,
          onSurface: palette.text,
        )
      : ColorScheme.light(
          primary: palette.accent,
          onPrimary: onPrimary,
          surface: palette.surface,
          onSurface: palette.text,
        );
  return ThemeData(
    brightness: palette.brightness,
    useMaterial3: true,
    scaffoldBackgroundColor: palette.bg,
    colorScheme: scheme,
    extensions: [palette],
    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'CormorantGaramond',
        fontSize: 57,
        fontWeight: FontWeight.w600,
        color: palette.text,
      ),
      displayMedium: TextStyle(
        fontFamily: 'CormorantGaramond',
        fontSize: 45,
        fontWeight: FontWeight.w600,
        color: palette.text,
      ),
      headlineLarge: TextStyle(
        fontFamily: 'CormorantGaramond',
        fontSize: 36,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        color: palette.text,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'CormorantGaramond',
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: palette.text,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'CormorantGaramond',
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: palette.text,
      ),
      titleLarge: TextStyle(
        fontFamily: 'CormorantGaramond',
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: palette.text,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Figtree',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: palette.text,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Figtree',
        fontSize: 16,
        color: palette.text,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Figtree',
        fontSize: 14,
        color: palette.text,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Figtree',
        fontSize: 12,
        color: palette.muted,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Figtree',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: palette.text,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      foregroundColor: palette.text,
      iconTheme: IconThemeData(color: palette.text),
      // A transparent app bar would otherwise guess light icons, which
      // disappear on the cream light theme.
      systemOverlayStyle: lifeReelOverlayStyle(palette.brightness),
    ),
  );
}

/// Status/navigation bar icons that stay readable on the app background.
SystemUiOverlayStyle lifeReelOverlayStyle(Brightness brightness) =>
    (brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark)
        .copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    );
