import 'package:waqt/core/utils/time_format.dart';

int minutesUntil(DateTime target, DateTime now) =>
    (target.difference(now).inSeconds / 60).ceil();

/// What the time means right now, on a day of Ramadan. English in both
/// languages, by choice.
String ramadanLine({
  required DateTime now,
  required DateTime fajr,
  required DateTime dhuhr,
  required DateTime asr,
  required DateTime maghrib,
  required DateTime isha,
  DateTime? sehriAlarm,
}) {
  String until(String name, DateTime time) {
    final minutes = minutesUntil(time, now);
    return minutes < 60
        ? '$name in $minutes min'
        : '$name in ${minutes ~/ 60} h ${minutes % 60} min';
  }

  if (now.isBefore(fajr)) {
    if (sehriAlarm != null && now.isBefore(sehriAlarm)) {
      return 'Sehri alarm at ${formatTime(sehriAlarm)}';
    }
    final left = minutesUntil(fajr, now);
    if (left <= 10) return 'Finish your Sehri';
    return left <= 90 ? 'Time to eat Sehri' : 'Rest before Sehri';
  }
  const soon = Duration(minutes: 20);
  if (now.isBefore(fajr.add(soon))) return 'Fajr time, your fast has begun';
  if (now.isBefore(dhuhr)) {
    return until(now.weekday == DateTime.friday ? 'Jummah' : 'Dhuhr', dhuhr);
  }
  if (now.isBefore(asr)) return until('Asr', asr);
  if (now.isBefore(maghrib.subtract(soon))) return 'Last part of your fast';
  if (now.isBefore(maghrib)) return 'Get ready for Iftar';
  if (now.isBefore(maghrib.add(soon))) return 'Open your fast, then Maghrib';
  if (now.isBefore(isha)) return until('Isha', isha);
  if (sehriAlarm != null) return 'Sehri alarm at ${formatTime(sehriAlarm)}';
  return 'Isha and Taraweeh time';
}
