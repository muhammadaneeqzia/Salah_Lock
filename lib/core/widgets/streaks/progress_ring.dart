import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 120,
    this.strokeWidth = 10,
    this.centerLabel,
    this.centerSubLabel,
    this.color,
  });

  final double progress;
  final double size;
  final double strokeWidth;
  final String? centerLabel;
  final String? centerSubLabel;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ringColor = color ?? AppColors.primary;
    final clamped = progress.clamp(0.0, 1.0);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: clamped,
              strokeWidth: strokeWidth,
              backgroundColor: ringColor.withValues(alpha: 0.12),
              color: ringColor,
              strokeCap: StrokeCap.round,
            ),
          ),
          if (centerLabel != null)
            Padding(
              padding: EdgeInsets.all(size * 0.12),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      centerLabel!,
                      style: AppTextStyles.headline().copyWith(
                        fontSize: size * 0.2,
                      ),
                      maxLines: 1,
                    ),
                    if (centerSubLabel != null)
                      Text(
                        centerSubLabel!,
                        style: AppTextStyles.caption().copyWith(
                          fontSize: size * 0.11,
                        ),
                        maxLines: 1,
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
