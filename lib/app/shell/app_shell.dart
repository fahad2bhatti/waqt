import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:waqt/core/storage/prefs.dart';
import 'package:waqt/core/utils/translations.dart';
import 'package:waqt/features/azan/providers/azan_bridge.dart';
import 'package:waqt/features/azan/providers/azan_playback_provider.dart';
import 'package:waqt/features/prayer_times/providers/prayer_times_provider.dart';
import 'package:waqt/features/tracking/presentation/widgets/streak_sheet.dart';
import 'package:waqt/features/tracking/providers/prayer_log_provider.dart';
import 'package:waqt/features/tracking/providers/streak_provider.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onOpen);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onOpen());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _onOpen() {
    _celebrateStreak();
    unawaited(_offerUpdate());
  }

  /// Nothing comes up over an Azan or another screen; it then waits for the
  /// next open.
  bool get _free =>
      mounted &&
      !ref.read(azanPlaybackProvider).active &&
      (ModalRoute.of(context)?.isCurrent ?? false);

  /// At most once a day, so that "No thanks" is respected.
  Future<void> _offerUpdate() async {
    final prefs = ref.read(prefsProvider);
    final today = dayKey(DateTime.now());
    if (!_free || prefs.getString(PrefKeys.updateAsked) == today) return;
    if (await AzanBridge.askForUpdate()) {
      await prefs.setString(PrefKeys.updateAsked, today);
    }
  }

  void _celebrateStreak() {
    if (!_free) return;
    // The clock provider can still hold yesterday right after a resume.
    final now = DateTime.now();
    final fajr = ref
        .read(dayPrayersProvider(DateTime(now.year, now.month, now.day)))
        .first
        .time;
    final today = prayerDayAt(now, fajr);
    final prefs = ref.read(prefsProvider);
    final streak = streakToCelebrate(
      ref.read(prayerLogProvider),
      today,
      prefs.getString(PrefKeys.streakShown),
    );
    if (streak == null) return;
    prefs.setString(PrefKeys.streakShown, dayKey(today));
    showStreakSheet(context, streak);
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(translationProvider);
    // "I prayed" taps on a notification reach the log just after a resume.
    ref.listen(prayerLogProvider, (_, _) => _celebrateStreak());

    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.navigationShell.currentIndex,
        onDestinationSelected: (index) => widget.navigationShell.goBranch(
          index,
          initialLocation: index == widget.navigationShell.currentIndex,
        ),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: t('home_title'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month),
            label: t('nav_calendar'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.bar_chart_outlined),
            selectedIcon: const Icon(Icons.bar_chart),
            label: t('nav_stats'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: t('settings'),
          ),
        ],
      ),
    );
  }
}
