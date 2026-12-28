import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqt/core/storage/prefs.dart';
import 'package:waqt/features/prayer_times/providers/city_provider.dart';

typedef RamadanSettings = ({
  bool sehriOn,
  int sehriMinutes,
  bool iftarOn,
  int iftarMinutes,
  int hijriAdjust,
});

// Ramadan usually starts here a day after the calculated date.
const _dayLater = {'PK', 'IN', 'BD'};

class RamadanSettingsNotifier extends Notifier<RamadanSettings> {
  @override
  RamadanSettings build() {
    final prefs = ref.read(prefsProvider);
    final country = ref.watch(selectedCountryProvider)?.code;
    return (
      sehriOn: prefs.getBool(PrefKeys.sehriOn) ?? false,
      sehriMinutes: prefs.getInt(PrefKeys.sehriMinutes) ?? 45,
      iftarOn: prefs.getBool(PrefKeys.iftarOn) ?? false,
      iftarMinutes: prefs.getInt(PrefKeys.iftarMinutes) ?? 10,
      hijriAdjust:
          prefs.getInt(PrefKeys.hijriAdjust) ??
          (_dayLater.contains(country) ? -1 : 0),
    );
  }

  void setSehri(bool on) => _setBool(PrefKeys.sehriOn, on);
  void setIftar(bool on) => _setBool(PrefKeys.iftarOn, on);

  void changeSehriMinutes(int delta) => _setInt(
    PrefKeys.sehriMinutes,
    (state.sehriMinutes + delta).clamp(15, 120),
  );

  void changeIftarMinutes(int delta) =>
      _setInt(PrefKeys.iftarMinutes, (state.iftarMinutes + delta).clamp(5, 60));

  void changeHijri(int delta) =>
      _setInt(PrefKeys.hijriAdjust, (state.hijriAdjust + delta).clamp(-2, 2));

  void _setBool(String key, bool value) {
    ref.read(prefsProvider).setBool(key, value);
    state = build();
  }

  void _setInt(String key, int value) {
    ref.read(prefsProvider).setInt(key, value);
    state = build();
  }
}

final ramadanSettingsProvider =
    NotifierProvider<RamadanSettingsNotifier, RamadanSettings>(
      RamadanSettingsNotifier.new,
    );
