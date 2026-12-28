import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:waqt/core/config/features.dart';
import 'package:waqt/app/theme/app_colors.dart';
import 'package:waqt/app/theme/app_text.dart';
import 'package:waqt/core/utils/time_format.dart';
import 'package:waqt/core/utils/translations.dart';
import 'package:waqt/core/widgets/app_page.dart';
import 'package:waqt/core/widgets/app_row.dart';
import 'package:waqt/features/health_check/providers/health_check_provider.dart';
import 'package:waqt/features/onboarding/data/alert_permissions.dart';
import 'package:waqt/features/home/presentation/widgets/next_prayer_card.dart';
import 'package:waqt/features/home/presentation/widgets/prayer_mode_status_card.dart';
import 'package:waqt/features/home/presentation/widgets/prayer_row.dart';
import 'package:waqt/features/home/providers/home_provider.dart';
import 'package:waqt/features/prayer_mode/providers/blocked_apps_provider.dart';
import 'package:waqt/features/prayer_times/providers/city_provider.dart';
import 'package:waqt/features/prayer_times/providers/prayer_times_provider.dart';
import 'package:waqt/features/tracking/providers/prayer_log_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(nowProvider).value ?? DateTime.now();
    final next = ref.watch(nextPrayerProvider);
    final day = ref.watch(prayerDayProvider);
    final prayers = ref.watch(prayerEntriesProvider(day));
    final city = ref.watch(cityProvider);
    final appCount = ref.watch(blockedAppsProvider).length;
    final log = ref.read(prayerLogProvider.notifier);
    final t = ref.watch(translationProvider);
    final alerts = ref.watch(permissionsProvider).value;
    final alertsOff = alerts != null && nextMissingAlert(alerts) != null;

    return AppPage(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(city.name, style: AppText.body),
            Text(
              formatDate(context, 'd MMMM y', now),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        if (alertsOff)
          AppRow(
            label: t('alerts_off'),
            value: t('fix'),
            valueColor: AppColors.gold,
            onTap: () => context.push('/health-check'),
          ),
        NextPrayerCard(
          title: t('next_prayer'),
          name: t(next.name),
          time: formatTime(next.time),
          countdown: formatCountdown(next.time.difference(now), t),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            // After midnight these are still last evening's prayers.
            if (day != ref.watch(todayProvider))
              Text(
                formatDate(context, 'EEEE d MMMM', day),
                style: AppText.caption,
              ),
            for (final prayer in prayers)
              PrayerRow(
                entry: prayer,
                onTap: prayer.started ? () => log.toggle(prayer.logKey) : null,
              ),
          ],
        ),
        if (kPrayerModeEnabled) PrayerModeStatusCard(appCount: appCount),
      ],
    );
  }
}
