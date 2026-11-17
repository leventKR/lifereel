import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum CalendarLayout { month, year }

enum ChannelDisplayMode { name, avatar }

class AppSettings {
  const AppSettings({
    this.layout = CalendarLayout.year,
    this.themeMode = ThemeMode.dark,
    this.channelDisplayMode = ChannelDisplayMode.name,
    this.locale = const Locale('en'),
  });

  final CalendarLayout layout;
  final ThemeMode themeMode;
  final ChannelDisplayMode channelDisplayMode;
  final Locale locale;

  AppSettings copyWith({
    CalendarLayout? layout,
    ThemeMode? themeMode,
    ChannelDisplayMode? channelDisplayMode,
    Locale? locale,
  }) {
    return AppSettings(
      layout: layout ?? this.layout,
      themeMode: themeMode ?? this.themeMode,
      channelDisplayMode: channelDisplayMode ?? this.channelDisplayMode,
      locale: locale ?? this.locale,
    );
  }
}

const calendarLayoutKey = 'calendar_layout';
const themeModeKey = 'theme_mode';
const channelDisplayModeKey = 'channel_display_mode';
const localeKey = 'app_locale';

Locale _localeFromPrefs(String? code) {
  if (code == 'tr') return const Locale('tr');
  return const Locale('en');
}

class AppSettingsController extends StateNotifier<AppSettings> {
  AppSettingsController() : super(const AppSettings()) {
    _load();
  }

  bool _disposed = false;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (_disposed) return;
    state = AppSettings(
      layout: prefs.getString(calendarLayoutKey) == 'month'
          ? CalendarLayout.month
          : CalendarLayout.year,
      themeMode: prefs.getString(themeModeKey) == 'light'
          ? ThemeMode.light
          : ThemeMode.dark,
      channelDisplayMode:
          prefs.getString(channelDisplayModeKey) == 'avatar'
              ? ChannelDisplayMode.avatar
              : ChannelDisplayMode.name,
      locale: _localeFromPrefs(prefs.getString(localeKey)),
    );
  }

  Future<void> setLayout(CalendarLayout layout) async {
    state = state.copyWith(layout: layout);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      calendarLayoutKey,
      layout == CalendarLayout.month ? 'month' : 'year',
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      themeModeKey,
      mode == ThemeMode.light ? 'light' : 'dark',
    );
  }

  Future<void> setChannelDisplayMode(ChannelDisplayMode mode) async {
    state = state.copyWith(channelDisplayMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      channelDisplayModeKey,
      mode == ChannelDisplayMode.avatar ? 'avatar' : 'name',
    );
  }

  Future<void> setLocale(Locale locale) async {
    final code = locale.languageCode == 'tr' ? 'tr' : 'en';
    state = state.copyWith(locale: Locale(code));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(localeKey, code);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

final appSettingsProvider =
    StateNotifierProvider<AppSettingsController, AppSettings>(
  (ref) => AppSettingsController(),
);
