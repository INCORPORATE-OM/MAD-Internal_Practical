import 'package:flutter_tts/flutter_tts.dart';

import '../utils/html_parser.dart';

class VoiceService {
  VoiceService() {
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.5);
    _tts.setVolume(1.0);
  }

  final FlutterTts _tts = FlutterTts();

  Future<void> speak(String text) async {
    await _tts.speak(stripHtmlTags(text));
  }

  Future<void> stop() async => _tts.stop();
}
