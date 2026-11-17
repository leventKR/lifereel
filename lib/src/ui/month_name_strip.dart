import 'package:flutter/material.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/tr_dates.dart';

/// Horizontal month names. About four short names fit; the rest scroll in.
class MonthNameStrip extends StatefulWidget {
  const MonthNameStrip({
    super.key,
    required this.months,
    required this.selectedIndex,
    required this.color,
    required this.onSelected,
  });

  final List<DateTime> months;
  final int selectedIndex;
  final Color color;
  final ValueChanged<int> onSelected;

  /// How many names share the width. A fraction lets the next name peek in.
  static const visibleCount = 4.35;

  @override
  State<MonthNameStrip> createState() => _MonthNameStripState();
}

class _MonthNameStripState extends State<MonthNameStrip> {
  final ScrollController _controller = ScrollController();
  double? _itemExtent;

  @override
  void didUpdateWidget(MonthNameStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _center(animate: true);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _center({required bool animate}) {
    if (!_controller.hasClients || _itemExtent == null) return;
    final extent = _itemExtent!;
    final viewport = _controller.position.viewportDimension;
    final target =
        widget.selectedIndex * extent - (viewport - extent) / 2;
    final max = _controller.position.maxScrollExtent;
    final clamped = target.clamp(0.0, max);
    if ((_controller.offset - clamped).abs() < 1) return;
    if (animate) {
      _controller.animateTo(
        clamped,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    } else {
      _controller.jumpTo(clamped);
    }
  }

  bool _yearIsAmbiguous(DateTime month) {
    for (final other in widget.months) {
      if (other.month == month.month && other.year != month.year) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final extent = constraints.maxWidth / MonthNameStrip.visibleCount;
        if (_itemExtent != extent) {
          _itemExtent = extent;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _center(animate: false);
          });
        }
        return ListView.builder(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          itemExtent: extent,
          itemCount: widget.months.length,
          itemBuilder: (context, index) {
            final month = widget.months[index];
            final selected = index == widget.selectedIndex;
            final year = _yearIsAmbiguous(month)
                ? "'${(month.year % 100).toString().padLeft(2, '0')}"
                : '';
            return Semantics(
              button: true,
              selected: selected,
              label: formatMonth(month, locale),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => widget.onSelected(index),
                child: ExcludeSemantics(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? widget.color : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              monthsShortFor(locale)[month.month - 1],
                              style: TextStyle(
                                color: selected
                                    ? onChannel(widget.color)
                                    : context.reel.muted,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontSize: 15,
                                height: 1.1,
                              ),
                            ),
                            if (year.isNotEmpty)
                              Text(
                                year,
                                style: TextStyle(
                                  fontSize: 10,
                                  height: 1.1,
                                  color: selected
                                      ? onChannel(widget.color).withValues(alpha: 0.72)
                                      : context.reel.muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        height: 2,
                        width: selected ? 28 : 0,
                        decoration: BoxDecoration(
                          color: widget.color,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
