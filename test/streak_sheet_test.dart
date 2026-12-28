import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqt/app/app.dart';
import 'package:waqt/app/router/app_router.dart';
import 'package:waqt/core/storage/prefs.dart';
import 'package:waqt/features/tracking/presentation/widgets/streak_sheet.dart';
import 'package:waqt/features/tracking/providers/prayer_log_provider.dart';
import 'package:waqt/features/tracking/providers/streak_provider.dart';

Set<String> _fullDay(DateTime day) => {
  for (final prayer in dailyPrayers) logKey(day, prayer),
};

void main() {
  test('due once, on the day after all five prayers', () {
    final today = DateTime(2027, 1, 1);
    final log = {
      ..._fullDay(DateTime(2026, 12, 30)),
      ..._fullDay(DateTime(2026, 12, 31)),
    };
    expect(streakToCelebrate(log, today, null), 2);
    expect(streakToCelebrate(log, today, '2026-12-31'), 2);
    expect(streakToCelebrate(log, today, '2027-01-01'), isNull);
    expect(
      streakToCelebrate({...log}..remove('2026-12-31|Isha'), today, null),
      isNull,
    );
    expect(streakToCelebrate(_fullDay(today), today, null), isNull);
  });

  testWidgets('comes up on the first open of the day only', (tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      // Two days, as before Fajr the prayer day is still yesterday.
      PrefKeys.prayerLog: [
        for (var back = 1; back <= 2; back++)
          ..._fullDay(DateTime(now.year, now.month, now.day - back)),
      ],
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: const WaqtApp(),
      ),
    );
    appRouter.go('/home');
    Future<void> settle() async {
      // The mat keeps glowing, so pumpAndSettle would never end.
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await settle();
    expect(find.byType(StreakSheet), findsOneWidget);
    expect(find.text('DAY STREAK'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await settle();
    expect(find.byType(StreakSheet), findsNothing);

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle();
    expect(find.byType(StreakSheet), findsNothing);
  });
}
