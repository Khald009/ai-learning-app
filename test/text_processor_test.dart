import 'package:flutter_test/flutter_test.dart';
import 'package:op/services/text_processor.dart';

void main() {
  group('TextProcessor.process', () {
    test('basic punctuation separation', () {
      final result = TextProcessor.process("Hello, world!");
      expect(result.tokens.map((t) => t.text).toList(),
          equals(["Hello", ",", "world", "!"]));
      expect(result.wordCount, 2);
      expect(result.wordIndexToTokenIndex, [0, 2]);
      expect(result.tokenIndexToWordIndex, [0, -1, 1, -1]);
    });

    test('contractions stay as single tokens', () {
      final result = TextProcessor.process("don't it's they're");
      expect(result.tokens.map((t) => t.text).toList(),
          equals(["don't", "it's", "they're"]));
      expect(result.wordCount, 3);
      // All tokens are words
      expect(result.tokens.every((t) => t.isWord), true);
    });

    test('multiple punctuation characters', () {
      final result = TextProcessor.process("Wait... Really?!");
      expect(result.tokens.map((t) => t.text).toList(),
          equals(["Wait", ".", ".", ".", "Really", "?", "!"]));
      expect(result.wordCount, 2);
    });

    test('sentence with semicolons and colons', () {
      final result = TextProcessor.process("Step 1: prepare; Step 2: go.");
      final tokenTexts = result.tokens.map((t) => t.text).toList();
      expect(tokenTexts,
          equals(["Step", "1", ":", "prepare", ";", "Step", "2", ":", "go", "."]));
      // "Step", "1", "prepare", "Step", "2", "go" = 6 words
      expect(result.wordCount, 6);
    });

    test('empty string returns empty ProcessedText', () {
      final result = TextProcessor.process("");
      expect(result.isEmpty, true);
      expect(result.wordCount, 0);
      expect(result.tokens, isEmpty);
    });

    test('whitespace-only string returns empty ProcessedText', () {
      final result = TextProcessor.process("   \n\t  ");
      expect(result.isEmpty, true);
    });

    test('single word without punctuation', () {
      final result = TextProcessor.process("Hello");
      expect(result.tokens.length, 1);
      expect(result.tokens[0].text, "Hello");
      expect(result.tokens[0].isWord, true);
      expect(result.wordCount, 1);
    });

    test('character offsets are correct', () {
      //              0123456789012
      final result = TextProcessor.process("Hello, world!");
      // "Hello" at 0..5
      expect(result.tokens[0].startOffset, 0);
      expect(result.tokens[0].endOffset, 5);
      // "," at 5..6
      expect(result.tokens[1].startOffset, 5);
      expect(result.tokens[1].endOffset, 6);
      // "world" at 7..12
      expect(result.tokens[2].startOffset, 7);
      expect(result.tokens[2].endOffset, 12);
      // "!" at 12..13
      expect(result.tokens[3].startOffset, 12);
      expect(result.tokens[3].endOffset, 13);
    });

    test('tokenIndexFromCharOffset finds correct token', () {
      final result = TextProcessor.process("Hello, world!");
      // Offset 0 → "Hello" (token 0)
      expect(result.tokenIndexFromCharOffset(0), 0);
      // Offset 3 → still "Hello" (token 0)
      expect(result.tokenIndexFromCharOffset(3), 0);
      // Offset 5 → "," (token 1)
      expect(result.tokenIndexFromCharOffset(5), 1);
      // Offset 7 → "world" (token 2)
      expect(result.tokenIndexFromCharOffset(7), 2);
      // Offset 12 → "!" (token 3)
      expect(result.tokenIndexFromCharOffset(12), 3);
    });

    test('wordIndexFromCharOffset maps to speakable words', () {
      final result = TextProcessor.process("Hello, world!");
      // "Hello" → word 0
      expect(result.wordIndexFromCharOffset(0), 0);
      // "," → -1 (not a word)
      expect(result.wordIndexFromCharOffset(5), -1);
      // "world" → word 1
      expect(result.wordIndexFromCharOffset(7), 1);
      // "!" → -1
      expect(result.wordIndexFromCharOffset(12), -1);
    });

    test('offset in whitespace returns -1', () {
      final result = TextProcessor.process("Hello, world!");
      // Offset 6 is the space between "," and "world"
      expect(result.tokenIndexFromCharOffset(6), -1);
    });

    test('speakableWords returns only word tokens', () {
      final result = TextProcessor.process("Hello, world! How are you?");
      expect(result.speakableWords, ["Hello", "world", "How", "are", "you"]);
    });

    test('long text with mixed punctuation', () {
      final input =
          "The quick brown fox jumps over the lazy dog. "
          "It's a beautiful day; isn't it? Yes, absolutely!";
      final result = TextProcessor.process(input);

      // Verify no empty tokens
      expect(result.tokens.every((t) => t.text.isNotEmpty), true);

      // Verify word count makes sense
      // Words: The, quick, brown, fox, jumps, over, the, lazy, dog,
      //        It's, a, beautiful, day, isn't, it, Yes, absolutely = 17
      expect(result.wordCount, 17);

      // Verify contractions are single tokens
      final tokenTexts = result.tokens.map((t) => t.text).toList();
      expect(tokenTexts.contains("It's"), true);
      expect(tokenTexts.contains("isn't"), true);
    });

    test('numbers are treated as words', () {
      final result = TextProcessor.process("Chapter 3: page 42.");
      expect(result.speakableWords, ["Chapter", "3", "page", "42"]);
      expect(result.wordCount, 4);
    });
  });
}
