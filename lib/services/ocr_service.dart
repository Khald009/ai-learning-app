import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

final ocrServiceProvider = Provider<OCRService>((ref) {
  return OCRService();
});

class OCRService {
  late final GenerativeModel _model;
  bool _isInitialized = false;

  OCRService() {
    _initModel();
  }

  void _initModel() {
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty || apiKey == 'YOUR_API_KEY_HERE') {
      // Model will not be initialized — calls will fail gracefully
      _isInitialized = false;
      return;
    }
    _model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: apiKey,
    );
    _isInitialized = true;
  }

  /// Extracts text from an image file using the Gemini vision model.
  /// Includes file existence and size validation (max 10MB).
  Future<String> extractTextFromImage(String imagePath) async {
    if (!_isInitialized) {
      throw Exception(
        'Gemini API key is not configured. '
        'Please set GEMINI_API_KEY in your .env file.',
      );
    }

    final file = File(imagePath);
    if (!file.existsSync()) {
      throw Exception('Image file not found: $imagePath');
    }

    final length = file.lengthSync();
    if (length > 10 * 1024 * 1024) {
      throw Exception(
        'Image file is too large (${(length / 1024 / 1024).toStringAsFixed(1)}MB). '
        'Maximum allowed size is 10MB.',
      );
    }

    try {
      final bytes = await file.readAsBytes();
      final prompt = TextPart(
        'Extract all the readable text from this image precisely as it appears. '
        'Provide only the extracted text, retaining the original structure and formatting.',
      );
      final imagePart = DataPart('image/jpeg', bytes);

      final response = await _model.generateContent([
        Content.multi([prompt, imagePart]),
      ]);

      final extractedText = response.text?.trim() ?? '';
      if (extractedText.isEmpty) {
        throw Exception('No text could be extracted from the image.');
      }
      return extractedText;
    } catch (e) {
      if (e is Exception && e.toString().contains('No text could be extracted')) {
        rethrow;
      }
      throw Exception('OCR processing failed: $e');
    }
  }

  /// Reads and returns text content from a .txt file.
  /// Includes file existence and size validation (max 5MB).
  Future<String> extractTextFromFile(String filePath) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      throw Exception('File not found: $filePath');
    }

    final length = file.lengthSync();
    if (length > 5 * 1024 * 1024) {
      throw Exception(
        'Text file is too large (${(length / 1024 / 1024).toStringAsFixed(1)}MB). '
        'Maximum allowed size is 5MB.',
      );
    }

    try {
      final content = await file.readAsString();
      final trimmed = content.trim();
      if (trimmed.isEmpty) {
        throw Exception('The selected file is empty.');
      }
      return trimmed;
    } catch (e) {
      if (e is Exception && e.toString().contains('The selected file is empty')) {
        rethrow;
      }
      throw Exception('Failed to read text file: $e');
    }
  }
}
