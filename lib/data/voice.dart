import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Plays the recorded Egyptian Arabic lines that exist in the voice pack and
/// stays silent for every line whose slot is still empty.
class Voice {
  static final AudioPlayer _player = AudioPlayer();
  static final Map<String, String> _files = <String, String>{};
  static bool loaded = false;

  static int get readyLineCount => _files.length;
  static Iterable<String> get readyCodes => _files.keys;

  static Future<void> load() async {
    try {
      final raw = await rootBundle.loadString('assets/data/voice_map.json');
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final lines = data['lines'] as List? ?? const [];
      for (final line in lines) {
        final map = (line as Map).cast<String, dynamic>();
        final code = map['code'] as String?;
        final file = map['file'] as String?;
        final status = map['status'] as String?;
        if (code == null || file == null || file.isEmpty) continue;
        if (status != 'ready') continue;
        _files[code] = 'voice/$file';
      }
      loaded = true;
    } catch (_) {
      loaded = false;
    }
  }

  static Future<void> play(String code) async {
    final path = _files[code];
    if (path == null) return; // Empty slot: nothing to play.
    try {
      await _player.stop();
      await _player.play(AssetSource(path));
    } catch (_) {
      // A missing or unreadable clip must never break a screen.
    }
  }

  static Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
  }
}
