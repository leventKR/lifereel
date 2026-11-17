import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifereel/l10n/app_localizations.dart';
import 'package:lifereel/src/providers.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';
import 'package:lifereel/src/ui/span_film_page.dart';
import 'package:lifereel/src/ui/tr_dates.dart';

class ShortFilmPage extends StatelessWidget {
  const ShortFilmPage({super.key, required this.channelId});

  final int channelId;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final l10n = context.l10n;
    return SpanFilmPage(
      channelId: channelId,
      spanId: 'short',
      title: l10n.shortFilmTitle,
      fileName: 'c${channelId}_tiktok.mp4',
      variableDuration: false,
      plusRequired: true,
      plusReason: l10n.plusReasonShortFilm,
      load: (ref) => _loadShort(ref, channelId, locale),
    );
  }
}

Future<SpanSource> _loadShort(WidgetRef ref, int channelId, Locale locale) async {
  final l10n = lookupAppLocalizations(locale);
  final map = await ref.read(databaseProvider).momentsForChannel(channelId);
  final moments = map.values.toList()
    ..sort((a, b) => a.dayId.compareTo(b.dayId));
  final body = moments.isEmpty
      ? l10n.shortFilmEmptyBody
      : l10n.shortFilmBody;
  return SpanSource(
    clipPaths: moments.map((m) => m.clipPath).toList(),
    labels: moments.map((m) => formatDayIdShort(m.dayId, locale)).toList(),
    body: body,
    maxClips: 30,
    posterPath: moments.isEmpty ? null : moments.last.thumbPath,
  );
}
