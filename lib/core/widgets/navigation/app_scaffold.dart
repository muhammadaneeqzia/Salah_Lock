import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/utils/responsive_utils.dart';
import 'package:nimazapp/core/widgets/effects/islamic_geometric_pattern.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.useGradientBackground = true,
    this.usePattern = true,
    this.padding,
    this.extendBodyBehindAppBar = false,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool useGradientBackground;
  final bool usePattern;
  final EdgeInsetsGeometry? padding;
  final bool extendBodyBehindAppBar;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    final horizontal = ResponsiveUtils.screenPadding(context);

    Widget content = Padding(
      padding: padding ?? EdgeInsets.symmetric(horizontal: horizontal),
      child: body,
    );

    if (useGradientBackground) {
      content = DecoratedBox(
        decoration: BoxDecoration(gradient: sl.backgroundGradient),
        child: content,
      );
    }

    if (usePattern) {
      content = IslamicGeometricPattern(child: content);
    }

    return Scaffold(
      extendBodyBehindAppBar: extendBodyBehindAppBar,
      backgroundColor: useGradientBackground ? Colors.transparent : Theme.of(context).scaffoldBackgroundColor,
      appBar: appBar,
      body: SafeArea(
        bottom: false,
        child: content,
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}

/// Scrollable screen body with consistent section spacing.
class AppScrollBody extends StatelessWidget {
  const AppScrollBody({
    super.key,
    required this.children,
    this.physics,
    this.padding,
  });

  final List<Widget> children;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: physics ?? const BouncingScrollPhysics(),
      padding: padding ??
          EdgeInsets.only(
            top: AppSpacing.md,
            bottom: AppSpacing.section,
          ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: _withSectionGaps(children),
      ),
    );
  }

  List<Widget> _withSectionGaps(List<Widget> items) {
    if (items.isEmpty) return items;
    final result = <Widget>[items.first];
    for (var i = 1; i < items.length; i++) {
      result.add(const SizedBox(height: AppSpacing.lg));
      result.add(items[i]);
    }
    return result;
  }
}
