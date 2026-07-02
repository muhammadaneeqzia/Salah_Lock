import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nimazapp/db/core/supabase_config.dart';

/// Shared Supabase client — used by all `lib/db/*` modules.
abstract final class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
        autoRefreshToken: true,
      ),
    );
    await restorePersistedSession();
  }

  /// Waits for Supabase to load the saved session from device storage.
  static Future<Session?> restorePersistedSession() async {
    final existing = client.auth.currentSession;
    if (existing != null) return existing;

    try {
      final data = await client.auth.onAuthStateChange
          .firstWhere(
            (d) =>
                d.event == AuthChangeEvent.initialSession ||
                d.event == AuthChangeEvent.signedIn ||
                d.event == AuthChangeEvent.tokenRefreshed,
          )
          .timeout(const Duration(seconds: 5));
      return data.session ?? client.auth.currentSession;
    } on TimeoutException {
      return client.auth.currentSession;
    }
  }

  static Stream<AuthState> get authStateChanges =>
      client.auth.onAuthStateChange;

  static bool get hasSession => client.auth.currentSession != null;

  static User? get currentUser => client.auth.currentUser;
}
