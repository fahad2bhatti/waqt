import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqt/app/theme/app_colors.dart';
import 'package:waqt/app/theme/app_text.dart';
import 'package:waqt/core/storage/prefs.dart';
import 'package:waqt/core/utils/translations.dart';
import 'package:waqt/features/prayer_mode/providers/blocked_apps_provider.dart';
import 'package:waqt/features/prayer_times/providers/city_provider.dart';
import 'package:waqt/features/qaza/providers/qaza_provider.dart';
import 'package:waqt/features/ramadan/providers/ramadan_settings_provider.dart';
import 'package:waqt/features/settings/providers/adjustments_provider.dart';
import 'package:waqt/features/settings/providers/calculation_provider.dart';
import 'package:waqt/features/settings/providers/azan_sound_provider.dart';
import 'package:waqt/features/settings/providers/language_provider.dart';
import 'package:waqt/features/tracking/providers/prayer_log_provider.dart';

/// Shows the "Delete all data?" dialog. Returns true if the user confirmed.
Future<bool> confirmDeleteAllData(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => const _DeleteDataDialog(),
  );
  return confirmed ?? false;
}

/// Wipes everything stored on the device and resets in-memory state.
Future<void> deleteAllData(WidgetRef ref) async {
  await ref.read(prefsProvider).clear();

  const azanChannel = MethodChannel('com.fahadapps.waqt/azan');
  try {
    await azanChannel.invokeMethod('cancelAll');
  } catch (e) {
    debugPrint('Error cancelling alarms during data deletion: $e');
  }

  try {
    await azanChannel.invokeMethod('stopBlocker');
  } catch (e) {
    debugPrint('Error stopping blocker during data deletion: $e');
  }

  ref
    ..invalidate(cityProvider)
    ..invalidate(adjustmentsProvider)
    ..invalidate(calcMethodProvider)
    ..invalidate(asrProvider)
    ..invalidate(azanSoundProvider)
    ..invalidate(ramadanSettingsProvider)
    ..invalidate(languageProvider)
    ..invalidate(blockedAppsProvider)
    ..invalidate(qazaProvider)
    ..invalidate(prayerLogProvider);
}

class _DeleteDataDialog extends ConsumerWidget {
  const _DeleteDataDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(translationProvider);

    return Dialog(
      backgroundColor: AppColors.card,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              t('delete_title'),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(t('delete_body'), style: AppText.body),
            const SizedBox(height: 4),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: AppColors.background,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(t('delete')),
            ),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(t('cancel')),
            ),
          ],
        ),
      ),
    );
  }
}
