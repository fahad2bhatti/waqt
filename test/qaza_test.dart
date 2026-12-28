import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqt/app/theme/app_theme.dart';
import 'package:waqt/core/storage/prefs.dart';
import 'package:waqt/features/qaza/presentation/screens/qaza_screen.dart';
import 'package:waqt/features/qaza/providers/qaza_provider.dart';

void main() {
  testWidgets('counts qaza prayers and keeps them', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final overrides = [prefsProvider.overrideWithValue(prefs)];
    final container = ProviderContainer(overrides: overrides);
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.dark, home: const QazaScreen()),
      ),
    );

    // Never below zero.
    await tester.tap(find.byIcon(Icons.remove).first);
    expect(container.read(qazaTotalProvider), 0);

    await tester.ensureVisible(find.text('Add missed days'));
    await tester.tap(find.text('Add missed days'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '30');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(container.read(qazaTotalProvider), 180);

    await tester.ensureVisible(find.byIcon(Icons.remove).first);
    await tester.tap(find.byIcon(Icons.remove).first);
    await tester.tap(find.text('Asr'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '5');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // Saving an empty box changes nothing.
    await tester.tap(find.text('Isha'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final reopened = ProviderContainer(overrides: overrides);
    addTearDown(reopened.dispose);
    expect(reopened.read(qazaProvider), {
      'Fajr': 29,
      'Dhuhr': 30,
      'Asr': 5,
      'Maghrib': 30,
      'Isha': 30,
      'Witr': 30,
    });
  });
}
