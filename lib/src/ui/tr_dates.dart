import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const trMonths = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

const trMonthsShort = [
  'Oca',
  'Şub',
  'Mar',
  'Nis',
  'May',
  'Haz',
  'Tem',
  'Ağu',
  'Eyl',
  'Eki',
  'Kas',
  'Ara',
];

const trWeekdays = ['Pt', 'Sa', 'Ça', 'Pe', 'Cu', 'Ct', 'Pz'];

const enMonths = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const enMonthsShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const enWeekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String _localeName(Locale locale) =>
    locale.languageCode == 'tr' ? 'tr' : 'en';

List<String> monthsFor(Locale locale) =>
    locale.languageCode == 'tr' ? trMonths : enMonths;

List<String> monthsShortFor(Locale locale) =>
    locale.languageCode == 'tr' ? trMonthsShort : enMonthsShort;

List<String> weekdaysFor(Locale locale) =>
    locale.languageCode == 'tr' ? trWeekdays : enWeekdays;

String formatMonth(DateTime date, [Locale locale = const Locale('en')]) {
  final months = monthsFor(locale);
  return '${months[date.month - 1]} ${date.year}';
}

String formatDay(DateTime date, [Locale locale = const Locale('en')]) {
  final months = monthsFor(locale);
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String formatDayMedium(DateTime date, [Locale locale = const Locale('en')]) {
  final months = monthsFor(locale);
  return '${date.day} ${months[date.month - 1]}';
}

String formatDayShort(DateTime date, [Locale locale = const Locale('en')]) {
  final months = monthsShortFor(locale);
  return '${date.day} ${months[date.month - 1]}';
}

/// "18 Nov 2026": fits narrow headers at large font sizes.
String formatDayShortYear(DateTime date, [Locale locale = const Locale('en')]) {
  final months = monthsShortFor(locale);
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

/// Locale-aware short month abbreviation via intl (e.g. for seed labels).
String formatMonthAbbrev(DateTime date, [Locale locale = const Locale('en')]) {
  return DateFormat('MMM', _localeName(locale)).format(date);
}

String formatTrMonth(DateTime date) => formatMonth(date, const Locale('tr'));

String formatTrDay(DateTime date) => formatDay(date, const Locale('tr'));

String formatTrDayMedium(DateTime date) =>
    formatDayMedium(date, const Locale('tr'));

String formatTrDayShort(DateTime date) =>
    formatDayShort(date, const Locale('tr'));

DateTime? parseDayId(String dayId) {
  final parts = dayId.split('-');
  if (parts.length != 3) return null;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) return null;
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  return DateTime(year, month, day);
}

String formatDayId(String dayId, [Locale locale = const Locale('en')]) {
  final date = parseDayId(dayId);
  if (date == null) return dayId;
  return formatDay(date, locale);
}

String formatDayIdShort(String dayId, [Locale locale = const Locale('en')]) {
  final date = parseDayId(dayId);
  if (date == null) return dayId;
  return formatDayShort(date, locale);
}

String formatTrDayId(String dayId) => formatDayId(dayId, const Locale('tr'));

String formatTrDayIdShort(String dayId) =>
    formatDayIdShort(dayId, const Locale('tr'));
