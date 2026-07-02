/// Single adhan audio file used for preview + Android notification sounds.
abstract final class AdhanAssets {
  static const String flutterAsset = 'assets/audio/azan.mp3';

  /// Path for [AssetSource] (no `assets/` prefix).
  static const String assetSourcePath = 'audio/azan.mp3';

  /// Android `res/raw` resource name (no extension).
  static const String androidRawName = 'azan';
}
