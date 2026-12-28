typedef HijriDate = ({int year, int month, int day});

const ramadan = 9;
const _epoch = 1948440; // Julian day of 1 Muharram 1

// Tabular calendar. The sighted moon can differ by a day or two, so every
// function takes the user's day adjustment.
int _julianDay(int year, int month, int day) =>
    day +
    (59 * (month - 1) + 1) ~/ 2 +
    (year - 1) * 354 +
    (3 + 11 * year) ~/ 30 +
    _epoch -
    1;

final _unixEpoch = DateTime.utc(1970);
const _unixEpochJulianDay = 2440588;

HijriDate toHijri(DateTime date, {int adjust = 0}) {
  final julian =
      DateTime.utc(
        date.year,
        date.month,
        date.day,
      ).difference(_unixEpoch).inDays +
      _unixEpochJulianDay +
      adjust;
  final year = (30 * (julian - _epoch) + 10646) ~/ 10631;
  var month = 12;
  while (_julianDay(year, month, 1) > julian) {
    month--;
  }
  return (
    year: year,
    month: month,
    day: julian - _julianDay(year, month, 1) + 1,
  );
}

DateTime fromHijri(int year, int month, int day, {int adjust = 0}) => DateTime(
  1970,
  1,
  1 + _julianDay(year, month, day) - adjust - _unixEpochJulianDay,
);

int hijriMonthLength(int year, int month) {
  final next = month == 12
      ? _julianDay(year + 1, 1, 1)
      : _julianDay(year, month + 1, 1);
  return next - _julianDay(year, month, 1);
}

/// Days from [today] to the next 1 Ramadan.
int daysToRamadan(DateTime today, {int adjust = 0}) {
  final hijri = toHijri(today, adjust: adjust);
  final year = hijri.month < ramadan ? hijri.year : hijri.year + 1;
  return dayDifference(today, fromHijri(year, ramadan, 1, adjust: adjust));
}

/// The fasting alarms open the day before Ramadan, in time for the first Sehri.
bool alarmsOpen(DateTime today, {int adjust = 0}) =>
    toHijri(today, adjust: adjust).month == ramadan ||
    daysToRamadan(today, adjust: adjust) == 1;

/// Calendar days between two dates, safe across daylight saving changes.
int dayDifference(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
