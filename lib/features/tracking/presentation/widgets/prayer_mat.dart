import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:waqt/app/theme/app_colors.dart';

/// A prayer mat that unrolls towards the viewer, then glows softly.
class PrayerMat extends StatelessWidget {
  const PrayerMat({super.key, required this.unrolled, required this.glow});

  /// 0 rolled up, 1 flat.
  final double unrolled;

  /// Repeats from 0 to 1.
  final double glow;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(220, 190),
    painter: _GlowPainter(unrolled, glow),
    foregroundPainter: _SparkPainter(unrolled, glow),
    child: SizedBox(
      width: 220,
      height: 190,
      child: Center(
        // Tilted, as if lying on the floor.
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0022)
            ..rotateX(-0.75),
          child: CustomPaint(
            size: const Size(124, 190),
            painter: _MatPainter(unrolled),
          ),
        ),
      ),
    ),
  );
}

class _GlowPainter extends CustomPainter {
  const _GlowPainter(this.unrolled, this.glow);

  final double unrolled;
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    final breath = 0.5 - 0.5 * math.cos(2 * math.pi * glow);
    final area = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.width * (1.1 + 0.12 * breath),
      height: size.height * (1.0 + 0.12 * breath),
    );
    canvas.drawOval(
      area,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.gold.withValues(alpha: (0.34 + 0.16 * breath) * unrolled),
            AppColors.gold.withValues(alpha: 0),
          ],
        ).createShader(area),
    );
  }

  @override
  bool shouldRepaint(_GlowPainter old) =>
      old.glow != glow || old.unrolled != unrolled;
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter(this.unrolled, this.glow);

  final double unrolled;
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    if (unrolled < 1) return;
    for (var i = 0; i < 9; i++) {
      final at = (glow + i * 0.37) % 1;
      final x = size.width * (0.16 + 0.68 * ((i * 0.618) % 1));
      canvas.drawCircle(
        Offset(
          x + 5 * math.sin(2 * math.pi * at + i),
          size.height * (0.75 - 0.65 * at),
        ),
        1.1 + (i % 3) * 0.5,
        Paint()
          ..color = AppColors.gold.withValues(
            alpha: 0.9 * math.sin(math.pi * at),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.glow != glow || old.unrolled != unrolled;
}

class _MatPainter extends CustomPainter {
  const _MatPainter(this.unrolled);

  final double unrolled;

  static const _fringe = 9.0;

  @override
  void paint(Canvas canvas, Size size) {
    final mat = Rect.fromLTRB(0, _fringe, size.width, size.height - _fringe);
    final end = mat.top + mat.height * unrolled;

    canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(-2, 0, size.width + 2, unrolled == 1 ? size.height : end),
      );
    _pattern(canvas, size, mat);
    canvas.restore();

    if (unrolled < 1) {
      // The part still rolled up gets thinner as the mat opens.
      final thick = 8 + 18 * (1 - unrolled);
      final roll = Rect.fromLTWH(-3, end - thick / 2, size.width + 6, thick);
      canvas.drawRRect(
        RRect.fromRectAndRadius(roll, Radius.circular(thick / 2)),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3CB98C), AppColors.green, Color(0xFF123F30)],
          ).createShader(roll),
      );
    }
  }

  void _pattern(Canvas canvas, Size size, Rect mat) {
    final gold = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    for (var x = 4.0; x < size.width; x += 5.8) {
      canvas
        ..drawLine(Offset(x, 0), Offset(x, mat.top), gold)
        ..drawLine(Offset(x, mat.bottom), Offset(x, size.height), gold);
    }

    canvas
      ..drawRect(mat, Paint()..color = const Color(0xFF1F6B51))
      ..drawRect(mat.deflate(4), gold)
      ..drawRect(mat.deflate(14), Paint()..color = const Color(0xFF17503D))
      ..drawRect(mat.deflate(14), gold);

    // Small diamonds along the border.
    final diamond = Paint()..color = AppColors.gold;
    void mark(double x, double y) => canvas.drawPath(
      Path()
        ..moveTo(x, y - 2.6)
        ..lineTo(x + 2.6, y)
        ..lineTo(x, y + 2.6)
        ..lineTo(x - 2.6, y)
        ..close(),
      diamond,
    );
    final ring = mat.deflate(9);
    for (var i = 0; i <= 8; i++) {
      final x = ring.left + ring.width * i / 8;
      mark(x, ring.top);
      mark(x, ring.bottom);
    }
    for (var i = 1; i < 13; i++) {
      final y = ring.top + ring.height * i / 13;
      mark(ring.left, y);
      mark(ring.right, y);
    }

    // The arch that points to the qibla, with a lamp hanging in it.
    final field = mat.deflate(23);
    final shoulder = field.top + field.height * 0.36;
    final arch = Path()
      ..moveTo(field.left, field.bottom)
      ..lineTo(field.left, shoulder)
      ..quadraticBezierTo(
        field.left,
        field.top + 14,
        field.center.dx,
        field.top,
      )
      ..quadraticBezierTo(field.right, field.top + 14, field.right, shoulder)
      ..lineTo(field.right, field.bottom)
      ..close();
    canvas
      ..drawPath(arch, Paint()..color = const Color(0xFF2E9E76))
      ..drawPath(arch, gold);

    final x = field.center.dx;
    canvas
      ..drawLine(
        Offset(x, field.top),
        Offset(x, shoulder - 4),
        gold..strokeWidth = 1.2,
      )
      ..drawOval(
        Rect.fromCenter(center: Offset(x, shoulder + 5), width: 13, height: 18),
        diamond,
      );
  }

  @override
  bool shouldRepaint(_MatPainter old) => old.unrolled != unrolled;
}
