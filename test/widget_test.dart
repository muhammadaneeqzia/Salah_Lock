import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/services/app_flow_provider.dart';
import 'package:nimazapp/db/auth/providers/auth_providers.dart';
import 'package:nimazapp/db/core/supabase_config.dart';
import 'package:nimazapp/features/splash/presentation/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );
  });

  testWidgets('Splash screen shows SalahLock title', (WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const SplashScreen(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appFlowProvider.overrideWith((ref) {
            return AppFlowNotifier(
              ref.watch(authRepositoryProvider),
              ref,
              autoStart: false,
            )..state = const AppFlowState(isHydrated: true);
          }),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();

    expect(find.text('SalahLock'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
  });
}
