import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

final _clock = DateFormat.jm();

/// A date in the app's language.
String formatDate(BuildContext context, String pattern, DateTime date) =>
    DateFormat(
      pattern,
      Localizations.localeOf(context).languageCode,
    ).format(date);

String formatTime(DateTime time) => _clock.format(time);

String formatCountdown(Duration remaining, String Function(String) t) {
  final minutes = (remaining.inSeconds / 60).ceil();
  if (minutes < 60) {
    return t('starts_in_min').replaceAll('{m}', '$minutes');
  }
  return t(
    'starts_in_hm',
  ).replaceAll('{h}', '${minutes ~/ 60}').replaceAll('{m}', '${minutes % 60}');
}
