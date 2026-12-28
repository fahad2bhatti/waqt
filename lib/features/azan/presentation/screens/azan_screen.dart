import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:waqt/app/theme/app_colors.dart';
import 'package:waqt/app/theme/app_text.dart';
import 'package:waqt/core/utils/time_format.dart';
import 'package:waqt/core/utils/translations.dart';
import 'package:waqt/features/azan/providers/azan_bridge.dart';
import 'package:waqt/features/azan/providers/azan_playback_provider.dart';
import 'package:waqt/features/prayer_times/providers/prayer_times_provider.dart';
import 'package:waqt/features/tracking/providers/prayer_log_provider.dart';

class AzanScreen extends ConsumerStatefulWidget {
  const AzanScreen({super.key});

  @override
  ConsumerState<AzanScreen> createState() => _AzanScreenState();
}

class _AzanScreenState extends ConsumerState<AzanScreen> {
  @override
  void initState() {
    super.initState();
    azanScreenOpen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !ref.read(azanPlaybackProvider).active) _close();
    });
  }

  @override
  void dispose() {
    azanScreenOpen = false;
    super.dispose();
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
    unawaited(AzanBridge.screenClosed());
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) async {
      if (didPop) return;
      // On the lock screen, back must not reveal the app. Stay on this screen
      // while the Azan is active, so it is still here after unlocking.
      if (ref.read(azanPlaybackProvider).active &&
          await AzanBridge.isLocked()) {
        return;
      }
      if (mounted) _close();
    },
    child: _body(context),
  );

  Widget _body(BuildContext context) {
    final t = ref.watch(translationProvider);
    final azan = ref.watch(azanPlaybackProvider);

    ref.listen(azanPlaybackProvider, (_, next) {
      if (!next.active && mounted) _close();
    });

    final paused = azan.state == 'paused';
    final silent = azan.state == 'silent';
    final notice = azan.state == 'notice';
    final at = DateTime.fromMillisecondsSinceEpoch(azan.millis);
    final time = TimeOfDay.fromDateTime(at).format(context);
    final sehri = azan.name == 'Sehri';
    final fajr = ref
        .watch(prayerTimesProvider(DateTime(at.year, at.month, at.day)))
        .fajr
        .toLocal();
    final status = sehri
        ? t('sehri_ends_at').replaceAll('{time}', formatTime(fajr))
        : notice
        ? 'Time to pray'
        : silent
        ? 'Your phone is silent'
        : paused
        ? 'Paused'
        : t('azan_playing');

    return Scaffold(
      backgroundColor: AppColors.overlayBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 20,
            children: [
              const Spacer(),
              Text(
                '${t(azan.name)}  $time'.toUpperCase(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.gold,
                ),
              ),
              Text(
                t(sehri ? 'time_for_sehri' : 'prayer_started'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                status,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textMuted,
                ),
              ),
              FilledButton(
                onPressed: () {
                  if (sehri) {
                    AzanBridge.stop();
                    return;
                  }
                  if (azan.name != 'Test') {
                    ref.read(prayerLogProvider.notifier).markPrayed([
                      logKey(
                        DateTime.fromMillisecondsSinceEpoch(azan.millis),
                        azan.name,
                      ),
                    ]);
                  }
                  AzanBridge.prayed();
                },
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(60),
                  textStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(t(sehri ? 'stop_alarm' : 'i_prayed')),
              ),
              if (sehri) ...[
                // A later ring would come after the fast has begun.
                if (fajr.difference(DateTime.now()).inMinutes > 10)
                  OutlinedButton(
                    onPressed: () => AzanBridge.remind(10),
                    child: Text(t('snooze_10')),
                  ),
              ] else if (silent || notice)
                OutlinedButton(
                  onPressed: AzanBridge.stop,
                  child: const Text('Dismiss'),
                )
              else
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: AzanBridge.toggle,
                        child: Text(paused ? 'Resume' : 'Pause'),
                      ),
                    ),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: AzanBridge.stop,
                        child: Text(t('stop_azan')),
                      ),
                    ),
                  ],
                ),
              if (!notice && !sehri)
                _RemindRow(
                  title: t('remind_me_in'),
                  unit: t('min_short'),
                  onSelect: AzanBridge.remind,
                ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _RemindRow extends StatelessWidget {
  const _RemindRow({
    required this.title,
    required this.unit,
    required this.onSelect,
  });

  final String title;
  final String unit;
  final Future<void> Function(int minutes) onSelect;

  // For a quick test, temporarily change the first value to 1.
  static const _options = [10, 20, 30];

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 12,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 6,
          children: [
            const Icon(Icons.snooze, size: 16, color: AppColors.textMuted),
            Text(title, style: AppText.label),
          ],
        ),
        Row(
          spacing: 10,
          children: [
            for (final minutes in _options)
              Expanded(
                child: _RemindChip(
                  minutes: minutes,
                  unit: unit,
                  onTap: () => onSelect(minutes),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _RemindChip extends StatelessWidget {
  const _RemindChip({
    required this.minutes,
    required this.unit,
    required this.onTap,
  });

  final int minutes;
  final String unit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$minutes $unit',
      excludeSemantics: true,
      child: Material(
        color: AppColors.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.line),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$minutes',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.gold,
                  ),
                ),
                Text(unit, style: AppText.caption),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
