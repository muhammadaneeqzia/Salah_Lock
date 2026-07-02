/// Centralized asset path constants.
abstract final class AppAssets {
  static const String _base = 'assets';

  // Icons
  static const String icons = '$_base/icons/';
  static const String iconPrayer = '${icons}prayer.png';
  static const String iconLock = '${icons}lock.png';
  static const String iconStreak = '${icons}streak.png';
  static const String iconSettings = '${icons}settings.png';

  // Images
  static const String images = '$_base/images/';
  static const String imageLogo = '${images}logo.png';
  static const String imageOnboarding = '${images}onboarding/';
  static const String imagePattern = '${images}islamic_pattern.png';

  // Lottie
  static const String lottie = '$_base/lottie/';
  static const String lottiePrayer = '${lottie}prayer.json';
  static const String lottieSuccess = '${lottie}unlock_success.json';
  static const String lottieLoading = '${lottie}loading.json';

  // SVG
  static const String svg = '$_base/svg/';
  static const String svgMosque = '${svg}mosque.svg';
  static const String svgCrescent = '${svg}crescent.svg';

  // Audio
  static const String audio = '$_base/audio/';
  static const String audioAzan = '${audio}azan.mp3';
  static const String audioAdhan = audioAzan;
  static const String audioUnlock = '${audio}unlock_chime.mp3';
}
