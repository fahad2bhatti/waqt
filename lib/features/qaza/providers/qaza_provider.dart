import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqt/core/storage/prefs.dart';

/// Missed prayers still to make up, counted by hand.
class QazaNotifier extends Notifier<Map<String, int>> {
  static const max = 99999;
  static const _none = {
    'Fajr': 0,
    'Dhuhr': 0,
    'Asr': 0,
    'Maghrib': 0,
    'Isha': 0,
    'Witr': 0,
  };

  @override
  Map<String, int> build() {
    final saved = ref.read(prefsProvider).getString(PrefKeys.qaza);
    if (saved == null) return {..._none};
    return {..._none, ...Map<String, int>.from(jsonDecode(saved) as Map)};
  }

  void change(String prayer, int delta) =>
      _save({...state, prayer: state[prayer]! + delta});

  void set(String prayer, int count) => _save({...state, prayer: count});

  void addDays(int days) => _save({
    for (final MapEntry(:key, :value) in state.entries) key: value + days,
  });

  void _save(Map<String, int> counts) {
    state = {
      for (final MapEntry(:key, :value) in counts.entries)
        key: value.clamp(0, max),
    };
    ref.read(prefsProvider).setString(PrefKeys.qaza, jsonEncode(state));
  }
}

final qazaProvider = NotifierProvider<QazaNotifier, Map<String, int>>(
  QazaNotifier.new,
);

final qazaTotalProvider = Provider<int>(
  (ref) => ref.watch(qazaProvider).values.fold(0, (sum, count) => sum + count),
);
