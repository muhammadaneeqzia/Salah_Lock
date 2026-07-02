import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/navigation/app_router.dart';
import 'package:nimazapp/core/services/app_flow_provider.dart';
import 'package:nimazapp/db/auth/auth_errors.dart';
import 'package:nimazapp/db/auth/providers/auth_providers.dart';
import 'package:nimazapp/core/widgets/auth/auth_switch_link.dart';
import 'package:nimazapp/core/widgets/buttons/primary_button.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/feedback/app_snackbar.dart';
import 'package:nimazapp/core/widgets/inputs/custom_text_field.dart';
import 'package:nimazapp/core/widgets/layouts/auth_scaffold.dart';
import 'package:nimazapp/core/widgets/primitives/themed_icon.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final auth = ref.read(authRepositoryProvider);

    try {
      final response = await auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        fullName: _nameController.text.trim(),
      );

      final session = response.session;
      if (session != null) {
        await ref.read(appFlowProvider.notifier).signIn();
        if (!mounted) return;
        AppSnackBar.show(
          context,
          message: 'Account created successfully',
          type: AppSnackBarType.success,
        );
        navigateAfterAuth(
          ref.read(routerProvider),
          ref.read(appFlowProvider),
        );
      } else {
        if (!mounted) return;
        AppSnackBar.show(
          context,
          message: 'Check your email to confirm your account, then log in.',
          type: AppSnackBarType.info,
        );
        context.go(RoutePaths.authLogin);
      }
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
    return AuthScaffold(
      showLogo: true,
      title: 'Create account',
      subtitle: 'Start your calm, focused prayer journey',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PremiumCard(
              child: Column(
                children: [
                  CustomTextField(
                    controller: _nameController,
                    label: 'Full name',
                    prefixIconData: Icons.person_outline,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Enter your name' : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextField(
                    controller: _emailController,
                    label: 'Email',
                    keyboardType: TextInputType.emailAddress,
                    prefixIconData: Icons.email_outlined,
                    validator: (v) =>
                        v == null || !v.contains('@') ? 'Enter a valid email' : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextField(
                    controller: _passwordController,
                    label: 'Password',
                    obscureText: _obscurePassword,
                    prefixIconData: Icons.lock_outline,
                    suffixIcon: IconButton(
                      icon: ThemedIcon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 22,
                        muted: true,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                    validator: (v) =>
                        v == null || v.length < 6 ? 'At least 6 characters' : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextField(
                    controller: _confirmController,
                    label: 'Confirm password',
                    obscureText: _obscureConfirm,
                    prefixIconData: Icons.lock_outline,
                    suffixIcon: IconButton(
                      icon: ThemedIcon(
                        _obscureConfirm
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 22,
                        muted: true,
                      ),
                      onPressed: () =>
                          setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                    validator: (v) => v != _passwordController.text
                        ? 'Passwords do not match'
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Create account',
              isLoading: _isLoading,
              onPressed: _signup,
            ),
            AuthSwitchLink(
              prompt: 'Already have an account?',
              actionLabel: 'Log in',
              onTap: () => context.go(RoutePaths.authLogin),
            ),
          ],
        ),
      ),
    );
  }
}
