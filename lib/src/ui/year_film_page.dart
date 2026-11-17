import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifereel/l10n/app_localizations.dart';
import 'package:lifereel/src/providers.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';
import 'package:lifereel/src/ui/span_film_page.dart';
import 'package:lifereel/src/ui/tr_dates.dart';

class YearFilmPage extends StatefulWidget {
  const YearFilmPage({
    super.key,
    required this.channelId,
    required this.year,
  });

  final int channelId;
  final int year;

  @override
  State<YearFilmPage> createState() => _YearFilmPageState();
}

class _YearFilmPageState extends State<YearFilmPage> {
  late int _currentYear;

  @override
  void initState() {
    super.initState();
    _currentYear = widget.year;
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final l10n = context.l10n;
    return KeyedSubtree(
      key: ValueKey(_currentYear),
      child: SpanFilmPage(
        channelId: widget.channelId,
        spanId: 'y$_currentYear',
        title: l10n.yearFilmTitle(_currentYear),
        fileName: 'c${widget.channelId}_y$_currentYear.mp4',
        variableDuration: true,
        plusRequired: true,
        plusReason: l10n.plusReasonYearlyFilm,
        onPreviousYear: () => setState(() => _currentYear--),
        onNextYear: () => setState(() => _currentYear++),
        load: (ref) => _loadYear(ref, widget.channelId, _currentYear, locale),
        onSuccess: (ref, path) {
          return ref.read(databaseProvider).saveYearRender(
                channelId: widget.channelId,
                year: _currentYear,
                outputPath: path,
              );
        },
      ),
    );
  }
}

Future<SpanSource> _loadYear(
  WidgetRef ref,
  int channelId,
  int year,
  Locale locale,
) async {
  final l10n = lookupAppLocalizations(locale);
  final monthLabels = monthsShortFor(locale);
  final db = ref.read(databaseProvider);
  final caches = await db.cachesInYear(channelId, year);
  final byMonth = {for (final row in caches) row.yearMonth: row};
  final paths = <String>[];
  final labels = <String>[];
  final missing = <String>[];
  String? poster;

  for (var month = 1; month <= 12; month++) {
    final key = '$year-${month.toString().padLeft(2, '0')}';
    final row = byMonth[key];
    final path = row?.outputPath;
    final ready = path != null && path.isNotEmpty && File(path).existsSync();
    if (ready) {
      paths.add(path);
      labels.add(monthLabels[month - 1]);
      if (poster == null) {
        final moments = await db.momentsInMonth(channelId: channelId, yearMonth: key);
        if (moments.isNotEmpty) {
          poster = moments.first.thumbPath;
        }
      }
    } else {
      missing.add(monthLabels[month - 1]);
    }
  }

  final body = paths.isEmpty
      ? l10n.yearFilmNoReadyMonthsBody(year)
      : missing.isEmpty
          ? l10n.yearFilmAllMonthsReady
          : l10n.yearFilmSomeMonthsReady(paths.length, missing.join(', '));

  return SpanSource(
    clipPaths: paths,
    labels: labels,
    missingLabels: missing,
    body: body,
    posterPath: poster,
  );
}
