import 'package:flutter/material.dart';
import 'package:lifereel/src/data/app_database.dart';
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
  });

  final DateTime month;
  final int channelId;
  final Map<String, DayMoment> momentsByDay;
  final Color channelColor;
  final ValueChanged<DateTime>? onDayTap;
  final Set<String> busyDayIds;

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
        final rowHeight = ((slot - 6) / 0.64).clamp(48.0, 96.0);
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var row = 0; row < rows; row++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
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
    return DayCell(
      day: day,
      moment: momentsByDay[id],
      channelId: channelId,
      channelColor: channelColor,
      busy: busyDayIds.contains(id),
      isToday: date == today,
      isFuture: isFuture,
      onTap: onDayTap == null || isFuture ? null : () => onDayTap!(day),
    );
  }

  static String _dayId(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
