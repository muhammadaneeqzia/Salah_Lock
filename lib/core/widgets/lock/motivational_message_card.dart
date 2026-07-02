import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/widgets/cards/glass_card.dart';

class MotivationalMessageCard extends StatelessWidget {
  const MotivationalMessageCard({
    super.key,
    required this.message,
    this.reference,
  });

  final String message;
  final String? reference;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Text(
            '“$message”',
            style: AppTextStyles.lockMessage(color: Colors.white),
            textAlign: TextAlign.center,
          ),
          if (reference != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              reference!,
              style: AppTextStyles.caption(color: Colors.white60),
            ),
          ],
        ],
      ),
    );
  }
}
