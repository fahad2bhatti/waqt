import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:waqt/app/theme/app_colors.dart';
import 'package:waqt/app/theme/app_text.dart';
import 'package:waqt/core/utils/translations.dart';
import 'package:waqt/core/widgets/app_page.dart';
import 'package:waqt/core/widgets/app_row.dart';
import 'package:waqt/features/qaza/providers/qaza_provider.dart';
import 'package:waqt/features/stats/presentation/widgets/week_days_card.dart';
import 'package:waqt/features/stats/presentation/widgets/week_ring.dart';
import 'package:waqt/features/stats/providers/stats_provider.dart';
import 'package:waqt/features/tracking/providers/streak_provider.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen>
    with SingleTickerProviderStateMixin {
  late final _draw = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );
  bool _shown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The tab stays alive when hidden; draw again each time it is shown.
    final shown = TickerMode.valuesOf(context).enabled;
    if (MediaQuery.disableAnimationsOf(context)) {
      _draw.value = 1;
    } else if (shown && !_shown) {
      _draw.forward(from: 0);
    }
    _shown = shown;
  }

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(translationProvider);
    final days = ref.watch(weekBarsProvider);
    final percent = ref.watch(weekPercentProvider);
    final streak = ref.watch(streakProvider);
    final prayers = [
      for (final (name, prayed, due) in ref.watch(perPrayerProvider))
        (t(name), prayed, due),
    ];

    return AppPage(
      children: [
        Text(t('your_week'), style: AppText.title),
        AnimatedBuilder(
          animation: _draw,
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              WeekRing(
                drawn: _draw.value,
                percent: percent,
                doneLabel: t('prayed'),
                prayers: prayers,
              ),
              WeekDaysCard(
                drawn: _draw.value,
                title: t('prayer_log'),
                streak: '$streak ${t('streak_day')}',
                days: days,
                letters: weekdayLetters(t),
                onTap: () => context.push('/prayer-log'),
              ),
            ],
          ),
        ),
        AppRow(
          label: t('qaza'),
          value: '${ref.watch(qazaTotalProvider)}',
          valueColor: AppColors.gold,
          trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
          onTap: () => context.push('/qaza'),
        ),
      ],
    );
  }
}
