import 'package:flutter/material.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';

enum FilmStep { check, music, render }

class FilmStepper extends StatelessWidget {
  const FilmStepper({
    super.key,
    required this.current,
    required this.labels,
    this.failed = false,
    this.onStepTap,
  });

  final FilmStep current;
  final List<String> labels;
  final bool failed;
  final ValueChanged<FilmStep>? onStepTap;

  @override
  Widget build(BuildContext context) {
    final reel = context.reel;
    final currentIndex = current.index;

    return Semantics(
      label: context.l10n.filmStepSemantics(
        labels[currentIndex],
        currentIndex + 1,
        labels.length,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++) ...[
              if (i > 0)
                Expanded(
                  child: _StepConnector(
                    completed: i <= currentIndex,
                    color: i <= currentIndex ? reel.accent : reel.border,
                  ),
                ),
              SizedBox(
                width: 64,
                child: _StepIndicator(
                  index: i,
                  label: labels[i],
                  isCurrent: i == currentIndex,
                  isCompleted: i < currentIndex,
                  failed: i == currentIndex && failed,
                  onTap: i < currentIndex && onStepTap != null
                      ? () => onStepTap!(FilmStep.values[i])
                      : null,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StepConnector extends StatelessWidget {
  const _StepConnector({
    required this.completed,
    required this.color,
  });

  final bool completed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        height: 2.5,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({
    required this.index,
    required this.label,
    required this.isCurrent,
    required this.isCompleted,
    required this.failed,
    this.onTap,
  });

  final int index;
  final String label;
  final bool isCurrent;
  final bool isCompleted;
  final bool failed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final reel = context.reel;

    final circleColor = failed
        ? reel.danger
        : isCompleted
            ? reel.accent
            : isCurrent
                ? reel.accent.withValues(alpha: 0.18)
                : reel.surface;

    final borderColor = failed
        ? reel.danger
        : (isCompleted || isCurrent)
            ? reel.accent
            : reel.border;

    final textColor = failed
        ? reel.danger
        : (isCompleted || isCurrent)
            ? reel.accent
            : reel.muted;

    Widget badgeContent;
    if (failed) {
      badgeContent = const Icon(Icons.close_rounded, size: 16, color: Colors.white);
    } else if (isCompleted) {
      badgeContent = Icon(Icons.check_rounded, size: 16, color: reel.onAccent);
    } else if (isCurrent && index == FilmStep.render.index) {
      badgeContent = SizedBox(
        width: 14,
        height: 14,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: reel.accent,
        ),
      );
    } else {
      badgeContent = Text(
        '${index + 1}',
        style: TextStyle(
          fontSize: 12,
          fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
          color: textColor,
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: circleColor,
              shape: BoxShape.circle,
              border: Border.all(color: borderColor, width: isCurrent ? 2 : 1.2),
              boxShadow: isCurrent && !failed
                  ? [
                      BoxShadow(
                        color: reel.accent.withValues(alpha: 0.25),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: Center(child: badgeContent),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                color: isCurrent ? reel.text : reel.muted,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FilmStepSwitcher extends StatelessWidget {
  const FilmStepSwitcher({
    super.key,
    required this.currentStep,
    required this.child,
  });

  final FilmStep currentStep;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
      child: KeyedSubtree(
        key: ValueKey(currentStep),
        child: child,
      ),
    );
  }
}
