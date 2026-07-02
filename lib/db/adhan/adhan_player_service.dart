import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:nimazapp/db/adhan/adhan_assets.dart';
import 'package:nimazapp/db/adhan/adhan_tone.dart';

enum AdhanPreviewResult {
  played,
  silent,
  unsupportedPlatform,
  missingAsset,
  failed,
}

/// In-app adhan preview (Notifications settings).
/// Prayer notifications use [AdhanAssets.androidRawName] via [AdhanTone].
class AdhanPlayerService {
  AdhanPlayerService._() {
    _player.onPlayerComplete.listen((_) {
      _setPlaying(false);
    });
    _player.onPlayerStateChanged.listen((state) {
      _setPlaying(state == PlayerState.playing);
    });
  }

  static final AdhanPlayerService instance = AdhanPlayerService._();

  final AudioPlayer _player = AudioPlayer();
  final _playingController = StreamController<bool>.broadcast();

  bool _playing = false;
  AdhanTone? _currentTone;

  Stream<bool> get playingStream => _playingController.stream;
  bool get isPlaying => _playing;
  AdhanTone? get currentTone => _currentTone;

  Future<void> _ensureAudioContext() async {
    if (kIsWeb) return;
    await AudioPlayer.global.setAudioContext(
      AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: true,
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.media,
          audioFocus: AndroidAudioFocus.gain,
        ),
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playback,
          options: {AVAudioSessionOptions.mixWithOthers},
        ),
      ),
    );
  }

  Future<AdhanPreviewResult> preview(AdhanTone tone) async {
    if (kIsWeb) {
      return AdhanPreviewResult.unsupportedPlatform;
    }

    if (tone == AdhanTone.silent) {
      await stop();
      return AdhanPreviewResult.silent;
    }

    await _ensureAudioContext();
    await stop();

    _currentTone = tone;

    try {
      await _player.setReleaseMode(ReleaseMode.stop);
      await _player.setVolume(1);
      // mediaPlayer handles full-length MP3 better than lowLatency.
      await _player.setPlayerMode(PlayerMode.mediaPlayer);
      await _player.play(AssetSource(AdhanAssets.assetSourcePath));
      _setPlaying(true);
      return AdhanPreviewResult.played;
    } catch (e, st) {
      debugPrint('Adhan preview failed (${AdhanAssets.flutterAsset}): $e\n$st');
      _setPlaying(false);
      return AdhanPreviewResult.failed;
    }
  }

  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
    _setPlaying(false);
  }

  void _setPlaying(bool value) {
    if (_playing == value) return;
    _playing = value;
    if (!_playing) _currentTone = null;
    if (!_playingController.isClosed) {
      _playingController.add(_playing);
    }
  }

  void dispose() {
    _playingController.close();
    _player.dispose();
  }
}
