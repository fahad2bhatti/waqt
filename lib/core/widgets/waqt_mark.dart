import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:waqt/app/theme/app_colors.dart';

/// The launcher icon's clock "W". Same geometry as tool_make_icon.py, centred
/// on the same point, so it can take over from Android's launch screen.
class WaqtMark extends StatelessWidget {
  const WaqtMark({super.key, required this.width, required this.height});

  /// Width of the drawn mark. It may paint taller than [height].
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(width, height), painter: const _MarkPainter());
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter();

  static const _units = 518.0; // W centre line plus its round ends

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(size.width / _units)
      ..translate(-340, -600);

    Paint stroke(
      Color color,
      double width, [
      StrokeCap cap = StrokeCap.round,
    ]) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = cap
      ..strokeJoin = StrokeJoin.round;

    final w = Path()
      ..moveTo(132, 585)
      ..lineTo(243, 782)
      ..lineTo(340, 678)
      ..lineTo(437, 782)
      ..lineTo(548, 585);
    const hub = Offset(340, 590);

    canvas
      ..drawArc(
        Rect.fromCircle(center: const Offset(340, 585), radius: 189.5),
        -160 * math.pi / 180,
        140 * math.pi / 180,
        false,
        stroke(AppColors.gold, 43, StrokeCap.butt),
      )
      ..drawPath(w, stroke(AppColors.background, 126)) // gap below the arch
      ..drawPath(w, stroke(AppColors.green, 102))
      ..drawLine(hub, const Offset(340, 468), stroke(AppColors.textPrimary, 26))
      ..drawLine(hub, const Offset(458, 524), stroke(AppColors.textPrimary, 26))
      ..drawCircle(hub, 29, Paint()..color = AppColors.textPrimary)
      ..restore();
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) => false;
}
