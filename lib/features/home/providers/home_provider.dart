import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqt/core/utils/time_format.dart';
import 'package:waqt/core/utils/translations.dart';
import 'package:waqt/features/prayer_times/data/prayer_entry.dart';
import 'package:waqt/features/prayer_times/providers/prayer_times_provider.dart';
import 'package:waqt/features/tracking/providers/prayer_log_provider.dart';

/// A day's prayers with their ticks.
final prayerEntriesProvider = Provider.family<List<PrayerEntry>, DateTime>((
  ref,
  day,
) {
  final now = ref.watch(nowProvider).value ?? DateTime.now();
  final slots = ref.watch(dayPrayersProvider(day));
  final next = ref.watch(nextPrayerProvider);
  final log = ref.watch(prayerLogProvider);

  return [
    for (final slot in slots)
      PrayerEntry(
        name: ref.watch(translationProvider)(slot.name),
        time: formatTime(slot.time),
        logKey: logKey(day, slot.name),
        started: !slot.time.isAfter(now),
        status: log.contains(logKey(day, slot.name))
            ? PrayerStatus.prayed
            : slot.time == next.time
            ? PrayerStatus.next
            : PrayerStatus.pending,
      ),
  ];
});
