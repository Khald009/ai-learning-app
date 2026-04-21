import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'text_processor.dart';

final ttsServiceProvider = Provider<TTSService>((ref) {
  return TTSService();
});

class TTSService {
  final FlutterTts _flutterTts = FlutterTts();
  
  Function(int wordIndex, int tokenIndex)? onProgress;
  Function()? onComplete;

  TTSService() {
    _initTts();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5); // Normal speed in flutter_tts is ~0.5
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);

    _flutterTts.setProgressHandler((String text, int start, int end, String word) {
      // Find the token index and word index from the character offset
      // We need the ProcessedText to do this correctly, so we'll store it or pass it.
      // Better: we emit the offset and let the controller handle the mapping if we don't want to store state here.
      // But for ease of use, we can take a callback that knows how to map.
    });

    _flutterTts.setCompletionHandler(() {
      onComplete?.call();
    });
  }

  /// Sets up a progress handler for a specific [ProcessedText].
  void setupProgressHandler(ProcessedText processedText) {
    _flutterTts.setProgressHandler((String text, int start, int end, String word) {
      final tokenIndex = processedText.tokenIndexFromCharOffset(start);
      final wordIndex = processedText.wordIndexFromCharOffset(start);
      
      if (tokenIndex != -1) {
        onProgress?.call(wordIndex, tokenIndex);
      }
    });
  }

  Future<void> speak(String text) async {
    await _flutterTts.speak(text);
  }

  Future<void> pause() async {
    await _flutterTts.pause();
  }

  Future<void> stop() async {
    await _flutterTts.stop();
  }

  Future<void> setRate(double rate) async {
    // flutter_tts rate is relative. 0.5 is roughly 1x.
    // 0.75x -> 0.375
    // 1x    -> 0.5
    // 1.25x -> 0.625
    await _flutterTts.setSpeechRate(rate * 0.5);
  }
}
