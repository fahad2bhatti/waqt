import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqt/app/theme/app_text.dart';
import 'package:waqt/core/utils/translations.dart';
import 'package:waqt/core/widgets/app_page.dart';
import 'package:waqt/core/widgets/step_row.dart';
import 'package:waqt/features/settings/providers/adjustments_provider.dart';

class AdjustmentsScreen extends ConsumerWidget {
  const AdjustmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(translationProvider);
    final adjustments = ref.watch(adjustmentsProvider);
    final notifier = ref.read(adjustmentsProvider.notifier);

    return Scaffold(
      appBar: AppBar(),
      body: AppPage(
        children: [
          Text(t('adjustments'), style: AppText.title),
          Text(t('adjust_desc'), style: AppText.body),
          Column(
            spacing: 8,
            children: [
              for (final MapEntry(:key, :value) in adjustments.entries)
                StepRow(
                  label: t(key),
                  value: '${value > 0 ? '+' : ''}$value ${t('min_short')}',
                  changed: value != 0,
                  onMinus: () => notifier.change(key, -1),
                  onPlus: () => notifier.change(key, 1),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
