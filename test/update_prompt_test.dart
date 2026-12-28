import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqt/app/app.dart';
import 'package:waqt/app/router/app_router.dart';
import 'package:waqt/core/storage/prefs.dart';

void main() {
  testWidgets('an update is offered on opening, at most once a day', (
    tester,
  ) async {
    var asked = 0;
    var available = false;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('com.fahadapps.waqt/azan'),
      (call) async {
        if (call.method != 'askForUpdate') return null;
        asked++;
        return available;
      },
    );
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: const WaqtApp(),
      ),
    );
    appRouter.go('/home');
    await tester.pumpAndSettle();
    expect(asked, 1);

    Future<void> reopen() async {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
    }

    available = true;
    await reopen();
    expect(asked, 2); // nothing was shown before, so it looks again
    await reopen();
    expect(asked, 2);
  });
}
