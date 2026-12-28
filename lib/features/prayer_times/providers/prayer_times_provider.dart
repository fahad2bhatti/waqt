import 'dart:async';

import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqt/features/prayer_times/data/prayer_calculator.dart';
import 'package:waqt/features/prayer_times/providers/city_provider.dart';
import 'package:waqt/features/settings/providers/adjustments_provider.dart';
import 'package:waqt/features/settings/providers/calculation_provider.dart';

final nowProvider = StreamProvider<DateTime>((ref) {
  final controller = StreamController<DateTime>();
  Timer? timer;

  void tick() {
    final now = DateTime.now();
    controller.add(now);
    timer = Timer(Duration(seconds: 60 - now.second), tick);
  }

  tick();
  ref.onDispose(() {
    timer?.cancel();
    controller.close();
  });
  return controller.stream;
});

final todayProvider = Provider<DateTime>((ref) {
  final now = ref.watch(nowProvider).value ?? DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

final prayerTimesProvider = Provider.family<PrayerTimes, DateTime>((ref, date) {
  return calculatePrayerTimes(
    city: ref.watch(cityProvider),
    adjustments: ref.watch(adjustmentsProvider),
    date: date,
    method: ref.watch(calcMethodProvider),
    madhab: ref.watch(asrProvider),
  );
});

final nextPrayerProvider = Provider<PrayerSlot>((ref) {
  final now = ref.watch(nowProvider).value ?? DateTime.now();
  final today = ref.watch(todayProvider);

  for (final slot in prayerSlots(ref.watch(prayerTimesProvider(today)))) {
    if (slot.time.isAfter(now)) return slot;
  }
  final tomorrow = DateTime(today.year, today.month, today.day + 1);
  return prayerSlots(ref.watch(prayerTimesProvider(tomorrow))).first;
});

final dayPrayersProvider = Provider.family<List<PrayerSlot>, DateTime>(
  (ref, day) => prayerSlots(ref.watch(prayerTimesProvider(day))),
);

/// The day whose prayers are being kept at [now]. Isha can be prayed until
/// Fajr, so this day changes at [fajr] and not at midnight.
DateTime prayerDayAt(DateTime now, DateTime fajr) =>
    DateTime(now.year, now.month, now.isBefore(fajr) ? now.day - 1 : now.day);

final prayerDayProvider = Provider<DateTime>((ref) {
  final now = ref.watch(nowProvider).value ?? DateTime.now();
  final today = ref.watch(todayProvider);
  return prayerDayAt(now, ref.watch(dayPrayersProvider(today)).first.time);
});
