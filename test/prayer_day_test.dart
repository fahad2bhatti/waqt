import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqt/core/storage/prefs.dart';
import 'package:waqt/features/home/providers/home_provider.dart';
import 'package:waqt/features/prayer_times/providers/prayer_times_provider.dart';
import 'package:waqt/features/tracking/providers/prayer_log_provider.dart';
import 'package:waqt/features/tracking/providers/streak_provider.dart';

void main() {
  Future<ProviderContainer> at(DateTime now) async {
    SharedPreferences.setMockInitialValues({
      PrefKeys.city: 'Faisalabad',
      PrefKeys.prayerLog: [
        for (final prayer in dailyPrayers) '2026-12-30|$prayer',
        for (final prayer in dailyPrayers.take(4)) '2026-12-31|$prayer',
      ],
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        nowProvider.overrideWithValue(AsyncData(now)),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('Isha prayed after midnight counts for the day before', () async {
    final container = await at(DateTime(2027, 1, 1, 0, 30));
    final day = container.read(prayerDayProvider);
    expect(day, DateTime(2026, 12, 31));
    expect(container.read(streakProvider), 1); // not lost at midnight

    final isha = container.read(prayerEntriesProvider(day)).last;
    expect(isha.started, isTrue);
    container.read(prayerLogProvider.notifier).toggle(isha.logKey);
    expect(container.read(prayerLogProvider), contains('2026-12-31|Isha'));
    expect(container.read(streakProvider), 2);
  });

  test('the new day starts at Fajr', () async {
    final container = await at(DateTime(2027, 1, 1, 12));
    expect(container.read(prayerDayProvider), DateTime(2027));
    expect(container.read(streakProvider), 0); // Isha was never ticked
  });
}
