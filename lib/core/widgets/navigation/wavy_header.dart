import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/widgets/theme/theme_toggle.dart';

/// Teal header section — use inside [SafeArea], not as [AppBar].
class WavyHeaderSection extends StatelessWidget {
  const WavyHeaderSection({
    super.key,
    required this.title,
    this.showBack = false,
    this.trailing,
    this.showThemeToggle = true,
    this.height = 120,
  });

  final String title;
  final bool showBack;
  final Widget? trailing;
  final bool showThemeToggle;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipPath(
            clipper: _WavyBottomClipper(),
            child: Container(
              height: height + 20,
              decoration: const BoxDecoration(
                gradient: AppColors.headerGradient,
              ),
            ),
          ),
          Positioned(
            right: 12,
            top: 4,
            child: Opacity(
              opacity: 0.12,
              child: Icon(
                Icons.self_improvement_outlined,
                size: 72,
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: 12,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                children: [
                  if (showBack)
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: () => Navigator.maybePop(context),
                    )
                  else
                    const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      title,
                      style: AppTextStyles.title(color: AppColors.textOnPrimary),
                    ),
                  ),
                  if (trailing != null) trailing!,
                  if (showThemeToggle) ...[
                    const SizedBox(width: AppSpacing.sm),
                    const ThemeToggle(compact: true),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// @deprecated Use [WavyHeaderSection] inside body with SafeArea.
class WavyHeader extends WavyHeaderSection implements PreferredSizeWidget {
  const WavyHeader({
    super.key,
    required super.title,
    super.showBack,
    super.trailing,
    super.showThemeToggle,
    super.height,
  });

  @override
  Size get preferredSize {
    return Size.fromHeight(height + 48);
  }
}

class _WavyBottomClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 28);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height,
      size.width * 0.5,
      size.height - 20,
    );
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height - 40,
      size.width,
      size.height - 16,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
