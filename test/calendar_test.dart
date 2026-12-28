import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqt/app/app.dart';
import 'package:waqt/app/router/app_router.dart';
import 'package:waqt/core/storage/prefs.dart';
import 'package:waqt/features/ramadan/presentation/widgets/sky_card.dart';

void main() {
  testWidgets('Calendar comes back to today', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: const WaqtApp(),
      ),
    );
    appRouter.go('/calendar');
    await tester.pumpAndSettle();
    final today = find.text('Today');
    expect(today, findsNothing);
    final clock = find.byType(SkyCard);
    final line = tester.widget<SkyCard>(clock).line;
    // The picked day's date sits over its times.
    final pickedDate = find.textContaining(RegExp('^15 .* · '));

    Future<void> pickAnotherDay() async {
      await tester.ensureVisible(find.byTooltip('Next month'));
      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('15'));
      await tester.tap(find.text('15'));
      await tester.pumpAndSettle();
      expect(today, findsOneWidget);
      expect(pickedDate, findsOneWidget);
      expect(tester.widget<SkyCard>(clock).line, line);
    }

    await pickAnotherDay();
    await tester.ensureVisible(today);
    await tester.tap(today);
    await tester.pumpAndSettle();
    expect(today, findsNothing);
    expect(pickedDate, findsNothing);

    await pickAnotherDay();
    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    expect(today, findsNothing);

    await pickAnotherDay();
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(today, findsNothing);
  });
}
