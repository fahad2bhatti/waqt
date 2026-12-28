import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract final class PrefKeys {
  static const onboarded = 'onboarded';
  static const city = 'city';
  static const country = 'country'; // Play Store country code for default city
  static const adjustments = 'adjustments';
  static const azanSound = 'azan_sound';
  static const differentFajr = 'azan_different_fajr';
  static const language = 'language';
  static const blockedApps = 'blocked_apps';
  static const prayerLog = 'prayer_log';
  static const streakShown = 'streak_shown'; // day the sheet last came up
  static const updateAsked = 'update_asked'; // day Play last offered an update
  static const qaza = 'qaza';
  static const calcMethod = 'calc_method';
  static const asr = 'asr';
  static const sehriOn = 'sehri_on';
  static const sehriMinutes = 'sehri_minutes';
  static const iftarOn = 'iftar_on';
  static const iftarMinutes = 'iftar_minutes';
  static const hijriAdjust = 'hijri_adjust';
  static const termsAccepted = 'terms_accepted';
}

final prefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('prefsProvider must be overridden in main'),
);
