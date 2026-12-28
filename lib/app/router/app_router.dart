import 'package:go_router/go_router.dart';
import 'package:waqt/app/shell/app_shell.dart';
import 'package:waqt/core/legal/legal_text.dart';
import 'package:waqt/features/azan/presentation/screens/azan_screen.dart';
import 'package:waqt/features/health_check/presentation/screens/azan_help_screen.dart';
import 'package:waqt/features/health_check/presentation/screens/health_check_screen.dart';
import 'package:waqt/features/home/presentation/screens/home_screen.dart';
import 'package:waqt/features/legal/presentation/screens/agreement_screen.dart';
import 'package:waqt/features/legal/presentation/screens/legal_doc_screen.dart';
import 'package:waqt/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:waqt/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:waqt/features/prayer_mode/presentation/screens/app_picker_screen.dart';
import 'package:waqt/features/prayer_mode/presentation/screens/overlay_preview_screen.dart';
import 'package:waqt/features/prayer_mode/presentation/screens/prayer_mode_screen.dart';
import 'package:waqt/features/prayer_times/presentation/screens/city_search_screen.dart';
import 'package:waqt/features/prayer_times/presentation/screens/times_screen.dart';
import 'package:waqt/features/qaza/presentation/screens/qaza_screen.dart';
import 'package:waqt/features/qibla/presentation/screens/qibla_screen.dart';
import 'package:waqt/features/ramadan/presentation/screens/calendar_screen.dart';
import 'package:waqt/features/ramadan/presentation/screens/ramadan_settings_screen.dart';
import 'package:waqt/features/settings/presentation/screens/about_screen.dart';
import 'package:waqt/features/settings/presentation/screens/adjustments_screen.dart';
import 'package:waqt/features/settings/presentation/screens/calculation_screen.dart';
import 'package:waqt/features/settings/presentation/screens/country_selection_screen.dart';
import 'package:waqt/features/settings/presentation/screens/language_screen.dart';
import 'package:waqt/features/settings/presentation/screens/settings_screen.dart';
import 'package:waqt/features/settings/presentation/screens/alarm_settings_screen.dart';
import 'package:waqt/features/stats/presentation/screens/stats_screen.dart';
import 'package:waqt/features/tracking/presentation/screens/prayer_log_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
    GoRoute(path: '/agreement', builder: (_, _) => const AgreementScreen()),
    GoRoute(
      path: '/terms',
      builder: (_, _) =>
          const LegalDocScreen(title: 'Terms & Conditions', text: termsText),
    ),
    GoRoute(
      path: '/privacy',
      builder: (_, _) =>
          const LegalDocScreen(title: 'Privacy Policy', text: privacyText),
    ),
    GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
    GoRoute(path: '/azan', builder: (_, _) => const AzanScreen()),
    GoRoute(
      path: '/health-check',
      builder: (_, _) => const HealthCheckScreen(),
    ),
    GoRoute(path: '/azan-help', builder: (_, _) => const AzanHelpScreen()),
    GoRoute(path: '/qibla', builder: (_, _) => const QiblaScreen()),
    GoRoute(path: '/mode', builder: (_, _) => const PrayerModeScreen()),
    GoRoute(
      path: '/ramadan-settings',
      builder: (_, _) => const RamadanSettingsScreen(),
    ),
    GoRoute(path: '/apps', builder: (_, _) => const AppPickerScreen()),
    GoRoute(
      path: '/overlay-preview',
      builder: (_, _) => const OverlayPreviewScreen(),
    ),
    GoRoute(path: '/city-search', builder: (_, _) => const CitySearchScreen()),
    GoRoute(path: '/adjustments', builder: (_, _) => const AdjustmentsScreen()),
    GoRoute(
      path: '/alarm-settings',
      builder: (_, _) => const AlarmSettingsScreen(),
    ),
    GoRoute(path: '/calculation', builder: (_, _) => const CalculationScreen()),
    GoRoute(path: '/language', builder: (_, _) => const LanguageScreen()),
    GoRoute(
      path: '/country',
      builder: (_, _) => const CountrySelectionScreen(),
    ),
    GoRoute(path: '/about', builder: (_, _) => const AboutScreen()),
    GoRoute(path: '/qaza', builder: (_, _) => const QazaScreen()),
    GoRoute(path: '/prayer-log', builder: (_, _) => const PrayerLogScreen()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(navigationShell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/times', builder: (_, _) => const TimesScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/calendar',
              builder: (_, _) => const CalendarScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/stats', builder: (_, _) => const StatsScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (_, _) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
