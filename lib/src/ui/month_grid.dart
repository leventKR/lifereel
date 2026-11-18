import 'package:flutter/material.dart';
import 'package:lifereel/src/data/app_database.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/day_cell.dart';

class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.month,
    required this.channelId,
    required this.momentsByDay,
    required this.channelColor,
    this.onDayTap,
    this.busyDayIds = const {},
    this.availableHeight,
    this.revealToday = false,
  });

  final DateTime month;
  final int channelId;
  final Map<String, DayMoment> momentsByDay;
  final Color channelColor;
  final ValueChanged<DateTime>? onDayTap;
  final Set<String> busyDayIds;

  /// Height the grid may use before it has to scroll. When given, rows are
  /// shortened (down to a minimum) so the whole month fits on short phones
  /// and at large font scales.
  final double? availableHeight;

  /// Scroll today's week into view on first build (month view only).
  final bool revealToday;

  static const _minRowHeight = 48.0;
  static const _rowGap = 6.0;
  static const _padTop = 4.0;

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month, 1);
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final leading = (first.weekday + 6) % 7;
    final total = leading + daysInMonth;
    final rows = (total + 6) ~/ 7;
    final today = DateUtils.dateOnly(DateTime.now());

    return LayoutBuilder(
      builder: (context, constraints) {
        final screen = MediaQuery.sizeOf(context).width;
        final parent = constraints.maxWidth;
        final width = parent > 0 && parent.isFinite ? parent : screen;
        if (parent == 0 || width <= 0) return const SizedBox.shrink();
        final slot = (width - 32) / 7;
        var rowHeight = ((slot - 6) / 0.64).clamp(_minRowHeight, 96.0);
        // Keep breathing room under the last row, but less when space is
        // tight so it never ends up behind the bottom button.
        var padBottom = 28.0;
        final avail = availableHeight;
        if (avail != null && avail.isFinite) {
          final needed = _padTop + padBottom + rows * (rowHeight + _rowGap);
          if (needed > avail) {
            padBottom = 12;
            final fit =
                (avail - _padTop - padBottom) / rows - _rowGap;
            rowHeight = fit.clamp(_minRowHeight, rowHeight);
          }
        }
        final todayRow = revealToday &&
                today.year == month.year && today.month == month.month
            ? (leading + today.day - 1) ~/ 7
            : -1;
        return Padding(
          padding: EdgeInsets.fromLTRB(16, _padTop, 16, padBottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var row = 0; row < rows; row++)
                _MaybeEnsureVisible(
                  enabled: row == todayRow,
                  child: Padding(
                  padding: const EdgeInsets.only(bottom: _rowGap),
                  child: SizedBox(
                    height: rowHeight,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var col = 0; col < 7; col++)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: _cellAt(
                                index: row * 7 + col,
                                leading: leading,
                                daysInMonth: daysInMonth,
                                today: today,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _cellAt({
    required int index,
    required int leading,
    required int daysInMonth,
    required DateTime today,
  }) {
    if (index < leading || index >= leading + daysInMonth) {
      return const SizedBox.expand();
    }
    final dayNum = index - leading + 1;
    final day = DateTime(month.year, month.month, dayNum);
    final date = DateUtils.dateOnly(day);
    final id = _dayId(day);
    final isFuture = date.isAfter(today);
    final filled = momentsByDay[id] != null;
    final col = index % 7;
    // A thin gold link to yesterday's cell shows a run of saved days
    // without taking any extra space.
    final linked = filled &&
        col > 0 &&
        dayNum > 1 &&
        momentsByDay[_dayId(DateTime(month.year, month.month, dayNum - 1))] !=
            null;
    final cell = DayCell(
      day: day,
      moment: momentsByDay[id],
      channelId: channelId,
      channelColor: channelColor,
      busy: busyDayIds.contains(id),
      isToday: date == today,
      isFuture: isFuture,
      onTap: onDayTap == null || isFuture ? null : () => onDayTap!(day),
    );
    if (!linked) return cell;
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        cell,
        Positioned(
          left: -7,
          width: 8,
          top: 0,
          bottom: 0,
          child: IgnorePointer(
            child: Center(
              child: Builder(
                builder: (context) => Container(
                  height: 2,
                  color: context.reel.accent,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static String _dayId(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

/// Scrolls its row into view once, so today's week is never hidden below
/// the fold when the month does not fit.
class _MaybeEnsureVisible extends StatefulWidget {
  const _MaybeEnsureVisible({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  State<_MaybeEnsureVisible> createState() => _MaybeEnsureVisibleState();
}

class _MaybeEnsureVisibleState extends State<_MaybeEnsureVisible> {
  @override
  void initState() {
    super.initState();
    if (!widget.enabled) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || Scrollable.maybeOf(context) == null) return;
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
