import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/inputs/custom_text_field.dart';
import 'package:nimazapp/core/widgets/navigation/sub_page_scaffold.dart';

class ZakatCalculatorScreen extends StatefulWidget {
  const ZakatCalculatorScreen({super.key});

  @override
  State<ZakatCalculatorScreen> createState() => _ZakatCalculatorScreenState();
}

class _ZakatCalculatorScreenState extends State<ZakatCalculatorScreen> {
  final _cashController = TextEditingController();
  final _goldController = TextEditingController();
  final _savingsController = TextEditingController();
  final _debtsController = TextEditingController();

  double get _zakat {
    final cash = double.tryParse(_cashController.text) ?? 0;
    final gold = double.tryParse(_goldController.text) ?? 0;
    final savings = double.tryParse(_savingsController.text) ?? 0;
    final debts = double.tryParse(_debtsController.text) ?? 0;
    final wealth = cash + gold + savings - debts;
    if (wealth <= 0) return 0;
    return wealth * 0.025;
  }

  @override
  void dispose() {
    _cashController.dispose();
    _goldController.dispose();
    _savingsController.dispose();
    _debtsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;

    return SubPageScaffold(
      title: 'Zakat calculator',
      subtitle: 'Estimate 2.5% on eligible wealth (simplified).',
      child: Column(
        children: [
          PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextField(
                  controller: _cashController,
                  label: 'Cash on hand',
                  hint: '0',
                  keyboardType: TextInputType.number,
                  prefixIconData: Icons.payments_outlined,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.md),
                CustomTextField(
                  controller: _goldController,
                  label: 'Gold / valuables',
                  hint: '0',
                  keyboardType: TextInputType.number,
                  prefixIconData: Icons.diamond_outlined,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.md),
                CustomTextField(
                  controller: _savingsController,
                  label: 'Savings & investments',
                  hint: '0',
                  keyboardType: TextInputType.number,
                  prefixIconData: Icons.savings_outlined,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.md),
                CustomTextField(
                  controller: _debtsController,
                  label: 'Debts (subtract)',
                  hint: '0',
                  keyboardType: TextInputType.number,
                  prefixIconData: Icons.remove_circle_outline,
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumCard(
            gradient: sl.primaryGradient,
            child: Column(
              children: [
                Text(
                  'Estimated Zakat',
                  style: AppTextStyles.caption(color: Colors.white.withValues(alpha: 0.9)),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _zakat.toStringAsFixed(2),
                  style: AppTextStyles.displayMedium(color: Colors.white).copyWith(
                    fontSize: 36,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '2.5% of net eligible wealth',
                  style: AppTextStyles.caption(color: Colors.white.withValues(alpha: 0.8)),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'This is a simplified guide. Consult a scholar for nisab, hawal, and specific assets.',
            style: AppTextStyles.caption(
              isDark: sl.isDark,
              color: sl.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
