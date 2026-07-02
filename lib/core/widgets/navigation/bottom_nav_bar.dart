import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';

class SalahLockNavItem {
  const SalahLockNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<SalahLockNavItem> items;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      destinations: items
          .map(
            (item) => NavigationDestination(
              icon: Icon(item.icon),
              selectedIcon: Icon(item.selectedIcon),
              label: item.label,
            ),
          )
          .toList(),
    );
  }
}

/// Wrapper with safe area padding for bottom inset.
class BottomNavBarShell extends StatelessWidget {
  const BottomNavBarShell({
    super.key,
    required this.child,
    required this.navBar,
  });

  final Widget child;
  final BottomNavBar navBar;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: child),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: navBar,
          ),
        ),
      ],
    );
  }
}
