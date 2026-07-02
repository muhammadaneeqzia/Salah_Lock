import 'package:nimazapp/db/adhan/adhan_assets.dart';

/// Adhan notification / preview sound profile.
/// All audible tones use [AdhanAssets.flutterAsset] (`azan.mp3`).
enum AdhanTone {
  system(
    'default',
    'Azan (default)',
    AdhanAssets.flutterAsset,
    AdhanAssets.androidRawName,
  ),
  classic(
    'classic',
    'Azan',
    AdhanAssets.flutterAsset,
    AdhanAssets.androidRawName,
  ),
  shortTone(
    'short',
    'Azan',
    AdhanAssets.flutterAsset,
    AdhanAssets.androidRawName,
  ),
  silent('silent', 'Silent (vibrate only)', null, null);

  const AdhanTone(this.id, this.label, this.assetPath, this.androidRawName);

  final String id;
  final String label;

  /// Flutter asset path for in-app preview.
  final String? assetPath;

  /// Android `res/raw` resource name (no extension).
  final String? androidRawName;

  static AdhanTone fromId(String? id) {
    for (final t in AdhanTone.values) {
      if (t.id == id) return t;
    }
    return AdhanTone.system;
  }

  bool get canPreview => this != AdhanTone.silent && assetPath != null;
}
