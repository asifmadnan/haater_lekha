import 'package:just_audio/just_audio.dart';
import 'package:flutter/services.dart';

class AudioService {
  AudioService._();
  static final AudioService shared = AudioService._();

  final AudioPlayer _player = AudioPlayer();

  String _resolve(String path) {
    if (path.startsWith('assets/')) return path;
    return 'assets/audio/$path';
  }

  Future<bool> canPlay(String path) async {
    try {
      await rootBundle.load(_resolve(path));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> play(String path) async {
    try {
      await _player.stop();
      await _player.setAsset(_resolve(path));
      await _player.play();
    } catch (_) {
      // audio not available
    }
  }

  void dispose() {
    _player.dispose();
  }
}
