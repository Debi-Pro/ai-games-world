import 'package:flutter_tts/flutter_tts.dart';

class AIVoice {

  static final FlutterTts _tts = FlutterTts();
  static bool _ready = false;

  // ⭐ initialize once
  static Future init() async {

    if(_ready) return;

    await _tts.setSpeechRate(0.45);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.1);

    _ready = true;
  }

  // ⭐ speak message
  static Future speak(String msg) async {

    await init();
    await _tts.stop();
    await _tts.speak(msg);
  }
}
