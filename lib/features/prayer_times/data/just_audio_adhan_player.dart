import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

import '../domain/services/adhan_audio_player.dart';

class JustAudioAdhanPlayer implements AdhanAudioPlayer {
  JustAudioAdhanPlayer({AudioPlayer? player})
    : _player = player ?? AudioPlayer();

  static const _adhanAsset = 'assets/audio/adhan.mp3';
  static const _fajrAsset = 'assets/audio/adhan_fajr.mp3';

  final AudioPlayer _player;
  bool? _adhanAvailable;
  bool? _fajrAvailable;

  @override
  Future<bool> isAvailable() async {
    return await _assetExists(_adhanAsset) || await _assetExists(_fajrAsset);
  }

  @override
  Future<void> play({required bool fajr}) async {
    try {
      final asset = fajr
          ? (await _assetExists(_fajrAsset) ? _fajrAsset : _adhanAsset)
          : _adhanAsset;
      if (!await _assetExists(asset)) return;
      await _player.stop();
      await _player.setAsset(asset);
      await _player.play();
    } catch (_) {
      // A missing or unsupported audio file must not interrupt prayer tracking.
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {
      // Stopping an uninitialised or already disposed player is harmless.
    }
  }

  @override
  Future<void> dispose() async {
    try {
      await _player.dispose();
    } catch (_) {
      // The underlying platform player may already be disposed.
    }
  }

  Future<bool> _assetExists(String asset) async {
    if (asset == _adhanAsset && _adhanAvailable != null) {
      return _adhanAvailable!;
    }
    if (asset == _fajrAsset && _fajrAvailable != null) return _fajrAvailable!;
    var exists = true;
    try {
      await rootBundle.load(asset);
    } catch (_) {
      exists = false;
    }
    if (asset == _adhanAsset) {
      _adhanAvailable = exists;
    } else {
      _fajrAvailable = exists;
    }
    return exists;
  }
}
