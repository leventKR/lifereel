import 'package:flutter/material.dart';
import 'package:lifereel/src/data/app_database.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';
import 'package:lifereel/src/ui/month_grid.dart';
import 'package:lifereel/src/ui/thumb_cache.dart';
import 'package:lifereel/src/ui/tr_dates.dart';

/// Height reserved for a month heading at the default text scale.
const double kMonthHeaderExtent = 84;

/// Height of the grid portion of [month], for the given content [width].
///
/// Mirrors the layout math in [MonthGrid] exactly so the lazy year list can
/// give every month a precise scroll extent.
double monthGridExtent(double width, DateTime month) {
  final slot = (width - 32) / 7;
  final rowHeight = ((slot - 6) / 0.64).clamp(48.0, 96.0);
  final first = DateTime(month.year, month.month, 1);
  final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
  final leading = (first.weekday + 6) % 7;
  final rows = (leading + daysInMonth + 6) ~/ 7;
  return 32 + rows * (rowHeight + 6);
}

/// Total height of one month section (heading + grid).
double monthExtent(
  double width,
  DateTime month, {
  double headerExtent = kMonthHeaderExtent,
}) {
  return headerExtent + monthGridExtent(width, month);
}

/// Cumulative scroll offsets for [months] at the given content [width].
List<double> monthOffsets(
  List<DateTime> months,
  double width, {
  double headerExtent = kMonthHeaderExtent,
}) {
  final offsets = <double>[];
  var offset = 0.0;
  for (final month in months) {
    offsets.add(offset);
    offset += monthExtent(width, month, headerExtent: headerExtent);
  }
  return offsets;
}

/// Index of the month section that owns [offset].
int monthIndexForOffset(List<double> offsets, double offset) {
  if (offsets.isEmpty) return 0;
  var low = 0;
  var high = offsets.length - 1;
  while (low < high) {
    final mid = (low + high + 1) >> 1;
    if (offsets[mid] <= offset + 0.5) {
      low = mid;
    } else {
      high = mid - 1;
    }
  }
  return low;
}

/// Lazily builds one section per month. Month headings scroll with their grid.
class YearMonthList extends StatefulWidget {
  const YearMonthList({
    super.key,
    required this.months,
    required this.initialIndex,
    required this.channelId,
    required this.momentsByDay,
    required this.channelColor,
    required this.busyDayIds,
    required this.onDayTap,
    required this.onFilmSelected,
    this.onMonthVisible,
    this.jumpToken = 0,
  });

  final List<DateTime> months;
  final int initialIndex;
  final int channelId;
  final Map<String, DayMoment> momentsByDay;
  final Color channelColor;
  final Set<String> busyDayIds;
  final ValueChanged<DateTime> onDayTap;
  final void Function(DateTime month, String which) onFilmSelected;
  final ValueChanged<int>? onMonthVisible;

  /// Bumped by the parent to force a jump back to [initialIndex] (e.g. on resume).
  final int jumpToken;

  @override
  State<YearMonthList> createState() => _YearMonthListState();
}

