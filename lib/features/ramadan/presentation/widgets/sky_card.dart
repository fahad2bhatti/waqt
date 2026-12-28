import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:waqt/app/theme/app_colors.dart';

/// A prayer on the arc; [at] runs from 0 (Fajr) to 1 (Maghrib).
typedef SkyMark = ({String name, double at, bool done});

const _soft = Color(0xFFC9D6CD);
const _viewWidth = 340.0;
const _viewHeight = 151.0;

/// The sun's path from Fajr to Maghrib, with the time left inside it.
class SkyCard extends StatelessWidget {
  const SkyCard({
    super.key,
    required this.sun,
    required this.marks,
    required this.countLabel,
    required this.minutes,
    required this.line,
    required this.ends,
  });

  /// 0 at Fajr, 1 at Maghrib; outside that range it is night.
  final double sun;
  final List<SkyMark> marks;
  final String countLabel;
  final int minutes;
  final String line;

  /// Label and time under each end of the arc, or empty.
  final List<(String, String)> ends;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Directionality(
      // The sun moves left to right in both languages.
      textDirection: TextDirection.ltr,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: ColoredBox(
          color: AppColors.hero,
          child: Column(
            children: [
              LayoutBuilder(
                builder: (_, box) {
                  final height = box.maxWidth * _viewHeight / _viewWidth;
                  return Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: -0.12, end: sun.clamp(-0.12, 1.12)),
                        duration: still
                            ? Duration.zero
                            : const Duration(milliseconds: 900),
                        curve: Curves.easeOutCubic,
                        builder: (_, at, _) => CustomPaint(
                          size: Size(box.maxWidth, height),
                          painter: _SkyPainter(at, marks),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: height * 0.45),
                        child: MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.1,
                          child: Column(
                            children: [
                              Text(
                                countLabel,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: _soft,
                                ),
                              ),
                              RollingTime(minutes: minutes),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 2),
                child: Text(
                  line,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (ends.isEmpty)
                const SizedBox(height: 16)
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      Flexible(
                        child: _End(ends.first, CrossAxisAlignment.start),
                      ),
                      Flexible(child: _End(ends.last, CrossAxisAlignment.end)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _End extends StatelessWidget {
  const _End(this.text, this.align);

  final (String, String) text;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Column(
      crossAxisAlignment: align,
      children: [
        Text(text.$1, style: const TextStyle(fontSize: 13, color: _soft)),
        Text(
          text.$2,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.gold,
          ),
        ),
      ],
    ),
  );
}

/// "2 h 36 min" whose digits roll to their new value.
class RollingTime extends StatelessWidget {
  const RollingTime({super.key, required this.minutes});

  final int minutes;

  @override
  Widget build(BuildContext context) {
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return Semantics(
      label: '$hours h $rest min',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (hours > 9) _Digit(hours ~/ 10),
          _Digit(hours % 10, key: const ValueKey('h')),
          const _Unit('h'),
          const SizedBox(width: 8),
          _Digit(rest ~/ 10, key: const ValueKey('m1')),
          _Digit(rest % 10, key: const ValueKey('m2')),
          const _Unit('min'),
        ],
      ),
    );
  }
}

class _Unit extends StatelessWidget {
  const _Unit(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 3, bottom: 6),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: _soft,
      ),
    ),
  );
}

class _Digit extends StatelessWidget {
  const _Digit(this.digit, {super.key});

