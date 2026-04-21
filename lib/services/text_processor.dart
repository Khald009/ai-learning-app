/// A single token extracted from raw text.
///
/// Can be either a word (speakable by TTS) or punctuation (display-only).
class TextToken {
  /// The text content of this token.
  final String text;

  /// Character offset where this token starts in the original text.
  final int startOffset;

  /// Character offset where this token ends in the original text.
  final int endOffset;

  /// Whether this token is a speakable word (true) or punctuation (false).
  final bool isWord;

  /// This token's index in the flat token list.
  final int tokenIndex;

  /// The word index within the list of speakable words only.
  /// `null` for punctuation tokens.
  final int? wordIndex;

  const TextToken({
    required this.text,
    required this.startOffset,
    required this.endOffset,
    required this.isWord,
    required this.tokenIndex,
    this.wordIndex,
  });

  @override
  String toString() =>
      'TextToken("$text", token:$tokenIndex, word:$wordIndex, isWord:$isWord)';
}

/// The result of processing raw text into tokens with full index mapping.
class ProcessedText {
  /// The original trimmed input text.
  final String originalText;

  /// All display tokens in order (words + punctuation).
  final List<TextToken> tokens;

  /// Number of speakable words (excludes punctuation).
  final int wordCount;

  /// Maps a speakable‑word index → the corresponding token index.
  ///
  /// Example: word 0 → token 0, word 1 → token 2
  /// (when token 1 is punctuation).
  final List<int> wordIndexToTokenIndex;

  /// Maps a token index → its speakable‑word index, or −1 for punctuation.
  final List<int> tokenIndexToWordIndex;

  const ProcessedText({
    required this.originalText,
    required this.tokens,
    required this.wordCount,
    required this.wordIndexToTokenIndex,
    required this.tokenIndexToWordIndex,
  });

  /// An empty result for blank / whitespace-only input.
  const ProcessedText.empty()
      : originalText = '',
        tokens = const [],
        wordCount = 0,
        wordIndexToTokenIndex = const [],
        tokenIndexToWordIndex = const [];

  bool get isEmpty => tokens.isEmpty;

  /// Returns the display‑token index that corresponds to a character offset
  /// reported by the TTS progress handler.
  ///
  /// Returns −1 if no token matches (e.g. offset falls in whitespace).
  int tokenIndexFromCharOffset(int charOffset) {
    // Binary search for the token whose range contains charOffset.
    int lo = 0;
    int hi = tokens.length - 1;
    while (lo <= hi) {
      final mid = (lo + hi) ~/ 2;
      final token = tokens[mid];
      if (charOffset < token.startOffset) {
        hi = mid - 1;
      } else if (charOffset >= token.endOffset) {
        lo = mid + 1;
      } else {
        return mid;
      }
    }
    return -1;
  }

  /// Returns the speakable‑word index for a given character offset,
  /// or −1 if the offset maps to punctuation or whitespace.
  int wordIndexFromCharOffset(int charOffset) {
    final tIdx = tokenIndexFromCharOffset(charOffset);
    if (tIdx < 0) return -1;
    return tokenIndexToWordIndex[tIdx];
  }

  /// Returns just the speakable words (no punctuation), in order.
  List<String> get speakableWords => wordIndexToTokenIndex
      .map((tIdx) => tokens[tIdx].text)
      .toList(growable: false);
}

/// Utility class that converts raw lecture text into [ProcessedText].
///
/// Handles punctuation separation, contraction preservation,
/// and character‑offset tracking for TTS synchronization.
class TextProcessor {
  // Private constructor — all methods are static.
  TextProcessor._();

  /// Regex that matches:
  ///  1. Word characters optionally containing mid‑word apostrophes
  ///     (e.g. "don't", "it's", "they're").
  ///  2. Individual punctuation characters (anything that is not a
  ///     word character or whitespace).
  ///
  /// Unicode flag ensures accented characters are treated as word chars.
  static final _tokenPattern =
      RegExp(r"[\w]+(?:'[\w]+)*|[^\w\s]", unicode: true);

  /// Pattern to identify a pure‑word token (no punctuation‑only tokens).
  static final _wordPattern =
      RegExp(r"^[\w]+(?:'[\w]+)*$", unicode: true);

  /// Processes [rawText] into display tokens with full index mappings.
  ///
  /// ```dart
  /// final result = TextProcessor.process("Hello, world!");
  /// // result.tokens → [Hello] [,] [world] [!]
  /// // result.wordCount → 2
  /// // result.wordIndexToTokenIndex → [0, 2]
  /// ```
  static ProcessedText process(String rawText) {
    final text = rawText.trim();
    if (text.isEmpty) return const ProcessedText.empty();

    final matches = _tokenPattern.allMatches(text);

    final tokens = <TextToken>[];
    final wordIndexToTokenIndex = <int>[];
    final tokenIndexToWordIndex = <int>[];
    int wordCounter = 0;

    for (final match in matches) {
      final tokenText = match.group(0)!;
      final isWord = _wordPattern.hasMatch(tokenText);
      final tokenIndex = tokens.length;

      tokens.add(TextToken(
        text: tokenText,
        startOffset: match.start,
        endOffset: match.end,
        isWord: isWord,
        tokenIndex: tokenIndex,
        wordIndex: isWord ? wordCounter : null,
      ));

      if (isWord) {
        wordIndexToTokenIndex.add(tokenIndex);
        tokenIndexToWordIndex.add(wordCounter);
        wordCounter++;
      } else {
        tokenIndexToWordIndex.add(-1);
      }
    }

    return ProcessedText(
      originalText: text,
      tokens: tokens,
      wordCount: wordCounter,
      wordIndexToTokenIndex: List.unmodifiable(wordIndexToTokenIndex),
      tokenIndexToWordIndex: List.unmodifiable(tokenIndexToWordIndex),
    );
  }
}
