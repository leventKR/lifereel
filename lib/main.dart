import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifereel/l10n/app_localizations.dart';
import 'package:lifereel/src/providers.dart';
import 'package:lifereel/src/services/analytics.dart';
import 'package:lifereel/src/services/app_settings.dart';
import 'package:lifereel/src/services/onboarding_prefs.dart';
import 'package:lifereel/src/services/orientation_policy.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/calendar_page.dart';
import 'package:lifereel/src/ui/onboarding_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // ~180px thumbs decode to ~150–230 KB; 60 MB holds a full year of cells.
  PaintingBinding.instance.imageCache
    ..maximumSize = 600
    ..maximumSizeBytes = 60 << 20;
  OrientationPolicy.applyInitial();
  // Not awaited: Firebase must never hold back the first frame.
  Analytics.start();
  runApp(const ProviderScope(child: LifeReelApp()));
}

class LifeReelApp extends ConsumerWidget {
  const LifeReelApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    ref.listen(appSettingsProvider.select((s) => s.locale), (_, locale) {
      ref.read(plusProvider.notifier).applyLocale(locale);
    });
    return MaterialApp(
      title: 'LifeReel',
      debugShowCheckedModeBanner: false,
      theme: buildLifeReelTheme(LifeReelPalette.light),
      darkTheme: buildLifeReelTheme(LifeReelPalette.dark),
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // Pages without an app bar get status bar icons that match the theme.
      builder: (context, child) {
        // Re-checked when the display changes size (fold/unfold, resize).
        OrientationPolicy.update(MediaQuery.sizeOf(context));
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: lifeReelOverlayStyle(Theme.of(context).brightness),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const _LaunchGate(),
    );
  }
}

class _LaunchGate extends StatefulWidget {
  const _LaunchGate();

  @override
  State<_LaunchGate> createState() => _LaunchGateState();
}

class _LaunchGateState extends State<_LaunchGate> {
  late final Future<bool> _seen = isOnboardingSeen();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _seen,
      builder: (context, snap) {
        if (!snap.hasData) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        return snap.data! ? const CalendarPage() : const OnboardingPage();
      },
    );
  }
}
