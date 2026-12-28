import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:waqt/app/theme/app_colors.dart';
import 'package:waqt/app/theme/app_text.dart';
import 'package:waqt/core/utils/time_format.dart';
import 'package:waqt/core/utils/translations.dart';
import 'package:waqt/core/widgets/app_page.dart';
import 'package:waqt/core/widgets/smooth_switch_row.dart';
import 'package:waqt/features/prayer_times/providers/city_provider.dart';
import 'package:waqt/features/prayer_times/providers/prayer_times_provider.dart';
import 'package:waqt/features/ramadan/data/hijri.dart';
import 'package:waqt/features/ramadan/data/ramadan_line.dart';
import 'package:waqt/features/ramadan/presentation/widgets/sky_card.dart';
import 'package:waqt/features/ramadan/providers/ramadan_settings_provider.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  /// The tapped day; null follows today.
  DateTime? _picked;

  /// Months from the current Hijri month.
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(translationProvider);
    final settings = ref.watch(ramadanSettingsProvider);
    final notifier = ref.read(ramadanSettingsProvider.notifier);
    final today = ref.watch(todayProvider);
    final day = _picked ?? today;
    final hijri = toHijri(day, adjust: settings.hijriAdjust);

    return AppPage(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(
              '${hijri.day} ${t('hijri_${hijri.month}')}',
              style: AppText.title,
            ),
            Text(
              '${DateFormat('EEEE d MMMM').format(day)} · '
              '${ref.watch(cityProvider).name}',
              style: AppText.body,
            ),
          ],
        ),
        _sky(t, settings, today, day, hijri),
        if (alarmsOpen(today, adjust: settings.hijriAdjust))
          Material(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                SmoothSwitchRow(
                  label: t('sehri_alarm'),
                  detail: t(
                    'sehri_alarm_desc',
                  ).replaceAll('{m}', '${settings.sehriMinutes}'),
                  value: settings.sehriOn,
                  onChanged: notifier.setSehri,
                ),
                const Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: AppColors.line,
                ),
                SmoothSwitchRow(
                  label: t('iftar_reminder'),
                  detail: t(
                    'iftar_reminder_desc',
                  ).replaceAll('{m}', '${settings.iftarMinutes}'),
                  value: settings.iftarOn,
                  onChanged: notifier.setIftar,
                ),
              ],
            ),
          )
        else
          _ComingSoon(
            title: t('ramadan_alarms'),
            detail: t('opens_on').replaceAll(
              '{date}',
              DateFormat('d MMMM').format(
                DateTime(
                  today.year,
                  today.month,
                  today.day +
                      daysToRamadan(today, adjust: settings.hijriAdjust) -
                      1,
                ),
              ),
            ),
            badge: t('coming_soon'),
          ),
        _month(t, settings.hijriAdjust, today, day),
      ],
    );
  }

  Widget _sky(
    String Function(String) t,
    RamadanSettings settings,
    DateTime today,
    DateTime day,
    HijriDate hijri,
  ) {
    final now = ref.watch(nowProvider).value ?? DateTime.now();
    final isToday = day == today;
    final fasting = hijri.month == ramadan;
    final times = ref.watch(prayerTimesProvider(day));
    final fajr = times.fajr.toLocal();
    final dhuhr = times.dhuhr.toLocal();
    final asr = times.asr.toLocal();
    final maghrib = times.maghrib.toLocal();
    final length = maghrib.difference(fajr).inSeconds;
    double at(DateTime time) => time.difference(fajr).inSeconds / length;

    final startLabel = t(fasting ? 'sehri_ends' : 'Fajr');
    final endLabel = t(fasting ? 'iftar' : 'Maghrib');

    final String countLabel;
    final int minutes;
    final String line;
    if (isToday) {
      final tomorrow = DateTime(day.year, day.month, day.day + 1);
      final beforeFajr = now.isBefore(fajr);
      final nextFajr = beforeFajr
          ? fajr
          : ref.watch(prayerTimesProvider(tomorrow)).fajr.toLocal();
      final target = !beforeFajr && now.isBefore(maghrib) ? maghrib : nextFajr;
      minutes = minutesUntil(target, now);
      countLabel = t(
        'time_until',
      ).replaceAll('{name}', target == maghrib ? endLabel : startLabel);
      final fastAhead =
          beforeFajr ||
          toHijri(tomorrow, adjust: settings.hijriAdjust).month == ramadan;
      line = fasting
          ? ramadanLine(
              now: now,
              fajr: fajr,
              dhuhr: dhuhr,
              asr: asr,
              maghrib: maghrib,
              isha: times.isha.toLocal(),
              sehriAlarm: settings.sehriOn && fastAhead
                  ? nextFajr.subtract(Duration(minutes: settings.sehriMinutes))
                  : null,
            )
          : _days(
              daysToRamadan(today, adjust: settings.hijriAdjust),
              'Ramadan',
            );
    } else {
      minutes = minutesUntil(maghrib, fajr);
      countLabel = t(fasting ? 'fast_length' : 'fajr_to_maghrib');
      final away = dayDifference(today, day);
      line = switch (away) {
        1 => 'Tomorrow',
        -1 => 'Yesterday',
        > 0 => 'In $away days',
        _ => '${-away} days ago',
      };
    }

    return SkyCard(
      sun: isToday ? at(now) : 0.5,
      marks: [
        if (isToday) ...[
          (
            name: t(day.weekday == DateTime.friday ? 'jummah' : 'Dhuhr'),
            at: at(dhuhr),
            done: !now.isBefore(dhuhr),
          ),
          (name: t('Asr'), at: at(asr), done: !now.isBefore(asr)),
        ],
      ],
      countLabel: countLabel,
      minutes: minutes,
      line: line,
      start: (startLabel, formatTime(fajr)),
      end: (endLabel, formatTime(maghrib)),
    );
  }

  String _days(int days, String name) =>
      days == 1 ? '$name is tomorrow' : '$name in $days days';

  Widget _month(
    String Function(String) t,
    int adjust,
    DateTime today,
    DateTime day,
  ) {
    final current = toHijri(today, adjust: adjust);
    final index = current.month - 1 + _offset;
    final year = current.year + (index / 12).floor();
    final month = index % 12 + 1;
    final first = fromHijri(year, month, 1, adjust: adjust);

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: t('previous_month'),
              onPressed: () => setState(() => _offset--),
              icon: const Icon(Icons.chevron_left),
              color: AppColors.textMuted,
            ),
            Expanded(
              child: Text(
                '${t('hijri_$month')} $year',
                textAlign: TextAlign.center,
                style: AppText.rowLabel,
              ),
            ),
            IconButton(
              tooltip: t('next_month'),
              onPressed: () => setState(() => _offset++),
              icon: const Icon(Icons.chevron_right),
              color: AppColors.textMuted,
            ),
          ],
        ),
        Row(
          children: [
            for (final letter in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
              Expanded(
                child: Center(child: Text(letter, style: AppText.caption)),
              ),
          ],
        ),
        const SizedBox(height: 4),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (var i = 1; i < first.weekday; i++) const SizedBox.shrink(),
            for (var d = 1; d <= hijriMonthLength(year, month); d++)
              _Day(
                number: d,
                label: '$d ${t('hijri_$month')}',
                today: fromHijri(year, month, d, adjust: adjust) == today,
                selected: fromHijri(year, month, d, adjust: adjust) == day,
                onTap: () {
                  final tapped = fromHijri(year, month, d, adjust: adjust);
                  setState(() => _picked = tapped == today ? null : tapped);
                },
              ),
          ],
        ),
      ],
    );
  }
}

/// Stands in for the alarm switches until Ramadan.
class _ComingSoon extends StatelessWidget {
  const _ComingSoon({
    required this.title,
    required this.detail,
    required this.badge,
  });

  final String title;
  final String detail;
  final String badge;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      spacing: 4,
      children: [
        Text(badge, style: AppText.rowLabel.copyWith(color: AppColors.gold)),
        Text(title, textAlign: TextAlign.center, style: AppText.rowLabel),
        Text(detail, textAlign: TextAlign.center, style: AppText.caption),
      ],
    ),
  );
}

class _Day extends StatelessWidget {
  const _Day({
    required this.number,
    required this.label,
    required this.today,
    required this.selected,
    required this.onTap,
  });

  final int number;
  final String label;
  final bool today;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    child: InkResponse(
      onTap: onTap,
      radius: 22,
      child: Center(
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.gold
                : AppColors.gold.withValues(alpha: 0),
            shape: BoxShape.circle,
          ),
          child: Text(
            '$number',
            style: TextStyle(
              fontSize: 15,
              fontWeight: today || selected ? FontWeight.w600 : FontWeight.w400,
              color: selected
                  ? AppColors.background
                  : today
                  ? AppColors.gold
                  : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    ),
  );
}
