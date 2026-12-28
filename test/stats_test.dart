import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqt/app/theme/app_theme.dart';
import 'package:waqt/core/storage/prefs.dart';
import 'package:waqt/core/utils/translations.dart';
import 'package:waqt/features/home/presentation/widgets/prayer_row.dart';
import 'package:waqt/features/prayer_times/providers/prayer_times_provider.dart';
import 'package:waqt/features/stats/providers/stats_provider.dart';
import 'package:waqt/features/tracking/presentation/screens/prayer_log_screen.dart';
import 'package:waqt/features/tracking/providers/prayer_log_provider.dart';
import 'package:waqt/features/tracking/providers/streak_provider.dart';

Future<ProviderContainer> _container(List<String> log, DateTime now) async {
  SharedPreferences.setMockInitialValues({PrefKeys.prayerLog: log});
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

void main() {
  test('only prayers that were due count, from the first tick', () async {
    final now = DateTime(2026, 12, 28, 0, 1); // no prayer has come today
    final container = await _container([
      for (final prayer in dailyPrayers) '2026-12-26|$prayer',
      '2026-12-27|Maghrib',
    ], now);

    expect(container.read(perPrayerProvider), [
      ('Fajr', 1, 2),
      ('Dhuhr', 1, 2),
      ('Asr', 1, 2),
      ('Maghrib', 2, 2),
      ('Isha', 1, 2),
    ]);
    expect(container.read(weekPercentProvider), 60);
  });

  test('nothing ticked yet gives no percent', () async {
    final container = await _container([], DateTime(2026, 12, 28, 23, 59));
    expect(container.read(weekPercentProvider), isNull);
  });

  testWidgets('a past day can be ticked from the log', (tester) async {
    final container = await _container([], DateTime(2026, 12, 28, 0, 30));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const PrayerLogScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('27'));
    await tester.tap(find.text('27'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PrayerRow, 'Isha'));
    await tester.pumpAndSettle();
    expect(container.read(prayerLogProvider), {'2026-12-27|Isha'});
  });

  test('both languages have seven weekday letters', () {
    for (final language in ['English', 'Urdu']) {
      expect(
        weekdayLetters((key) => TranslationService.translate(key, language)),
        hasLength(7),
      );
    }
  });
}
