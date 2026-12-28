import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqt/core/storage/prefs.dart';
import 'package:waqt/features/azan/providers/azan_sync_provider.dart';

void main() {
  testWidgets('sends a year of future Azans to native, in order', (
    tester,
  ) async {
    List<Object?>? slots;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('com.fahadapps.waqt/azan'),
      (call) async {
        if (call.method == 'schedule') {
          slots = (call.arguments as Map)['slots'] as List<Object?>;
        }
        return null;
      },
    );
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [prefsProvider.overrideWithValue(prefs)],
    );
    container.read(azanSyncProvider);
    await tester.pump();
    container.dispose();

    final millis = [for (final s in slots!) (s! as Map)['millis'] as int];
    final names = [for (final s in slots!) (s! as Map)['name'] as String];
    // The Sehri alarm is off, so one reminder comes before Ramadan.
    expect(names.where((n) => n == 'Ramadan').length, inInclusiveRange(1, 2));
    expect(names[names.indexOf('Ramadan') - 1], 'Maghrib');
    expect(names, isNot(contains('Sehri')));
    names.remove('Ramadan');
    expect(names.length, inInclusiveRange(364 * 5, 365 * 5));
    expect(millis.first, greaterThan(DateTime.now().millisecondsSinceEpoch));
    expect(millis, orderedEquals([...millis]..sort()));
  });
}
