import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/learning_state.dart';
import '../../controllers/learning_session_controller.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'reading_screen.dart';
import 'typing_test_screen.dart';

class LearningFlowScreen extends ConsumerWidget {
  const LearningFlowScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(learningSessionProvider);
    final controller = ref.read(learningSessionProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Flow'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.resetSession(),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _buildCurrentStageView(context, state, controller),
      ),
    );
  }

  Widget _buildCurrentStageView(
    BuildContext context,
    LearningState state,
    LearningSessionController controller,
  ) {
    switch (state.currentStage) {
      case LearningStage.import:
        return _buildImportView(context, controller);
      case LearningStage.processing:
        return _buildProcessingView();
      case LearningStage.preview:
        return _buildPreviewView(state, controller);
      case LearningStage.reading:
        return _buildReadingView(state, controller);
      case LearningStage.typing:
        return _buildTypingView(state, controller);
      case LearningStage.results:
        return _buildResultsView(controller);
      case LearningStage.mistakes:
        return _buildMistakesView(controller);
      case LearningStage.quiz:
        return _buildQuizView();
    }
  }

  // ─── Import Stage ───────────────────────────────────────────────────

  Widget _buildImportView(
    BuildContext context,
    LearningSessionController controller,
  ) {
    return Center(
      key: const ValueKey('import'),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.document_scanner, size: 80, color: Colors.deepPurple),
              const SizedBox(height: 24),
              Text(
                'Start Your Learning Journey',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple.shade700,
                ),
              ),
              const SizedBox(height: 48),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildOptionCard(
                    icon: Icons.camera_alt,
                    label: 'Scan Page',
                    onTap: () async {
                      final picker = ImagePicker();
                      final xfile = await picker.pickImage(
                        source: ImageSource.camera,
                        imageQuality: 60,
                        maxWidth: 1600,
                      );
                      if (xfile != null) {
                        controller.importFromImage(xfile.path);
                      }
                    },
                  ),
                  const SizedBox(width: 16),
                  _buildOptionCard(
                    icon: Icons.image,
                    label: 'Gallery',
                    onTap: () async {
                      final picker = ImagePicker();
                      final xfile = await picker.pickImage(
                        source: ImageSource.gallery,
                        imageQuality: 60,
                        maxWidth: 1600,
                      );
                      if (xfile != null) {
                        controller.importFromImage(xfile.path);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildOptionCard(
                    icon: Icons.file_present,
                    label: 'Text File',
                    onTap: () async {
                      final result = await FilePicker.pickFiles(
                        type: FileType.custom,
                        allowedExtensions: ['txt'],
                      );
                      if (result != null &&
                          result.files.single.path != null) {
                        controller.importFromFile(result.files.single.path!);
                      }
                    },
                  ),
                  const SizedBox(width: 16),
                  _buildOptionCard(
                    icon: Icons.text_snippet,
                    label: 'Paste Text',
                    onTap: () {
                      _showManualEntryDialog(context, controller);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          color: Colors.deepPurple.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.deepPurple.shade100),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.deepPurple),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showManualEntryDialog(
    BuildContext context,
    LearningSessionController controller,
  ) {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Manual Entry'),
        content: TextField(
          controller: textController,
          maxLines: 8,
          decoration: const InputDecoration(
            hintText: 'Paste your learning text here...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = textController.text.trim();
              if (text.isNotEmpty) {
                Navigator.pop(context);
                controller.processExtractedText(text);
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  // ─── Processing Stage ───────────────────────────────────────────────

  Widget _buildProcessingView() {
    return const Center(
      key: ValueKey('processing'),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 24),
          Text(
            'Processing and cleaning text...',
            style: TextStyle(fontSize: 18),
          ),
        ],
      ),
    );
  }

  // ─── Preview Stage ─────────────────────────────────────────────────

  Widget _buildPreviewView(
    LearningState state,
    LearningSessionController controller,
  ) {
    return Padding(
      key: const ValueKey('preview'),
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Review Extracted Content',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: SingleChildScrollView(
                child: Text(
                  state.content,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => controller.startReading(),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Start Reading Mode'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Reading Stage ─────────────────────────────────────────────────

  Widget _buildReadingView(
    LearningState state,
    LearningSessionController controller,
  ) {
    return const ReadingScreen(key: ValueKey('reading'));
  }


  // ─── Typing Stage ──────────────────────────────────────────────────

  Widget _buildTypingView(
    LearningState state,
    LearningSessionController controller,
  ) {
    return const TypingTestScreen(key: ValueKey('typing'));
  }

  // ─── Results Stage ─────────────────────────────────────────────────

  Widget _buildResultsView(LearningSessionController controller) {
    final state = controller.state;
    final accuracy = state.typingAccuracy;

    return Center(
      key: const ValueKey('results'),
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              accuracy > 80 ? Icons.check_circle : Icons.stars_rounded,
              size: 100,
              color: accuracy > 80 ? Colors.green : Colors.orange,
            ),
            const SizedBox(height: 24),
            Text(
              'Accuracy: ${accuracy.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w900,
                color: accuracy > 80 ? Colors.green : Colors.orange,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              accuracy > 80 ? 'Exceptional Recall!' : 'Good effort! Let\'s review.',
              style: const TextStyle(fontSize: 20, color: Colors.grey),
            ),
            const SizedBox(height: 48),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => controller.startMistakesReview(),
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                    child: const Text('Review Mistakes'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => controller.startAiQuiz(),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                    child: const Text('Take AI Quiz'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── Mistakes Stage ────────────────────────────────────────────────

  Widget _buildMistakesView(LearningSessionController controller) {
    final mistakes = controller.state.mistakeBank;

    return Padding(
      key: const ValueKey('mistakes'),
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Mistake Bank',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Words to focus on for better memorization',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: mistakes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.thumb_up_alt_outlined, size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        const Text('Zero mistakes! You\'re a pro.'),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: mistakes.length,
                    itemBuilder: (context, index) {
                      final word = mistakes.keys.elementAt(index);
                      final count = mistakes[word];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          title: Text(word, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          trailing: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                            child: Text('$count', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => controller.startAiQuiz(),
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
            child: const Text('Proceed to AI Quiz'),
          ),
        ],
      ),
    );
  }

  // ─── Quiz Stage ────────────────────────────────────────────────────

  Widget _buildQuizView() {
    return Center(
      key: const ValueKey('quiz'),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.psychology, size: 80, color: Colors.deepPurple),
          const SizedBox(height: 24),
          const Text(
            'AI Generated Quiz',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: const [
                  Text(
                    'Q1: What is artificial intelligence?',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Mock Multiple Choice questions would appear here based on the Gemini API.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
