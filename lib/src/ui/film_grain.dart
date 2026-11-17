import 'package:flutter/material.dart';

/// Lightweight grain: a few translucent noise speckles, no bitmap bake.
class FilmGrain extends StatelessWidget {
  const FilmGrain({super.key, this.opacity = 0.05});

  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: const CustomPaint(
          painter: _SpeckPainter(),
          child: SizedBox.expand(),
        ),
      ),
    );
  }
}

class _SpeckPainter extends CustomPainter {
  const _SpeckPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x88FFFFFF);
    // Deterministic sparse speckles — cheap on every frame.
    const step = 7.0;
    var i = 0;
    for (var y = 0.0; y < size.height; y += step) {
      for (var x = 0.0; x < size.width; x += step) {
        i++;
        if ((i * 1103515245 + 12345) & 7 != 0) continue;
        canvas.drawRect(Rect.fromLTWH(x, y, 1.2, 1.2), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
