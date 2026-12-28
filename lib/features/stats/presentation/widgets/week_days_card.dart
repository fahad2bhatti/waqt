import 'package:flutter/material.dart';
import 'package:waqt/app/theme/app_colors.dart';
import 'package:waqt/app/theme/app_text.dart';
import 'package:waqt/features/tracking/providers/streak_provider.dart';

/// The last seven days as small rings; opens the prayer log.
class WeekDaysCard extends StatelessWidget {
  const WeekDaysCard({
    super.key,
    required this.drawn,
    required this.title,
    required this.streak,
    required this.days,
    required this.letters,
    required this.onTap,
  });

  /// 0 to 1 while the rings draw themselves.
  final double drawn;
  final String title;
  final String streak;

  /// Each day with its prayers prayed, 0 to 5; the last one is today.
  final List<(DateTime, int)> days;
  final List<String> letters;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.card,
    borderRadius: BorderRadius.circular(20),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 16,
          children: [
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(title, style: AppText.rowLabel),
                      Text(
                        streak,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.gold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.textMuted),
              ],
            ),
            Row(
              children: [
                for (final (i, (day, prayed)) in days.indexed)
                  Expanded(
                    child: _Day(
                      day: day,
                      letter: letters[day.weekday - 1],
                      prayed: prayed,
                      today: i == days.length - 1,
                      drawn: Interval(
                        i * 0.08,
                        i * 0.08 + 0.5,
                        curve: Curves.easeOutCubic,
                      ).transform(drawn),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.letter,
    required this.prayed,
    required this.today,
    required this.drawn,
  });

  final DateTime day;
  final String letter;
  final int prayed;
  final bool today;
  final double drawn;

  @override
  Widget build(BuildContext context) {
    final all = prayed == dailyPrayers.length;
    return Semantics(
      label: '${day.day}, $prayed/${dailyPrayers.length}',
      excludeSemantics: true,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Column(
          spacing: 6,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.square(
                      dimension: 34,
                      child: CircularProgressIndicator(
                        value: prayed / dailyPrayers.length * drawn,
                        strokeWidth: 3.5,
                        strokeCap: StrokeCap.round,
                        color: all ? AppColors.green : AppColors.gold,
                        backgroundColor: AppColors.line,
                      ),
                    ),
                    Text(
                      '${day.day}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: today
                            ? AppColors.textPrimary
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Text(
              letter,
              style: TextStyle(
                fontSize: 12,
                fontWeight: today ? FontWeight.w700 : null,
                color: today ? AppColors.gold : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
