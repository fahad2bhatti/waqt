import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqt/app/theme/app_colors.dart';
import 'package:waqt/app/theme/app_text.dart';
import 'package:waqt/core/widgets/app_page.dart';
import 'package:waqt/core/widgets/info_card.dart';
import 'package:waqt/core/widgets/month_header.dart';
import 'package:waqt/core/utils/time_format.dart';
import 'package:waqt/core/utils/translations.dart';
import 'package:waqt/features/home/presentation/widgets/prayer_row.dart';
import 'package:waqt/features/home/providers/home_provider.dart';
import 'package:waqt/features/prayer_times/providers/prayer_times_provider.dart';
import 'package:waqt/features/tracking/presentation/widgets/month_calendar.dart';
import 'package:waqt/features/tracking/providers/prayer_log_provider.dart';
import 'package:waqt/features/tracking/providers/streak_provider.dart';

class PrayerLogScreen extends ConsumerStatefulWidget {
  const PrayerLogScreen({super.key});

  @override
  ConsumerState<PrayerLogScreen> createState() => _PrayerLogScreenState();
}

class _PrayerLogScreenState extends ConsumerState<PrayerLogScreen> {
  /// Months back from this one.
  int _back = 0;

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(translationProvider);
    final today = ref.watch(prayerDayProvider);
    final log = ref.watch(prayerLogProvider);
    final streak = ref.watch(streakProvider);
    final month = DateTime(today.year, today.month - _back);

    return Scaffold(
      appBar: AppBar(),
      body: AppPage(
        children: [
          Text(t('prayer_log'), style: AppText.title),
          InfoCard(
            title: '$streak ${t('streak_day')}',
            body: streak == 0 ? t('streak_start') : t('streak_complete'),
          ),
          Column(
            spacing: 8,
            children: [
              MonthHeader(
                title: formatDate(context, 'MMMM y', month),
                onPrevious: () => setState(() => _back++),
                onNext: _back == 0 ? null : () => setState(() => _back--),
              ),
              MonthCalendar(
                month: month,
                today: today,
                log: log,
                onTap: (day) => showModalBottomSheet<void>(
                  context: context,
                  backgroundColor: AppColors.background,
                  isScrollControlled: true,
                  showDragHandle: true,
                  builder: (_) => _DaySheet(day: day),
                ),
              ),
            ],
          ),
          _Legend(
            all: t('legend_all'),
            some: t('legend_some'),
            missed: t('legend_missed'),
          ),
          Text(t('log_hint'), style: AppText.body),
        ],
      ),
    );
  }
}

/// The ticks of one day, to correct later.
class _DaySheet extends ConsumerWidget {
  const _DaySheet({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(
            formatDate(context, 'EEEE d MMMM', day),
            style: AppText.rowLabel,
          ),
          for (final prayer in ref.watch(prayerEntriesProvider(day)))
            PrayerRow(
              entry: prayer,
              onTap: prayer.started
                  ? () => ref
                        .read(prayerLogProvider.notifier)
                        .toggle(prayer.logKey)
                  : null,
            ),
        ],
      ),
    ),
  );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.all, required this.some, required this.missed});

  final String all;
  final String some;
  final String missed;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 16,
      children: [
        _LegendItem(color: AppColors.green, label: all),
        _LegendItem(color: AppColors.gold, label: some),
        _LegendItem(color: AppColors.line, label: missed),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        Text(label, style: AppText.caption),
      ],
    );
  }
}
