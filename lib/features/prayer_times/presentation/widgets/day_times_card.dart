import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:waqt/app/theme/app_colors.dart';
import 'package:waqt/app/theme/app_text.dart';
import 'package:waqt/core/utils/time_format.dart';
import 'package:waqt/core/utils/translations.dart';
import 'package:waqt/features/prayer_times/providers/prayer_times_provider.dart';

final _short = DateFormat('h:mm');

/// One day's prayers and sunrise in a line, the next prayer in gold.
class DayTimesCard extends ConsumerWidget {
  const DayTimesCard({super.key, required this.day, this.title});

  final DateTime day;

  /// Names the day when it is not today.
  final String? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(translationProvider);
    final times = ref.watch(prayerTimesProvider(day));
    final next = ref.watch(nextPrayerProvider).time;
    final prayers = ref.watch(dayPrayersProvider(day));
    final slots = [
      prayers.first,
      (name: 'sunrise', time: times.sunrise.toLocal()),
      ...prayers.skip(1),
    ];

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 4),
              child: Text(
                title!,
                textAlign: TextAlign.center,
                style: AppText.caption.copyWith(color: AppColors.gold),
              ),
            ),
          Row(
            children: [
              for (final (:name, :time) in slots)
                Expanded(
                  child: _Cell(
                    name: t(name),
                    time: time,
                    next: time == next,
                    muted: name == 'sunrise',
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.name,
    required this.time,
    required this.next,
    required this.muted,
  });

  final String name;
  final DateTime time;
  final bool next;

  /// Sunrise is not a prayer.
  final bool muted;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$name ${formatTime(time)}',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
      decoration: BoxDecoration(
        color: next ? AppColors.gold : null,
        borderRadius: BorderRadius.circular(12),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          spacing: 2,
          children: [
            Text(
              name,
              style: TextStyle(
                fontSize: 12,
                color: next ? AppColors.background : AppColors.textMuted,
              ),
            ),
            Text(
              _short.format(time),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: next
                    ? AppColors.background
                    : muted
                    ? AppColors.textMuted
                    : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
