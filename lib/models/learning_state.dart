import '../services/text_processor.dart';

enum LearningStage {
  import,
  processing,
  preview,
  reading,
  typing,
  results,
  mistakes,
  quiz,
}

class LearningState {
  final LearningStage currentStage;
  final String content;
  final ProcessedText processedText;
  final int currentReadingWordIndex;
  final int highlightedTokenIndex;
  final bool isPlaying;
  final int currentLoop;
  final int totalLoops;
  final double speechRate;
  final Map<String, int> mistakeBank;
  final double typingAccuracy;
  final bool isTypingFinished;
  final bool isProcessing;

  const LearningState({
    this.currentStage = LearningStage.import,
    this.content = '',
    this.processedText = const ProcessedText.empty(),
    this.currentReadingWordIndex = 0,
    this.highlightedTokenIndex = -1,
    this.isPlaying = false,
    this.currentLoop = 0,
    this.totalLoops = 3,
    this.speechRate = 1.0,
    this.mistakeBank = const {},
    this.typingAccuracy = 100.0,
    this.isTypingFinished = false,
    this.isProcessing = false,
  });

  LearningState copyWith({
    LearningStage? currentStage,
    String? content,
    ProcessedText? processedText,
    int? currentReadingWordIndex,
    int? highlightedTokenIndex,
    bool? isPlaying,
    int? currentLoop,
    int? totalLoops,
    double? speechRate,
    Map<String, int>? mistakeBank,
    double? typingAccuracy,
    bool? isTypingFinished,
    bool? isProcessing,
  }) {
    return LearningState(
      currentStage: currentStage ?? this.currentStage,
      content: content ?? this.content,
      processedText: processedText ?? this.processedText,
      currentReadingWordIndex:
          currentReadingWordIndex ?? this.currentReadingWordIndex,
      highlightedTokenIndex:
          highlightedTokenIndex ?? this.highlightedTokenIndex,
      isPlaying: isPlaying ?? this.isPlaying,
      currentLoop: currentLoop ?? this.currentLoop,
      totalLoops: totalLoops ?? this.totalLoops,
      speechRate: speechRate ?? this.speechRate,
      mistakeBank: mistakeBank ?? this.mistakeBank,
      typingAccuracy: typingAccuracy ?? this.typingAccuracy,
      isTypingFinished: isTypingFinished ?? this.isTypingFinished,
      isProcessing: isProcessing ?? this.isProcessing,
    );
  }
}

