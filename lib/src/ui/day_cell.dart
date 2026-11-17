import 'package:flutter/material.dart';
import 'package:lifereel/src/data/app_database.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';
import 'package:lifereel/src/ui/moment_page.dart';
import 'package:lifereel/src/ui/thumb_cache.dart';
import 'package:lifereel/src/ui/tr_dates.dart';

class DayCell extends StatefulWidget {
  const DayCell({
    super.key,
    required this.day,
    required this.moment,
    required this.channelId,
    required this.channelColor,
    this.onTap,
    this.busy = false,
    this.isToday = false,
    this.isFuture = false,
  });

  final DateTime day;
  final DayMoment? moment;
  final int channelId;
  final Color channelColor;
  final VoidCallback? onTap;
  final bool busy;
  final bool isToday;
  final bool isFuture;

  @override
  State<DayCell> createState() => _DayCellState();
}

class _DayCellState extends State<DayCell> {
  bool _filling = false;

  @override
  void didUpdateWidget(DayCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.moment == null && widget.moment != null) {
      setState(() => _filling = true);
    }
  }

  String get _dayId =>
      '${widget.day.year.toString().padLeft(4, '0')}-'
      '${widget.day.month.toString().padLeft(2, '0')}-'
      '${widget.day.day.toString().padLeft(2, '0')}';

  String get _label {
    final l10n = context.l10n;
    final name = formatDayMedium(widget.day, Localizations.localeOf(context));
    if (widget.isFuture) return l10n.dayCellSemanticsFuture(name);
    if (widget.moment != null) return l10n.dayCellSemanticsSaved(name);
    if (widget.isToday) return l10n.dayCellSemanticsTodayEmpty(name);
    return l10n.dayCellSemanticsEmpty(name);
  }

  void _handleTap() {
    if (widget.isFuture) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.dayCellFutureBlocked),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final moment = widget.moment;
    final filled = moment != null;
    final thumb = moment?.thumbPath;
    final hasThumb = thumb != null && thumb.isNotEmpty;

    Widget picture = hasThumb
        ? LayoutBuilder(
            builder: (context, constraints) {
              final dpr = MediaQuery.devicePixelRatioOf(context);
              final width = constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : 60.0;
              return Image(
                image: thumbImageProvider(
                  thumb,
                  cellWidth: width,
                  dpr: dpr,
                ),
                fit: BoxFit.cover,
                filterQuality: FilterQuality.low,
                gaplessPlayback: true,
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                  if (wasSynchronouslyLoaded) return child;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      ColoredBox(color: context.reel.emptyCell),
                      AnimatedOpacity(
                        opacity: frame == null ? 0 : 1,
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                        child: child,
                      ),
                    ],
                  );
                },
                errorBuilder: (context, error, stackTrace) =>
                    ColoredBox(color: context.reel.emptyCell),
              );
            },
          )
        : filled
            ? ColoredBox(color: widget.channelColor.withValues(alpha: 0.25))
            : const ColoredBox(color: Colors.transparent);

    if (_filling && filled) {
      picture = TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
        onEnd: () {
          if (mounted) setState(() => _filling = false);
        },
        builder: (context, t, child) {
          return ClipRect(
            child: Align(
              alignment: Alignment.bottomCenter,
              heightFactor: t.clamp(0.001, 1),
              child: Opacity(opacity: t, child: child),
            ),
          );
        },
        child: picture,
      );
    }

    if (filled) {
      picture = Hero(
        tag: MomentPage.heroTag(widget.channelId, _dayId),
        child: Material(
          type: MaterialType.transparency,
          child: picture,
        ),
      );
    }

    final cell = DecoratedBox(
      decoration: BoxDecoration(
        color: filled
            ? context.reel.surface
            : widget.isFuture
                ? context.reel.emptyDay.withValues(alpha: 0.35)
                : context.reel.emptyDay,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: widget.isToday
              ? widget.channelColor
              : filled
                  ? widget.channelColor.withValues(alpha: 0.7)
                  : widget.channelColor.withValues(
                      alpha: widget.isFuture ? 0.15 : 0.35,
                    ),
          width: widget.isToday ? 1.5 : 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3.5),
        child: Stack(
          fit: StackFit.expand,
          children: [
            picture,
            // Kontrast gradyanı (Beyaz/açık fotoğraflarda rakamın net okunması için)
            if (filled)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 24,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.65),
                      ],
                    ),
                  ),
                ),
              ),
            // Boş geçmiş/bugün günlerinde hafif '+' dokunma ipucu
            if (!filled && !widget.isFuture)
              Center(
                child: Icon(
                  Icons.add,
                  size: 15,
                  color: widget.isToday
                      ? widget.channelColor.withValues(alpha: 0.9)
                      : context.reel.muted.withValues(alpha: 0.65),
                ),
              ),
            Positioned(
              left: 4,
              bottom: 3,
              child: Text(
                '${widget.day.day}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: filled
                      ? Colors.white
                      : widget.isFuture
                          ? context.reel.muted.withValues(alpha: 0.4)
                          : context.reel.text.withValues(alpha: 0.85),
                  shadows: filled
                      ? const [
                          Shadow(
                            blurRadius: 3,
                            color: Colors.black,
                            offset: Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
              ),
            ),
            if (widget.busy)
              const ColoredBox(
                color: Color(0x88000000),
                child: Center(
                  child: SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    return Semantics(
      button: !widget.isFuture,
      label: _label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: _handleTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: widget.isToday ? widget.channelColor : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(widget.isToday ? 2.0 : 0.0),
            child: cell,
          ),
        ),
      ),
    );
  }
}