  final int digit;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: digit.toDouble()),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 700),
    curve: Curves.easeOutBack,
    builder: (_, at, child) => ClipRect(
      child: Align(
        heightFactor: 0.1,
        alignment: Alignment(0, at / 4.5 - 1),
        child: child,
      ),
    ),
    child: Column(
      children: [
        for (var i = 0; i < 10; i++)
          Text(
            '$i',
            style: const TextStyle(
              fontSize: 38,
              height: 1.2,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
      ],
    ),
  );
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter(this.sun, this.marks);

  final double sun;
  final List<SkyMark> marks;

  static const _horizon = 150.0;
  static const _arc = Rect.fromLTRB(30, 28, 310, 272);
  static const _stars = [
    (48.0, 34.0, 1.6),
    (96.0, 62.0, 1.1),
    (132.0, 24.0, 1.3),
    (212.0, 38.0, 1.6),
    (292.0, 72.0, 1.3),
    (30.0, 92.0, 1.1),
  ];

  static Offset _at(double fraction) {
    final angle = math.pi * (1 - fraction);
    return Offset(
      _arc.center.dx + _arc.width / 2 * math.cos(angle),
      _horizon - _arc.height / 2 * math.sin(angle),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / _viewWidth)
      ..clipRect(const Rect.fromLTWH(0, 0, _viewWidth, _viewHeight));

    const view = Rect.fromLTWH(0, 0, _viewWidth, _viewHeight);
    final night = (math.max(-sun, sun - 1) / 0.04).clamp(0.0, 1.0);
    final dusk = ((sun - 0.8) / 0.2).clamp(0.0, 1.0) * (1 - night) * 0.9;

    void sky(Color top, Color bottom, double opacity) {
      if (opacity == 0) return;
      canvas.drawRect(
        view,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              top.withValues(alpha: opacity),
              bottom.withValues(alpha: opacity),
            ],
          ).createShader(view),
      );
    }

    sky(const Color(0xFF5A4A2C), const Color(0xFFC98A45), dusk);
    sky(const Color(0xFF0A0F0D), const Color(0xFF16302A), night);

    final light = Paint()
      ..color = AppColors.textPrimary.withValues(alpha: night);
    for (final (x, y, radius) in _stars) {
      canvas.drawCircle(Offset(x, y), radius, light);
    }
    canvas.drawPath(
      (Path()
            ..moveTo(262, 22)
            ..relativeArcToPoint(
              const Offset(18, 29),
              radius: const Radius.circular(20),
              largeArc: true,
              clockwise: false,
            )
            ..relativeArcToPoint(
              const Offset(-18, -29),
              radius: const Radius.circular(16),
              largeArc: true,
            )
            ..close())
          .shift(Offset(38, (1 - night) * 26 - 4)),
      light,
    );

    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      _arc,
      math.pi,
      math.pi,
      false,
      stroke(AppColors.textPrimary.withValues(alpha: 0.18), 4),
    );
    if (sun > 0.005) {
      canvas.drawArc(
        _arc,
        math.pi,
        math.pi * math.min(sun, 1),
        false,
        stroke(AppColors.gold.withValues(alpha: 1 - night * 0.75), 4),
      );
    }

    final shown = 1 - night * 0.7;
    for (final mark in marks) {
      final spot = _at(mark.at);
      canvas
        ..drawCircle(
          spot,
          5,
          Paint()
            ..color = (mark.done ? AppColors.gold : const Color(0xFF24382F))
                .withValues(alpha: shown),
        )
        ..drawCircle(
          spot,
          5,
          stroke(AppColors.gold.withValues(alpha: shown), 2),
        );
      final text = TextPainter(
        text: TextSpan(
          text: mark.name,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFFDFE7E1).withValues(alpha: shown),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      // Near the top the name goes above; lower down, inside the arc.
      text.paint(
        canvas,
        mark.at > 0.4 && mark.at < 0.6
            ? spot.translate(-text.width / 2, -9 - text.height)
            : spot.translate(-13 - text.width, -text.height / 2 + 2),
      );
      text.dispose();
    }

    final sunAt = _at(sun);
    canvas
      ..save()
      ..clipRect(const Rect.fromLTWH(0, 0, _viewWidth, _horizon))
      ..drawCircle(
        sunAt,
        21,
        Paint()..color = AppColors.gold.withValues(alpha: 0.25),
      )
      ..drawCircle(sunAt, 12, Paint()..color = const Color(0xFFF3CF86))
      ..restore()
      ..drawLine(
        const Offset(14, _horizon),
        const Offset(326, _horizon),
        stroke(AppColors.textPrimary.withValues(alpha: 0.35), 1.5),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.sun != sun || old.marks != marks;
}
