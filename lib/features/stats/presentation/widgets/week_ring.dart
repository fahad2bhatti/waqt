import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:waqt/app/theme/app_colors.dart';
import 'package:waqt/app/theme/app_text.dart';

const _stroke = 14.0;

/// The week as a ring of five parts, one per prayer, each filled as far as that
/// prayer was prayed. The share of all of them counts up in the middle.
class WeekRing extends StatelessWidget {
  const WeekRing({
    super.key,
    required this.drawn,
    required this.percent,
    required this.doneLabel,
    required this.prayers,
  });

  /// 0 to 1 while the ring draws itself.
  final double drawn;

  /// Null when nothing was due yet.
  final int? percent;
  final String doneLabel;

  /// Name, times prayed, times due.
  final List<(String, int, int)> prayers;

  @override
  Widget build(BuildContext context) {
    final prayed = prayers.fold(0, (sum, p) => sum + p.$2);
    final due = prayers.fold(0, (sum, p) => sum + p.$3);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.hero,
        borderRadius: BorderRadius.circular(24),
      ),
      // The ring turns clockwise in both languages.
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.1,
          child: LayoutBuilder(
            builder: (_, box) {
              // Leaves room for the names at the sides.
              final radius = math.min(box.maxWidth * 0.26, 96.0);
              return SizedBox(
                height: radius * 2 + 84,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: Size.square(radius * 2),
                      painter: _RingPainter(drawn, [
                        for (final (_, p, d) in prayers) d == 0 ? 0 : p / d,
                      ]),
                    ),
                    SizedBox(
                      width: radius * 1.45,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              percent == null
                                  ? '–'
                                  : '${(percent! * Curves.easeOutCubic.transform(drawn)).round()}%',
                              semanticsLabel: percent == null
                                  ? '–'
                                  : '$percent%',
                              style: const TextStyle(
                                fontSize: 38,
                                height: 1.1,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            if (due > 0)
                              Text(
                                '$prayed/$due $doneLabel',
                                style: AppText.caption,
                              ),
                          ],
                        ),
                      ),
                    ),
                    for (final (i, prayer) in prayers.indexed)
                      _label(i, prayer, box.maxWidth, radius),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Sits outside the middle of its part.
  Widget _label(
    int index,
    (String, int, int) prayer,
    double width,
    double radius,
  ) {
    final (name, prayed, due) = prayer;
    final angle = 2 * math.pi * (index + 0.5) / prayers.length;
    final dx = (radius + 20) * math.sin(angle);
    final dy = -(radius + 20) * math.cos(angle);
    final side = dx.abs() < 1 ? 0 : dx.sign;
    final edge = width / 2 + dx.abs();

    return Positioned(
      top: radius + 42 + dy - 18,
      height: 36,
      left: side > 0 ? edge : 0,
      right: side < 0 ? edge : 0,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment(-side.toDouble(), 0),
        child: Column(
          crossAxisAlignment: side == 0
              ? CrossAxisAlignment.center
              : side > 0
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.end,
          children: [
            Text(name, style: AppText.caption),
            Text(
              due == 0 ? '–' : '$prayed/$due',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.drawn, this.parts);

  final double drawn;
  final List<double> parts;

  @override
  void paint(Canvas canvas, Size size) {
    final circle = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (size.width - _stroke) / 2,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    final turn = 2 * math.pi / parts.length;
    // Room for the round ends and a little air between the parts.
    final gap = (_stroke + 7) / (circle.width / 2);

    for (final (i, part) in parts.indexed) {
      final start = -math.pi / 2 + turn * i + gap / 2;
      const track = Color(0x1FF2EFE6);
      canvas.drawArc(circle, start, turn - gap, false, paint..color = track);

      // Each part starts a little after the one before it.
      final at = Interval(
        i * 0.12,
        i * 0.12 + 0.52,
        curve: Curves.easeOutCubic,
      ).transform(drawn);
      if (part == 0 || at == 0) continue;
      paint.color = part == 1 ? AppColors.green : AppColors.gold;
      canvas.drawArc(circle, start, (turn - gap) * part * at, false, paint);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => true;
}
