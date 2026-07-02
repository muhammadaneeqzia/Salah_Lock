import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/db/auth/providers/auth_providers.dart';
import 'package:nimazapp/db/auth/repositories/auth_repository.dart';
import 'package:nimazapp/db/auth/session_bootstrap.dart';
import 'package:nimazapp/db/core/supabase_service.dart';

const _keyOnboarding = 'onboarding_complete';
const _keyAuth = 'is_authenticated';
const _keyPermissions = 'permissions_complete';

class AppFlowState {
  const AppFlowState({
    this.onboardingComplete = false,
    this.isAuthenticated = false,
    this.permissionsComplete = false,
    this.isHydrated = false,
  });

  final bool onboardingComplete;
  final bool isAuthenticated;
  final bool permissionsComplete;
  final bool isHydrated;

  AppFlowState copyWith({
    bool? onboardingComplete,
    bool? isAuthenticated,
    bool? permissionsComplete,
    bool? isHydrated,
  }) {
    return AppFlowState(
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      permissionsComplete: permissionsComplete ?? this.permissionsComplete,
      isHydrated: isHydrated ?? this.isHydrated,
    );
  }

  String get initialRoute {
    if (!onboardingComplete) return RoutePaths.onboarding;
    if (!isAuthenticated) return RoutePaths.authWelcome;
    if (!permissionsComplete) return RoutePaths.permissions;
    return RoutePaths.home;
  }
}

class AppFlowNotifier extends StateNotifier<AppFlowState> {
  AppFlowNotifier(this._auth, this._ref, {bool autoStart = true})
      : super(const AppFlowState()) {
    if (autoStart) {
      _hydrate();
      _listenAuth();
    }
  }

  final AuthRepository _auth;
  final Ref _ref;
  StreamSubscription<AuthState>? _authSub;

  Future<void> _hydrate() async {
    await SupabaseService.restorePersistedSession();
    final prefs = await SharedPreferences.getInstance();
    final hasSession = _auth.hasSession;

    final onboarding = prefs.getBool(_keyOnboarding) ?? false;
    final permissions = prefs.getBool(_keyPermissions) ?? false;

    if (hasSession) {
      await prefs.setBool(_keyAuth, true);
    } else if (prefs.getBool(_keyAuth) ?? false) {
      await prefs.setBool(_keyAuth, false);
    }

    state = AppFlowState(
      onboardingComplete: onboarding,
      isAuthenticated: hasSession,
      permissionsComplete: permissions,
      isHydrated: true,
    );

    if (hasSession) {
      unawaited(bootstrapAuthenticatedUser(_ref));
    }
  }

  void _listenAuth() {
    _authSub?.cancel();
    _authSub = SupabaseService.authStateChanges.listen((data) async {
      final prefs = await SharedPreferences.getInstance();

      if (data.event == AuthChangeEvent.signedOut) {
        await prefs.setBool(_keyAuth, false);
        state = state.copyWith(isAuthenticated: false);
        return;
      }

      if (data.session != null) {
        await prefs.setBool(_keyAuth, true);
        final wasAuth = state.isAuthenticated;
        state = state.copyWith(isAuthenticated: true);
        if (!wasAuth) {
          unawaited(bootstrapAuthenticatedUser(_ref));
        }
      }
    });
  }

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboarding, true);
    state = state.copyWith(onboardingComplete: true);
  }

  Future<void> signIn() async {
    if (!_auth.hasSession) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyAuth, true);
    state = state.copyWith(isAuthenticated: true);
    await bootstrapAuthenticatedUser(_ref);
  }

  Future<void> completePermissions() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyPermissions, true);
    state = state.copyWith(permissionsComplete: true);
  }

  Future<void> signOut() async {
    await _auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyAuth, false);
    await prefs.setBool(_keyPermissions, false);
    state = state.copyWith(isAuthenticated: false, permissionsComplete: false);
  }

  Future<void> resetForDemo() async {
    await _auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    state = const AppFlowState(isHydrated: true);
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}

/// Navigate after login/signup — home if permissions already done.
void navigateAfterAuth(GoRouter router, AppFlowState flow) {
  router.go(
    flow.permissionsComplete ? RoutePaths.home : RoutePaths.permissions,
  );
}

final appFlowProvider =
    StateNotifierProvider<AppFlowNotifier, AppFlowState>((ref) {
  final notifier = AppFlowNotifier(ref.watch(authRepositoryProvider), ref);
  ref.onDispose(notifier.dispose);
  return notifier;
});
