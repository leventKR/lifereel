import 'package:flutter/material.dart';
import 'package:lifereel/l10n/app_localizations.dart';

/// Wraps [child] in a MaterialApp with AppLocalizations (default: English).
Widget l10nApp({
  required Widget home,
  ThemeData? theme,
  Locale locale = const Locale('en'),
}) {
  return MaterialApp(
    theme: theme,
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: home,
  );
}
