import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqt/core/storage/prefs.dart';
import 'package:waqt/features/azan/providers/azan_sync_provider.dart';
import 'package:waqt/features/ramadan/data/hijri.dart';
import 'package:waqt/features/ramadan/data/ramadan_line.dart';

void main() {
  test('1 Ramadan matches Pakistan with its default adjustment', () {
    for (final (year, start) in [
      (1445, DateTime(2024, 3, 12)),
      (1446, DateTime(2025, 3, 2)),
      (1447, DateTime(2026, 2, 19)),
    ]) {
      expect(fromHijri(year, ramadan, 1, adjust: -1), start);
      expect(toHijri(start, adjust: -1), (year: year, month: ramadan, day: 1));
    }
  });

  test('every date converts to Hijri and back, in order', () {
    var previous = toHijri(DateTime(2023, 12, 31));
    for (var i = 0; i < 4000; i++) {
      final date = DateTime(2024, 1, 1 + i);
      final h = toHijri(date);
      expect(fromHijri(h.year, h.month, h.day), date);
      expect(
        h.day == previous.day + 1 ||
            h.day == 1 &&
                previous.day == hijriMonthLength(previous.year, previous.month),
        isTrue,
      );
      previous = h;
    }
  });

  test('days to Ramadan', () {
    final start = fromHijri(1448, ramadan, 1);
    expect(daysToRamadan(DateTime(start.year, start.month, start.day - 1)), 1);
    expect(daysToRamadan(start), greaterThan(350));
  });

  test('fasting alarms open on the eve and close after Ramadan', () {
    final start = fromHijri(1448, ramadan, 1);
    DateTime day(int offset) =>
        DateTime(start.year, start.month, start.day + offset);
    expect(alarmsOpen(day(-2)), isFalse);
    expect(alarmsOpen(day(-1)), isTrue);
    expect(alarmsOpen(day(29)), isTrue);
    expect(alarmsOpen(day(30)), isFalse);
  });

  test('the line follows the day', () {
    String at(int hour, int minute, {DateTime? alarm}) => ramadanLine(
      now: DateTime(2027, 2, 20, hour, minute), // Saturday
      fajr: DateTime(2027, 2, 20, 5, 20),
      dhuhr: DateTime(2027, 2, 20, 12, 15),
      asr: DateTime(2027, 2, 20, 16, 20),
      maghrib: DateTime(2027, 2, 20, 18),
      isha: DateTime(2027, 2, 20, 19, 20),
      sehriAlarm: alarm,
    );
    expect(at(1, 0), 'Rest before Sehri');
    expect(at(4, 40), 'Time to eat Sehri');
    expect(at(5, 15), 'Finish your Sehri');
    expect(at(5, 20), 'Fajr time, your fast has begun');
    expect(at(10, 0), 'Dhuhr in 2 h 15 min');
    expect(at(15, 44), 'Asr in 36 min');
    expect(at(16, 30), 'Last part of your fast');
    expect(at(17, 45), 'Get ready for Iftar');
    expect(at(18, 0), 'Open your fast, then Maghrib');
    expect(at(18, 50), 'Isha in 30 min');
    expect(at(22, 0), 'Isha and Taraweeh time');
    expect(
      at(22, 0, alarm: DateTime(2027, 2, 21, 4, 34)),
      matches(r'^Sehri alarm at 4:34\sAM$'),
    );
  });

  testWidgets('Sehri and Iftar alarms are sent for each fast', (tester) async {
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
    SharedPreferences.setMockInitialValues({
      PrefKeys.sehriOn: true,
      PrefKeys.sehriMinutes: 45,
      PrefKeys.iftarOn: true,
      PrefKeys.iftarMinutes: 10,
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [prefsProvider.overrideWithValue(prefs)],
    );
    container.read(azanSyncProvider);
    await tester.pump();
    container.dispose();

    final names = [for (final s in slots!) (s! as Map)['name'] as String];
    final millis = [for (final s in slots!) (s! as Map)['millis'] as int];
    expect(names, isNot(contains('Ramadan')));
    // A year holds one Ramadan, or parts of two.
    expect(names.where((n) => n == 'Sehri').length, inInclusiveRange(19, 41));
    final sehri = names.indexOf('Sehri');
    expect(names[sehri + 1], 'Fajr');
    expect(millis[sehri + 1] - millis[sehri], 45 * 60000);
    final iftar = names.indexOf('Iftar');
    expect(names[iftar + 1], 'Maghrib');
    expect(millis[iftar + 1] - millis[iftar], 10 * 60000);
  });
}
