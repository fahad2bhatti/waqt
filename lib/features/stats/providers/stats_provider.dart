import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqt/features/prayer_times/providers/prayer_times_provider.dart';
import 'package:waqt/features/tracking/providers/prayer_log_provider.dart';
import 'package:waqt/features/tracking/providers/streak_provider.dart';

final lastSevenDaysProvider = Provider<List<DateTime>>((ref) {
  final today = ref.watch(prayerDayProvider);
  return [
    for (var i = 6; i >= 0; i--)
      DateTime(today.year, today.month, today.day - i),
  ];
});

final weekBarsProvider = Provider<List<(DateTime, int)>>((ref) {
  final log = ref.watch(prayerLogProvider);
  return [
    for (final day in ref.watch(lastSevenDaysProvider))
      (day, prayersLoggedOn(log, day)),
  ];
});

/// Per prayer this week: times prayed, out of the times it was due. Days before
/// the first tick, and prayers whose time has not come, are not counted.
final perPrayerProvider = Provider<List<(String, int, int)>>((ref) {
  final log = ref.watch(prayerLogProvider);
  final start = firstLoggedDay(log);
  final now = ref.watch(nowProvider).value ?? DateTime.now();
  final today = ref.watch(prayerDayProvider);
  final started = {
    for (final slot in ref.watch(dayPrayersProvider(today)))
      if (!slot.time.isAfter(now)) logKey(today, slot.name),
  };

  return [
    for (final prayer in dailyPrayers)
      () {
        var prayed = 0;
        var due = 0;
        for (final day in ref.watch(lastSevenDaysProvider)) {
          final key = logKey(day, prayer);
          if (log.contains(key)) {
            prayed++;
            due++;
          } else if (start != null &&
              !day.isBefore(start) &&
              (day.isBefore(today) || started.contains(key))) {
            due++;
          }
        }
        return (prayer, prayed, due);
      }(),
  ];
});

/// Null until something was due.
final weekPercentProvider = Provider<int?>((ref) {
  var prayed = 0;
  var due = 0;
  for (final (_, p, d) in ref.watch(perPrayerProvider)) {
    prayed += p;
    due += d;
  }
  return due == 0 ? null : (prayed * 100 / due).round();
});