class _YearMonthListState extends State<YearMonthList> {
  final ScrollController _controller = ScrollController();
  final Set<int> _prefetched = {};
  double? _width;
  double _headerExtent = kMonthHeaderExtent;
  int? _pendingJumpIndex;
  int _jumpTries = 0;
  int _visibleIndex = 0;
  bool _didInitialPrefetch = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(YearMonthList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.jumpToken != widget.jumpToken) {
      _prefetched.clear();
      _requestJump(widget.initialIndex);
      return;
    }
    if (oldWidget.momentsByDay != widget.momentsByDay) {
      _prefetched.clear();
      _prefetchAround(_visibleIndex);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients || _width == null) return;
    final offsets = monthOffsets(
      widget.months,
      _width!,
      headerExtent: _headerExtent,
    );
    // Pick the month under the upper third of the viewport so the previous
    // month does not linger as "visible" while the next heading is incoming.
    final probe =
        _controller.offset + _controller.position.viewportDimension / 3;
    final index = monthIndexForOffset(offsets, probe);
    if (index == _visibleIndex) return;
    _visibleIndex = index;
    widget.onMonthVisible?.call(index);
    _prefetchAround(index);
  }

  void _prefetchAround(int index) {
    final width = _width;
    if (width == null || !mounted) return;
    final cellWidth = monthCellWidth(width);
    for (final i in [index - 1, index, index + 1]) {
      if (i < 0 || i >= widget.months.length) continue;
      if (!_prefetched.add(i)) continue;
      precacheMonthThumbs(
        context,
        widget.months[i],
        widget.momentsByDay,
        cellWidth: cellWidth,
      );
    }
  }

  void _syncWidth(double width, double headerExtent) {
    _headerExtent = headerExtent;
    if (_width == width) return;
    final oldWidth = _width;
    final oldOffset = _controller.hasClients ? _controller.offset : null;
    _width = width;
    if (oldWidth == null || oldOffset == null) {
      _requestJump(widget.initialIndex);
      return;
    }
    final oldOffsets = monthOffsets(
      widget.months,
      oldWidth,
      headerExtent: headerExtent,
    );
    _requestJump(monthIndexForOffset(oldOffsets, oldOffset));
  }

  void _requestJump(int index) {
    _pendingJumpIndex = index;
    _jumpTries = 0;
    _scheduleJump();
  }

  void _scheduleJump() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final index = _pendingJumpIndex;
      final width = _width;
      if (index == null) return;
      if (!_controller.hasClients || width == null) {
        if (_jumpTries < 12) {
          _jumpTries++;
          _scheduleJump();
          WidgetsBinding.instance.scheduleFrame();
        } else {
          _pendingJumpIndex = null;
        }
        return;
      }
      final offsets = monthOffsets(
        widget.months,
        width,
        headerExtent: _headerExtent,
      );
      final target = offsets[index.clamp(0, offsets.length - 1)];
      final position = _controller.position;
      _pendingJumpIndex = null;
      _controller.jumpTo(target.clamp(0.0, position.maxScrollExtent));
      _onScroll();
      if (!_didInitialPrefetch) {
        _didInitialPrefetch = true;
        _prefetchAround(index.clamp(0, widget.months.length - 1));
      }
    });
  }

  double _scaledHeaderExtent(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1.0);
    final extra = ((scale - 1).clamp(0.0, 1.5)) * 16;
    return kMonthHeaderExtent + extra;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.months.isEmpty) return const SizedBox.shrink();
    final headerExtent = _scaledHeaderExtent(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth.isFinite ? constraints.maxWidth : 360.0;
        _syncWidth(width, headerExtent);

        return ListView.builder(
          controller: _controller,
          itemCount: widget.months.length,
          itemExtentBuilder: (index, dimensions) => monthExtent(
            width,
            widget.months[index],
            headerExtent: headerExtent,
          ),
          itemBuilder: (context, index) {
            final month = widget.months[index];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: headerExtent,
                  child: ColoredBox(
                    color: context.reel.bg,
                    child: MonthHeading(
                      month: month,
                      color: widget.channelColor,
                      onSelected: (which) =>
                          widget.onFilmSelected(month, which),
                    ),
                  ),
                ),
                MonthGrid(
                  month: month,
                  channelId: widget.channelId,
                  momentsByDay: widget.momentsByDay,
                  channelColor: widget.channelColor,
                  busyDayIds: widget.busyDayIds,
                  onDayTap: widget.onDayTap,
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class MonthHeading extends StatelessWidget {
  const MonthHeading({
    super.key,
    required this.month,
    required this.color,
    required this.onSelected,
  });

  final DateTime month;
  final Color color;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final inkColor = channelInk(context, color);
    final monthName = monthsFor(locale)[month.month - 1];
    final now = DateTime.now();
    final isCurrentMonth =
        month.year == now.year && month.month == now.month;

    return Container(
      constraints: const BoxConstraints(minHeight: kMonthHeaderExtent),
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (isCurrentMonth) ...[
                Container(
                  width: 7,
                  height: 7,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        monthName,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: context.reel.accent,
                              fontWeight: FontWeight.w700,
                              height: 1.1,
                            ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${month.year}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: context.reel.muted,
                            fontWeight: FontWeight.w500,
                            height: 1.1,
                          ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: onSelected,
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'month',
                    child: Text(
                      l10n.calendarMonthFilmMenuItem(
                        formatMonth(month, locale),
                      ),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'year',
                    child: Text(l10n.calendarYearFilmMenuItem(month.year)),
                  ),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: context.reel.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: context.reel.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.movie_creation_outlined,
                          color: inkColor, size: 15),
                      const SizedBox(width: 5),
                      Text(
                        l10n.films,
                        style: TextStyle(
                          color: inkColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                      Icon(Icons.arrow_drop_down, color: inkColor, size: 18),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final w in weekdaysFor(locale))
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Center(
                      child: Text(
                        w,
                        style: TextStyle(
                          fontSize: 12,
                          color: context.reel.muted,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Divider(
            height: 1,
            thickness: 1,
            color: context.reel.border.withValues(alpha: 0.55),
          ),
        ],
      ),
    );
  }
}
