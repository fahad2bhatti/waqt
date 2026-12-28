import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqt/app/theme/app_text.dart';
import 'package:waqt/core/utils/translations.dart';
import 'package:waqt/core/widgets/app_page.dart';
import 'package:waqt/core/widgets/step_row.dart';
import 'package:waqt/features/prayer_times/providers/prayer_times_provider.dart';
import 'package:waqt/features/ramadan/data/hijri.dart';
import 'package:waqt/features/ramadan/providers/ramadan_settings_provider.dart';

class RamadanSettingsScreen extends ConsumerWidget {
  const RamadanSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(translationProvider);
    final settings = ref.watch(ramadanSettingsProvider);
    final notifier = ref.read(ramadanSettingsProvider.notifier);
    final adjust = settings.hijriAdjust;
    final today = toHijri(ref.watch(todayProvider), adjust: adjust);

    return Scaffold(
      appBar: AppBar(),
      body: AppPage(
        children: [
          Text(t('ramadan'), style: AppText.title),
          Column(
            spacing: 8,
            children: [
              StepRow(
                label: t('before_sehri_ends'),
                value: '${settings.sehriMinutes} ${t('min_short')}',
                changed: true,
                onMinus: () => notifier.changeSehriMinutes(-5),
                onPlus: () => notifier.changeSehriMinutes(5),
              ),
              StepRow(
                label: t('before_iftar'),
                value: '${settings.iftarMinutes} ${t('min_short')}',
                changed: true,
                onMinus: () => notifier.changeIftarMinutes(-5),
                onPlus: () => notifier.changeIftarMinutes(5),
              ),
              StepRow(
                label: t('hijri_date'),
                value: '${today.day} ${t('hijri_${today.month}')}',
                changed: true,
                onMinus: () => notifier.changeHijri(-1),
                onPlus: () => notifier.changeHijri(1),
              ),
            ],
          ),
          Text(t('hijri_adjust_desc'), style: AppText.body),
        ],
      ),
    );
  }
}
