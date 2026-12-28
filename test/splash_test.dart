import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqt/app/app.dart';
import 'package:waqt/core/storage/prefs.dart';
import 'package:waqt/core/widgets/waqt_mark.dart';
import 'package:waqt/features/legal/presentation/screens/agreement_screen.dart';

void main() {
  testWidgets('Splash mark becomes the W, letters follow, then the app opens', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: const WaqtApp(),
      ),
    );
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 100));
    final centre = tester.getCenter(find.byType(Scaffold)).dx;
    expect(tester.getCenter(find.byType(WaqtMark)).dx, closeTo(centre, 1));
    expect(tester.getSize(find.byType(WaqtMark)).width, 114);

    double shown(String letter) => tester
        .widget<Opacity>(
          find
              .ancestor(of: find.text(letter), matching: find.byType(Opacity))
              .first,
        )
        .opacity;
    await tester.pump(const Duration(milliseconds: 700));
    expect(shown('a'), 1);
    expect(shown('t'), 0);

    await tester.pump(const Duration(milliseconds: 500));
    expect(shown('t'), 1);
    expect(tester.getCenter(find.byType(WaqtMark)).dx, lessThan(centre - 20));

    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.byType(AgreementScreen), findsOneWidget);
  });
}
