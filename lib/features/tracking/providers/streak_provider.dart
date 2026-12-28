import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqt/features/prayer_times/providers/prayer_times_provider.dart';
import 'package:waqt/features/tracking/providers/prayer_log_provider.dart';

const dailyPrayers = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

int prayersLoggedOn(Set<String> log, DateTime day) =>
    dailyPrayers.where((prayer) => log.contains(logKey(day, prayer))).length;

/// The day of the earliest tick; nothing before it counts as missed.
DateTime? firstLoggedDay(Set<String> log) {
  if (log.isEmpty) return null;
  // Keys start with the date as 2026-10-03, so they sort by day.
  final first = log.reduce((a, b) => a.compareTo(b) < 0 ? a : b);
  return DateTime.parse(first.substring(0, 10));
}

/// Consecutive days with all 5 prayers logged, ending today. If today is not
/// complete yet, the streak is counted from yesterday so it does not reset
/// until the day is actually over.
int currentStreak(Set<String> log, DateTime today) {
  var day = today;
  if (prayersLoggedOn(log, day) < dailyPrayers.length) {
    day = DateTime(day.year, day.month, day.day - 1);
  }
  var streak = 0;
  while (prayersLoggedOn(log, day) == dailyPrayers.length) {
    streak++;
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return streak;
}

/// The streak to celebrate when the app opens, or null. Due once on a day that
/// follows one with all 5 prayers; [lastShown] is the day it last came up.
int? streakToCelebrate(Set<String> log, DateTime today, String? lastShown) {
  final yesterday = DateTime(today.year, today.month, today.day - 1);
  if (lastShown == dayKey(today) ||
      prayersLoggedOn(log, yesterday) < dailyPrayers.length) {
    return null;
  }
  return currentStreak(log, today);
}

final streakProvider = Provider<int>(
  (ref) =>
      currentStreak(ref.watch(prayerLogProvider), ref.watch(prayerDayProvider)),
);
