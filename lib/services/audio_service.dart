import 'package:just_audio/just_audio.dart';
import 'package:flutter/services.dart';

class AudioService {
  AudioService._();
  static final AudioService shared = AudioService._();

  final AudioPlayer _player = AudioPlayer();

  Future<bool> canPlay(String assetPath) async {
    try {
      await rootBundle.load(assetPath);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> play(String assetPath) async {
    try {
      await _player.stop();
      await _player.setAsset(assetPath);
      await _player.play();
    } catch (_) {
      // audio not available
    }
  }

  void dispose() {
    _player.dispose();
  }
}
