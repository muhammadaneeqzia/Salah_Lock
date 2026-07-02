import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/services/app_flow_provider.dart';
import 'package:nimazapp/core/services/user_preferences_provider.dart';
import 'package:nimazapp/db/auth/auth_errors.dart';
import 'package:nimazapp/db/auth/providers/auth_providers.dart';
import 'package:nimazapp/db/auth/providers/user_profile_provider.dart';
import 'package:nimazapp/core/navigation/app_router.dart';
import 'package:nimazapp/core/widgets/auth/auth_switch_link.dart';
import 'package:nimazapp/core/widgets/auth/login_options_row.dart';
import 'package:nimazapp/core/widgets/buttons/primary_button.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/feedback/app_snackbar.dart';
import 'package:nimazapp/core/widgets/inputs/custom_text_field.dart';
import 'package:nimazapp/core/widgets/layouts/auth_scaffold.dart';
import 'package:nimazapp/core/widgets/primitives/themed_icon.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSavedEmail());
  }

  Future<void> _loadSavedEmail() async {
    final remember = ref.read(userPreferencesProvider).rememberMe;
    if (!remember || !mounted) return;
    final saved = await ref.read(userProfileProvider.notifier).getSavedLoginEmail();
    if (saved != null && saved.isNotEmpty && mounted) {
      _emailController.text = saved;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final auth = ref.read(authRepositoryProvider);

    try {
      await auth.signIn(email: email, password: password);

      if (ref.read(userPreferencesProvider).rememberMe) {
        await ref.read(userProfileProvider.notifier).saveLoginEmail(email);
      } else {
        await ref.read(userProfileProvider.notifier).clearSavedLoginEmail();
      }

      await ref.read(appFlowProvider.notifier).signIn();

      if (!mounted) return;
      navigateAfterAuth(
        ref.read(routerProvider),
        ref.read(appFlowProvider),
      );
    } catch (e) {
      if (mounted) {
        AppSnackBar.show(
          context,
          message: authErrorMessage(e),
          type: AppSnackBarType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rememberMe = ref.watch(userPreferencesProvider).rememberMe;

    return AuthScaffold(
      showLogo: true,
      title: 'Welcome back',
      subtitle: 'Sign in to continue your journey',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PremiumCard(
              child: Column(
                children: [
                  CustomTextField(
                    controller: _emailController,
                    label: 'Email',
                    hint: 'you@example.com',
                    keyboardType: TextInputType.emailAddress,
                    prefixIconData: Icons.email_outlined,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Enter your email';
                      if (!v.contains('@')) return 'Enter a valid email';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextField(
                    controller: _passwordController,
                    label: 'Password',
                    obscureText: _obscure,
                    prefixIconData: Icons.lock_outline,
                    suffixIcon: IconButton(
                      icon: ThemedIcon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 22,
                        muted: true,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                    validator: (v) => v == null || v.length < 6
                        ? 'Password must be at least 6 characters'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  LoginOptionsRow(
                    rememberMe: rememberMe,
                    onRememberChanged: (v) =>
                        ref.read(userPreferencesProvider.notifier).setRememberMe(v),
                    onForgotPassword: () =>
                        context.push(RoutePaths.authForgotPassword),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Log in',
              isLoading: _isLoading,
              onPressed: _login,
            ),
            AuthSwitchLink(
              prompt: "Don't have an account?",
              actionLabel: 'Sign up',
              onTap: () => context.go(RoutePaths.authSignup),
            ),
          ],
        ),
      ),
    );
  }
}
