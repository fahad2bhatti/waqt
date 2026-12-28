import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqt/app/app.dart';
import 'package:waqt/app/router/app_router.dart';
import 'package:waqt/core/storage/prefs.dart';
import 'package:waqt/features/prayer_times/providers/prayer_times_provider.dart';

void main() {
  testWidgets('Stats counts up again each time the tab is opened', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      PrefKeys.prayerLog: ['2026-12-27|Fajr', '2026-12-27|Isha'],
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          nowProvider.overrideWithValue(
            AsyncData(DateTime(2026, 12, 28, 0, 1)),
          ),
        ],
        child: const WaqtApp(),
      ),
    );
    appRouter.go('/stats');
    await tester.pumpAndSettle();
    expect(find.text('40%'), findsOneWidget);
    expect(find.text('2/5 prayed'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stats'));
    await tester.pump();
    expect(find.text('0%'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('40%'), findsOneWidget);
  });
}
