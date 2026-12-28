import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqt/core/native/azan_scheduler.dart';
import 'package:waqt/core/storage/prefs.dart';
import 'package:waqt/features/prayer_times/data/prayer_calculator.dart';
import 'package:waqt/features/prayer_times/providers/city_provider.dart';
import 'package:waqt/features/prayer_times/providers/prayer_times_provider.dart';
import 'package:waqt/features/ramadan/data/hijri.dart';
import 'package:waqt/features/ramadan/providers/ramadan_settings_provider.dart';
import 'package:waqt/features/settings/providers/adjustments_provider.dart';

// shortcut: Azans stop if the app stays closed for a year, calculate natively then.
const _daysAhead = 365;
bool _askedNotificationPermission = false;

/// Keeps native alarms in sync with the calculated prayer times.
/// Re-runs when the city, adjustments, Ramadan alarms or the day changes.
final azanSyncProvider = Provider<void>((ref) {
  final scheduler = ref.read(azanSchedulerProvider);
  final today = ref.watch(todayProvider);
  ref.watch(cityProvider);
  ref.watch(adjustmentsProvider);
  final fasts = ref.watch(ramadanSettingsProvider);

  final now = DateTime.now();
  final slots = <PrayerSlot>[];
  for (var i = 0; i < _daysAhead; i++) {
    final day = DateTime(today.year, today.month, today.day + i);
    final times = ref.watch(prayerTimesProvider(day));
    final fasting = toHijri(day, adjust: fasts.hijriAdjust).month == ramadan;
    slots.addAll(
      [
        if (fasting && fasts.sehriOn)
          (
            name: 'Sehri',
            time: times.fajr.toLocal().subtract(
              Duration(minutes: fasts.sehriMinutes),
            ),
          ),
        ...prayerSlots(times),
        // After sunset on the eve, asks to turn on the fasting alarms.
        if (!fasts.sehriOn &&
            daysToRamadan(day, adjust: fasts.hijriAdjust) == 1)
          (
            name: 'Ramadan',
            time: times.maghrib.toLocal().add(const Duration(minutes: 30)),
          ),
        if (fasting && fasts.iftarOn)
          (
            name: 'Iftar',
            time: times.maghrib.toLocal().subtract(
              Duration(minutes: fasts.iftarMinutes),
            ),
          ),
      ].where((slot) => slot.time.isAfter(now)),
    );
  }

  slots.sort((a, b) => a.time.compareTo(b.time));

  final onboarded =
      ref.read(prefsProvider).getBool(PrefKeys.onboarded) ?? false;
  if (onboarded && !_askedNotificationPermission) {
    _askedNotificationPermission = true;
    unawaited(scheduler.requestNotificationPermission());
  }

  unawaited(scheduler.schedule(slots));
});
