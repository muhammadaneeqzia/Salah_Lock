import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/extensions/theme_extensions.dart';

class VerificationPreviewCard extends StatelessWidget {
  const VerificationPreviewCard({
    super.key,
    this.image,
    this.placeholderIcon = Icons.photo_camera_outlined,
    this.hint = 'Position yourself in frame for verification',
    this.onRetake,
  });

  final Widget? image;
  final IconData placeholderIcon;
  final String hint;
  final VoidCallback? onRetake;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 3 / 4,
          child: Container(
            decoration: BoxDecoration(
              color: sl.shimmerBase,
              borderRadius: AppRadius.largeRadius,
              border: Border.all(color: sl.borderColor),
              boxShadow: sl.cardShadow,
            ),
            clipBehavior: Clip.antiAlias,
            child: image ??
                Center(
                  child: Icon(placeholderIcon, size: 48, color: sl.textSecondary),
                ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          hint,
          style: AppTextStyles.caption(isDark: sl.isDark, color: sl.textSecondary),
          textAlign: TextAlign.center,
        ),
        if (onRetake != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.center,
            child: TextButton(onPressed: onRetake, child: const Text('Retake')),
          ),
        ],
      ],
    );
  }
}
