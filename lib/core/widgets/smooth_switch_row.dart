import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:waqt/app/theme/app_colors.dart';
import 'package:waqt/app/theme/app_text.dart';

/// A labelled switch whose thumb glides across and draws a tick.
class SmoothSwitchRow extends StatelessWidget {
  const SmoothSwitchRow({
    super.key,
    required this.label,
    required this.detail,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String detail;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      toggled: value,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onChanged(!value);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppText.rowLabel),
                    Text(detail, style: AppText.caption),
                  ],
                ),
              ),
              _track(context),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _track(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: value ? 1 : 0),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 420),
    curve: Curves.easeInOutCubic,
    builder: (_, at, _) => Container(
      width: 52,
      height: 32,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Color.lerp(AppColors.line, AppColors.green, at),
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: AlignmentDirectional(at * 2 - 1, 0),
      child: Container(
        width: 26 + 8 * math.sin(math.pi * at), // stretches on the way
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
        ),
        child: CustomPaint(
          size: const Size.square(26),
          painter: _TickPainter(((at - 0.4) / 0.6).clamp(0, 1)),
        ),
      ),
    ),
  );
}

class _TickPainter extends CustomPainter {
  const _TickPainter(this.drawn);

  final double drawn;

  @override
  void paint(Canvas canvas, Size size) {
    if (drawn == 0) return;
    final tick = Path()
      ..moveTo(8, 13.5)
      ..lineTo(11.2, 16.7)
      ..lineTo(18, 10);
    final PathMetric metric = tick.computeMetrics().single;
    canvas.drawPath(
      metric.extractPath(0, metric.length * drawn),
      Paint()
        ..color = AppColors.green
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TickPainter oldDelegate) => oldDelegate.drawn != drawn;
}
