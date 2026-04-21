import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/learning_state.dart';
import '../services/tts_service.dart';
import '../services/ocr_service.dart';
import '../services/ai_service.dart';
import '../services/text_processor.dart';

final learningSessionProvider =
    NotifierProvider<LearningSessionController, LearningState>(
  LearningSessionController.new,
);

class LearningSessionController extends Notifier<LearningState> {
  late final TTSService _ttsService;
  late final OCRService _ocrService;
  late final AIService _aiService;

  @override
  LearningState build() {
    _ttsService = ref.read(ttsServiceProvider);
    _ocrService = ref.read(ocrServiceProvider);
    _aiService = ref.read(aiServiceProvider);

    _ttsService.onProgress = (wordIndex, tokenIndex) {
      state = state.copyWith(
        currentReadingWordIndex: wordIndex,
        highlightedTokenIndex: tokenIndex,
      );
    };

    _ttsService.onComplete = () {
      _handleReadingComplete();
    };

    ref.onDispose(() {
      _ttsService.stop();
    });

    return const LearningState();
  }

  void advanceStage() {
    final nextIndex = state.currentStage.index + 1;
    if (nextIndex < LearningStage.values.length) {
      state = state.copyWith(currentStage: LearningStage.values[nextIndex]);
    }
  }

  void startImporting() {
    state = state.copyWith(currentStage: LearningStage.import);
  }

  Future<void> importFromImage(String path) async {
    await processExtractedText('', imagePath: path);
  }

  Future<void> importFromFile(String path) async {
    state = state.copyWith(
      currentStage: LearningStage.processing,
      isProcessing: true,
    );
    try {
      final content = await _ocrService.extractTextFromFile(path);
      await processExtractedText(content);
    } catch (e) {
      state = state.copyWith(
        currentStage: LearningStage.preview,
        content:
            'Error processing file: $e\n\nPlease select a valid text file under 5MB.',
        isProcessing: false,
      );
    }
  }

  Future<void> processExtractedText(String text, {String? imagePath}) async {
    state = state.copyWith(
      currentStage: LearningStage.processing,
      isProcessing: true,
    );

    String contentToProcess = text;

    try {
      if (imagePath != null && text.isEmpty) {
        contentToProcess = await _ocrService.extractTextFromImage(imagePath);
      }

      final processedData = TextProcessor.process(contentToProcess);

      state = state.copyWith(
        currentStage: LearningStage.preview,
        content: processedData.originalText,
        processedText: processedData,
        isProcessing: false,
      );
    } catch (e) {
      state = state.copyWith(
        currentStage: LearningStage.preview,
        content: 'Error processing content: $e\n\n'
            'Please go back and try selecting a different source.',
        isProcessing: false,
      );
    }
  }

  void updateContent(String newContent) {
    final processedData = TextProcessor.process(newContent);
    state = state.copyWith(
      content: processedData.originalText,
      processedText: processedData,
    );
  }

  Future<void> startReading() async {
    if (state.processedText.isEmpty) return;

    state = state.copyWith(
      currentStage: LearningStage.reading,
      currentReadingWordIndex: 0,
      highlightedTokenIndex: -1,
      isPlaying: true,
      currentLoop: 0,
    );

    _ttsService.setupProgressHandler(state.processedText);
    await _ttsService.speak(state.content);
  }

  Future<void> stopReading() async {
    await _ttsService.stop();
    state = state.copyWith(
      isPlaying: false,
      currentReadingWordIndex: 0,
      highlightedTokenIndex: -1,
    );
  }

  Future<void> pauseReading() async {
    await _ttsService.pause();
    state = state.copyWith(isPlaying: false);
  }

  Future<void> resumeReading() async {
    // Note: On Android, flutter_tts pause/resume is basically stop/speak from offset.
    // For now we'll just restart from current content if resume is not enough.
    // However, flutter_tts's speak() will restart. 
    // To properly resume from an offset, we'd need to slice the text.
    final remainingText = _getRemainingText();
    state = state.copyWith(isPlaying: true);
    await _ttsService.speak(remainingText);
  }

