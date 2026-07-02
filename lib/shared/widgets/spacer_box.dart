import 'package:flutter/material.dart';

/// Semantic vertical spacer using design tokens.
class SpacerBox extends StatelessWidget {
  const SpacerBox.xs({super.key}) : height = 4;
  const SpacerBox.sm({super.key}) : height = 8;
  const SpacerBox.md({super.key}) : height = 16;
  const SpacerBox.lg({super.key}) : height = 24;
  const SpacerBox.xl({super.key}) : height = 32;
  const SpacerBox.section({super.key}) : height = 40;

  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(height: height);
}
