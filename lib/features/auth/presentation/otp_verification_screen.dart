import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/navigation/app_router.dart';
import 'package:nimazapp/core/services/app_flow_provider.dart';
import 'package:nimazapp/core/widgets/buttons/primary_button.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/inputs/otp_field.dart';
import 'package:nimazapp/core/widgets/layouts/auth_scaffold.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  ConsumerState<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  bool _isLoading = false;

  Future<void> _verify(String code) async {
    if (code.length < 6) return;
    setState(() => _isLoading = true);
    try {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      await ref.read(appFlowProvider.notifier).signIn();
      if (!mounted) return;
      navigateAfterAuth(
        ref.read(routerProvider),
        ref.read(appFlowProvider),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Verify your email',
      subtitle: 'Enter the 6-digit code we sent you',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PremiumCard(
            child: OtpField(onCompleted: _verify),
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: 'Verify & continue',
            isLoading: _isLoading,
            onPressed: () => _verify('123456'),
          ),
        ],
      ),
    );
  }
}
