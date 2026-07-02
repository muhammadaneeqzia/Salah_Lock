import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/navigation/page_transitions.dart';
import 'package:nimazapp/core/navigation/route_names.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/services/app_flow_provider.dart';
import 'package:nimazapp/features/auth/presentation/forgot_password_screen.dart';
import 'package:nimazapp/features/auth/presentation/login_screen.dart';
import 'package:nimazapp/features/auth/presentation/otp_verification_screen.dart';
import 'package:nimazapp/features/auth/presentation/signup_screen.dart';
import 'package:nimazapp/features/auth/presentation/welcome_screen.dart';
import 'package:nimazapp/features/dashboard/presentation/design_system_showcase_screen.dart';
import 'package:nimazapp/features/dashboard/presentation/home_screen.dart';
import 'package:nimazapp/features/lock/presentation/lock_status_screen.dart';
import 'package:nimazapp/features/lock/presentation/lock_permissions_setup_screen.dart';
import 'package:nimazapp/features/lock/presentation/manage_locked_apps_screen.dart';
import 'package:nimazapp/features/lock/presentation/prayer_lock_overlay_screen.dart';
import 'package:nimazapp/features/lock/presentation/verify_prayer_screen.dart';
import 'package:nimazapp/db/lock/providers/lock_providers.dart';
import 'package:nimazapp/features/onboarding/presentation/onboarding_screen.dart';
import 'package:nimazapp/features/permissions/presentation/permissions_flow_screen.dart';
import 'package:nimazapp/features/prayer/presentation/prayer_screen.dart';
import 'package:nimazapp/features/profile/presentation/profile_screen.dart';
import 'package:nimazapp/features/shell/presentation/main_shell_screen.dart';
import 'package:nimazapp/features/splash/presentation/splash_screen.dart';
import 'package:nimazapp/features/streaks/presentation/streaks_screen.dart';
import 'package:nimazapp/features/dhikr/presentation/dhikr_counter_screen.dart';
import 'package:nimazapp/features/insights/presentation/insights_screen.dart';
import 'package:nimazapp/features/qibla/presentation/qibla_compass_screen.dart';
import 'package:nimazapp/features/profile/presentation/notifications_settings_screen.dart';
import 'package:nimazapp/features/profile/presentation/prayer_settings_screen.dart';
import 'package:nimazapp/features/profile/presentation/privacy_screen.dart';
import 'package:nimazapp/features/profile/presentation/edit_profile_screen.dart';
import 'package:nimazapp/features/profile/presentation/help_center_screen.dart';
import 'package:nimazapp/features/mosques/presentation/mosques_near_me_screen.dart';
import 'package:nimazapp/features/calendar/presentation/islamic_calendar_screen.dart';
import 'package:nimazapp/features/history/presentation/prayer_history_screen.dart';
import 'package:nimazapp/features/prayer/presentation/prayer_monthly_screen.dart';
import 'package:nimazapp/features/zakat/presentation/zakat_calculator_screen.dart';
import 'package:nimazapp/features/adhkar/presentation/adhkar_screen.dart';
import 'package:nimazapp/features/asma/presentation/asma_ul_husna_screen.dart';
import 'package:nimazapp/features/dua/presentation/dua_library_screen.dart';
import 'package:nimazapp/features/dua/presentation/saved_duas_screen.dart';
import 'package:nimazapp/features/ramadan/presentation/ramadan_hub_screen.dart';
import 'package:nimazapp/core/navigation/root_navigator_key.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final flow = ref.watch(appFlowProvider);
  final showLockOverlay = ref.watch(shouldShowLockOverlayProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: RoutePaths.splash,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      if (!flow.isHydrated) return null;

      final path = state.matchedLocation;
      final isSplash = path == RoutePaths.splash;
      final isOnboarding = path.startsWith(RoutePaths.onboarding);
      final isAuth = path.startsWith('/auth');
      final isPermissions = path == RoutePaths.permissions;
      final isMain = path.startsWith(RoutePaths.main);
      final isShowcase = path == RoutePaths.designShowcase;
      final isProtectedFeature = path.startsWith('/settings') ||
          path.startsWith('/features') ||
          path.startsWith('/profile');

      if (isSplash || isShowcase) return null;

      // Always allow auth flow screens (login, signup, OTP) without redirect loops.
      if (isAuth) {
        if (flow.isAuthenticated &&
            flow.permissionsComplete &&
            path != RoutePaths.authOtp) {
          return RoutePaths.home;
        }
        return null;
      }

      if (!flow.onboardingComplete && !isOnboarding) {
        return RoutePaths.onboarding;
      }
      if (flow.onboardingComplete && !flow.isAuthenticated) {
        return RoutePaths.authWelcome;
      }
      if (flow.isAuthenticated && !flow.permissionsComplete && !isPermissions) {
        return RoutePaths.permissions;
      }
      if (flow.isAuthenticated &&
          flow.permissionsComplete &&
          (isOnboarding || isPermissions)) {
        return RoutePaths.home;
      }
      if (!flow.isAuthenticated && (isMain || isProtectedFeature)) {
        return RoutePaths.authWelcome;
      }

      final isLockFlow = path.startsWith('/lock');
      if (flow.isAuthenticated &&
          flow.permissionsComplete &&
          showLockOverlay &&
          !isLockFlow) {
        return RoutePaths.lockOverlay;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: RoutePaths.splash,
        name: RouteNames.splash,
        pageBuilder: (context, state) => fadeTransitionPage(
          key: state.pageKey,
          child: const SplashScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.onboarding,
        name: RouteNames.onboarding,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const OnboardingScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.authWelcome,
        name: RouteNames.authWelcome,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const WelcomeScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.authLogin,
        name: RouteNames.authLogin,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.authSignup,
        name: RouteNames.authSignup,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const SignupScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.authForgotPassword,
        name: RouteNames.authForgotPassword,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const ForgotPasswordScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.authOtp,
        name: RouteNames.authOtp,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const OtpVerificationScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.permissions,
        name: RouteNames.permissions,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const PermissionsFlowScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.designShowcase,
        name: RouteNames.designShowcase,
        pageBuilder: (context, state) => fadeTransitionPage(
          key: state.pageKey,
          child: const DesignSystemShowcaseScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.settingsNotifications,
        name: RouteNames.settingsNotifications,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const NotificationsSettingsScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.settingsPrayer,
        name: RouteNames.settingsPrayer,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const PrayerSettingsScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.settingsPrivacy,
        name: RouteNames.settingsPrivacy,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const PrivacyScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.featureDhikr,
        name: RouteNames.featureDhikr,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const DhikrCounterScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.featureInsights,
        name: RouteNames.featureInsights,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const InsightsScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.featureQibla,
        name: RouteNames.featureQibla,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const QiblaCompassScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.profileEdit,
        name: RouteNames.profileEdit,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const EditProfileScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.helpCenter,
        name: RouteNames.helpCenter,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const HelpCenterScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.featureMosques,
        name: RouteNames.featureMosques,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const MosquesNearMeScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.featureCalendar,
        name: RouteNames.featureCalendar,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const IslamicCalendarScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.featurePrayerMonthly,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const PrayerMonthlyScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.featurePrayerHistory,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const PrayerHistoryScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.featureZakat,
        name: RouteNames.featureZakat,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const ZakatCalculatorScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.featureDua,
        name: RouteNames.featureDua,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const DuaLibraryScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.featureSavedDuas,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const SavedDuasScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.featureAdhkar,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const AdhkarScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.featureRamadan,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const RamadanHubScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.featureAsma,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const AsmaUlHusnaScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.lockOverlay,
        pageBuilder: (context, state) => fadeTransitionPage(
          key: state.pageKey,
          child: const PrayerLockOverlayScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.lockVerifyPrayer,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const VerifyPrayerScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.lockSetupPermissions,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const LockPermissionsSetupScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.lockManageApps,
        pageBuilder: (context, state) => slideFadeTransitionPage(
          key: state.pageKey,
          child: const ManageLockedAppsScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.main,
        redirect: (context, state) => RoutePaths.home,
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/main/home',
                name: RouteNames.home,
                pageBuilder: (context, state) => fadeTransitionPage(
                  key: state.pageKey,
                  child: const HomeScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/main/prayer',
                name: RouteNames.prayer,
                pageBuilder: (context, state) => fadeTransitionPage(
                  key: state.pageKey,
                  child: const PrayerScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/main/lock',
                name: RouteNames.lockStatus,
                pageBuilder: (context, state) => fadeTransitionPage(
                  key: state.pageKey,
                  child: const LockStatusScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/main/streaks',
                name: RouteNames.streaks,
                pageBuilder: (context, state) => fadeTransitionPage(
                  key: state.pageKey,
                  child: const StreaksScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/main/profile',
                name: RouteNames.profile,
                pageBuilder: (context, state) => fadeTransitionPage(
                  key: state.pageKey,
                  child: const ProfileScreen(),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
