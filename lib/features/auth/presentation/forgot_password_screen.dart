import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/widgets/auth/auth_switch_link.dart';
import 'package:nimazapp/core/widgets/buttons/primary_button.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/feedback/app_snackbar.dart';
import 'package:nimazapp/core/widgets/inputs/custom_text_field.dart';
import 'package:nimazapp/core/widgets/layouts/auth_scaffold.dart';
import 'package:nimazapp/db/auth/auth_errors.dart';
import 'package:nimazapp/db/auth/providers/auth_providers.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await ref.read(authRepositoryProvider).resetPassword(
            _emailController.text.trim(),
          );
      if (!mounted) return;
      AppSnackBar.show(
        context,
        message: 'Password reset link sent. Check your email.',
        type: AppSnackBarType.success,
      );
      context.go(RoutePaths.authLogin);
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
      title: 'Reset password',
      subtitle: 'We will email you a link to reset your password',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PremiumCard(
              child: CustomTextField(
                controller: _emailController,
                label: 'Email',
                keyboardType: TextInputType.emailAddress,
                prefixIconData: Icons.email_outlined,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Enter your email';
                  if (!v.contains('@')) return 'Enter a valid email';
                  return null;
                },
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Send reset link',
              isLoading: _isLoading,
              onPressed: _submit,
            ),
            AuthSwitchLink(
              prompt: 'Remember your password?',
              actionLabel: 'Log in',
              onTap: () => context.go(RoutePaths.authLogin),
            ),
          ],
        ),
      ),
    );
  }
}