  String _getRemainingText() {
    if (state.highlightedTokenIndex == -1) return state.content;
    final tokens = state.processedText.tokens;
    final currentToken = tokens[state.highlightedTokenIndex];
    return state.content.substring(currentToken.startOffset);
  }

  void setSpeechRate(double rate) {
    state = state.copyWith(speechRate: rate);
    _ttsService.setRate(rate);
  }

  void _handleReadingComplete() {
    if (state.currentLoop < state.totalLoops - 1) {
      state = state.copyWith(
        currentLoop: state.currentLoop + 1,
        currentReadingWordIndex: 0,
        highlightedTokenIndex: -1,
      );
      _ttsService.speak(state.content);
    } else {
      state = state.copyWith(isPlaying: false);
      advanceStage();
    }
  }

  void startTypingTest() {
    stopReading();
    state = state.copyWith(
      currentStage: LearningStage.typing,
      typingAccuracy: 100.0,
      isTypingFinished: false,
    );
  }

  void updateTypingProgress(String input) {
    if (state.content.isEmpty) return;

    final target = state.content;
    int correctCount = 0;
    final length = input.length;

    for (int i = 0; i < length && i < target.length; i++) {
      if (input[i] == target[i]) {
        correctCount++;
      }
    }

    final accuracy = length > 0 ? (correctCount / length) * 100 : 100.0;
    state = state.copyWith(typingAccuracy: accuracy);

    // Auto-finish if full text reached
    if (length >= target.length) {
      completeTypingTest(input);
    }
  }

  void completeTypingTest(String input) {
    if (state.isTypingFinished) return;

    _identifyMistakes(input);
    state = state.copyWith(
      isTypingFinished: true,
      currentStage: LearningStage.results,
    );
  }

  void _identifyMistakes(String input) {
    // Tokenize target into speakable words
    final targetWords = state.processedText.speakableWords;

    // Tokenize input by whitespace and clean punctuation for comparison
    final inputWords = input
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .map((w) => w.replaceAll(RegExp(r'[^\w\s\x27]'), '').toLowerCase())
        .toList();

    final mistakes = <String>[];
    int inputPtr = 0;

    for (final targetWord in targetWords) {
      final cleanTarget =
          targetWord.replaceAll(RegExp(r'[^\w\s\x27]'), '').toLowerCase();
      bool foundMatch = false;

      // Look ahead in the user input to find a match for the current target word.
      // This handles missing words or extra words gracefully.
      // We look ahead up to 3 words to resynchronize if a word was skipped.
      for (int lookAhead = 0;
          lookAhead < 3 && (inputPtr + lookAhead) < inputWords.length;
          lookAhead++) {
        if (inputWords[inputPtr + lookAhead] == cleanTarget) {
          inputPtr += lookAhead + 1;
          foundMatch = true;
          break;
        }
      }

      if (!foundMatch) {
        mistakes.add(targetWord);
      }
    }

    for (final word in mistakes) {
      recordMistake(word);
    }
  }

  void recordMistake(String word) {
    // Clean and normalize the word before storing
    final cleanWord = word.replaceAll(RegExp(r'[^\w\s\x27]'), '').toLowerCase();
    if (cleanWord.isEmpty) return;

    final updatedBank = Map<String, int>.from(state.mistakeBank);
    updatedBank[cleanWord] = (updatedBank[cleanWord] ?? 0) + 1;
    state = state.copyWith(mistakeBank: updatedBank);
  }

  void showResults() {
    state = state.copyWith(currentStage: LearningStage.results);
  }

  void startMistakesReview() {
    state = state.copyWith(currentStage: LearningStage.mistakes);
  }

  Future<void> startAiQuiz() async {
    state = state.copyWith(
      currentStage: LearningStage.quiz,
      isProcessing: true,
    );
    await _aiService.generateQuiz(state.content);
    state = state.copyWith(isProcessing: false);
  }

  void resetSession() {
    stopReading();
    state = const LearningState();
  }
}

