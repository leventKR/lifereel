import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart';
import 'package:lifereel/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

const reminderEnabledKey = 'reminder_enabled';
const reminderMinutesKey = 'reminder_minutes';
const reminderPromptSeenKey = 'reminder_prompt_seen';

/// 8 PM: after work and dinner, while the day is still fresh.
const defaultReminderMinutes = 20 * 60;

class ReminderSettings {
  const ReminderSettings({
    this.enabled = false,
    this.minutes = defaultReminderMinutes,
  });

  final bool enabled;

  /// Minutes after local midnight.
  final int minutes;

  TimeOfDay get time => TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
}

class ReminderController extends StateNotifier<ReminderSettings> {
  ReminderController() : super(const ReminderSettings()) {
    _load();
  }

  bool _disposed = false;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (_disposed) return;
    state = ReminderSettings(
      enabled: prefs.getBool(reminderEnabledKey) ?? false,
      minutes: prefs.getInt(reminderMinutesKey) ?? defaultReminderMinutes,
    );
  }

  /// Turns the reminder on after asking for notification permission.
  /// Returns false (and stays off) when permission is denied.
  Future<bool> enable({int? minutes}) async {
    final granted = await DailyReminder.instance.requestPermission();
    if (!granted) return false;
    state = ReminderSettings(enabled: true, minutes: minutes ?? state.minutes);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(reminderEnabledKey, true);
    await prefs.setInt(reminderMinutesKey, state.minutes);
    return true;
  }

  Future<void> disable() async {
    state = ReminderSettings(enabled: false, minutes: state.minutes);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(reminderEnabledKey, false);
    await DailyReminder.instance.cancelAll();
  }

  Future<void> setTime(TimeOfDay time) async {
    state = ReminderSettings(
      enabled: state.enabled,
      minutes: time.hour * 60 + time.minute,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(reminderMinutesKey, state.minutes);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

final reminderProvider =
    StateNotifierProvider<ReminderController, ReminderSettings>(
  (ref) => ReminderController(),
);

Future<bool> isReminderPromptSeen() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(reminderPromptSeenKey) ?? false;
}

Future<void> markReminderPromptSeen() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(reminderPromptSeenKey, true);
}

/// Local daily reminder. Instead of one repeating alarm, the next
/// [_daysAhead] days are scheduled one by one, so today's reminder can be
/// skipped once a moment is saved. The app refreshes the schedule whenever
/// the calendar changes.
class DailyReminder {
  DailyReminder._();

  static final instance = DailyReminder._();

  static const _baseId = 7100;
  static const _daysAhead = 7;
  static const _channelId = 'daily_reminder';

  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _init;

  Future<void> _ensureInit() => _init ??= _doInit();

  Future<void> _doInit() async {
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Unknown zone id: fall back to UTC offsets via tz.local default.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  Future<bool> requestPermission() async {
    try {
      await _ensureInit();
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        return await android?.requestNotificationsPermission() ?? false;
      }
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      return await ios?.requestPermissions(
            alert: true,
            badge: false,
            sound: true,
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<void> cancelAll() async {
    try {
      await _ensureInit();
      for (var i = 0; i < _daysAhead; i++) {
        await _plugin.cancel(id: _baseId + i);
      }
    } catch (_) {}
  }

  /// Re-plans the next week of reminders. Today is skipped when a moment
  /// already exists for today or the reminder time has passed.
  Future<void> reschedule({
    required ReminderSettings settings,
    required bool hasMomentToday,
    required AppLocalizations l10n,
  }) async {
    await cancelAll();
    if (!settings.enabled) return;
    try {
      await _ensureInit();
      final now = tz.TZDateTime.now(tz.local);
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          l10n.settingsReminder,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: const DarwinNotificationDetails(),
      );
      for (var i = 0; i < _daysAhead; i++) {
        final at = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day + i,
          settings.minutes ~/ 60,
          settings.minutes % 60,
        );
        if (i == 0 && (hasMomentToday || !at.isAfter(now))) continue;
        final month = DateFormat.MMMM(l10n.localeName).format(at);
        await _plugin.zonedSchedule(
          id: _baseId + i,
          scheduledDate: at,
          notificationDetails: details,
          // Inexact is fine for a daily nudge and needs no exact-alarm
          // permission.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: l10n.reminderNotificationTitle,
          body: l10n.reminderNotificationBody(month),
        );
      }
    } catch (e) {
      debugPrint('DailyReminder.reschedule failed: $e');
    }
  }
}
