/// Animation and transition duration tokens.
abstract final class AppDurations {
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 450);
  static const Duration verySlow = Duration(milliseconds: 600);

  static const Duration pageTransition = Duration(milliseconds: 350);
  static const Duration bottomSheet = Duration(milliseconds: 280);
  static const Duration snackbar = Duration(milliseconds: 250);
  static const Duration shimmer = Duration(milliseconds: 1200);
  static const Duration lockReveal = Duration(milliseconds: 500);
  static const Duration successCelebration = Duration(milliseconds: 800);
}
