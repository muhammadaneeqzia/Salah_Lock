import 'package:flutter/material.dart';
import 'package:nimazapp/core/widgets/illustrations/illustration_placeholder.dart';

class OnboardingPageData {
  const OnboardingPageData({
    required this.title,
    required this.description,
    required this.icon,
    required this.tone,
  });

  final String title;
  final String description;
  final IconData icon;
  final IllustrationTone tone;
}

const onboardingPages = [
  OnboardingPageData(
    title: 'Protect Your Prayer Time',
    description: 'Lock distractions when Salah begins.',
    icon: Icons.self_improvement_outlined,
    tone: IllustrationTone.focus,
  ),
  OnboardingPageData(
    title: 'Apps Pause. Faith Continues.',
    description: 'Selected apps automatically lock during prayer times.',
    icon: Icons.phonelink_lock_outlined,
    tone: IllustrationTone.calm,
  ),
  OnboardingPageData(
    title: 'Pray First, Then Continue',
    description: 'Verify your prayer to unlock distractions.',
    icon: Icons.verified_outlined,
    tone: IllustrationTone.trust,
  ),
  OnboardingPageData(
    title: 'Build a Better Routine',
    description: 'Track streaks and strengthen your connection with Allah.',
    icon: Icons.auto_graph_outlined,
    tone: IllustrationTone.growth,
  ),
];
