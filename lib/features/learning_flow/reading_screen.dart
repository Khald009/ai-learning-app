import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../controllers/learning_session_controller.dart';
import '../../models/learning_state.dart';

class ReadingScreen extends ConsumerStatefulWidget {
  const ReadingScreen({super.key});

  @override
  ConsumerState<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends ConsumerState<ReadingScreen> {
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _tokenKeys = {};

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToToken(int index) {
    final key = _tokenKeys[index];
    if (key != null && key.currentContext != null) {
      Scrollable.ensureVisible(
        key.currentContext!,
        duration: const Duration(milliseconds: 300),
        alignment: 0.5,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(learningSessionProvider);
    final controller = ref.read(learningSessionProvider.notifier);
    final processedText = state.processedText;

    // Trigger auto-scroll when highlight changes
    ref.listen(
      learningSessionProvider.select((s) => s.highlightedTokenIndex),
      (prev, next) {
        if (next != -1) {
          _scrollToToken(next);
        }
      },
    );

    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Reading Mode',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Loop ${state.currentLoop + 1} of ${state.totalLoops}',
                    style: TextStyle(color: Colors.deepPurple.shade700, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              _buildSpeedSelector(state, controller),
            ],
          ),
        ),

        // Progress bar
        _buildProgressBar(state),

        // Text Display
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.only(bottom: 100),
              child: Wrap(
                spacing: 0,
                runSpacing: 4,
                children: List.generate(processedText.tokens.length, (index) {
                  _tokenKeys.putIfAbsent(index, () => GlobalKey());
                  return _TokenChip(
                    key: _tokenKeys[index],
                    index: index,
                  );
                }),
              ),
            ),
          ),
        ),

        // Controls
        _buildControlBar(state, controller),
      ],
    );
  }

  Widget _buildProgressBar(LearningState state) {
    final wordCount = state.processedText.wordCount;
    if (wordCount == 0) return const SizedBox.shrink();

    final currentWordIndex = state.currentReadingWordIndex;
    final loopProgress = currentWordIndex / wordCount;
    final totalProgress = (state.currentLoop + loopProgress) / state.totalLoops;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: totalProgress,
              minHeight: 8,
              backgroundColor: Colors.deepPurple.shade50,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.deepPurple.shade400),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${(totalProgress * 100).toInt()}% Complete',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildSpeedSelector(LearningState state, LearningSessionController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<double>(
          value: state.speechRate,
          items: [0.75, 1.0, 1.25].map((rate) {
            return DropdownMenuItem(
              value: rate,
              child: Text('${rate}x', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) controller.setSpeechRate(val);
          },
          icon: const Icon(Icons.speed, color: Colors.deepPurple, size: 20),
        ),
      ),
    );
  }

  Widget _buildControlBar(LearningState state, LearningSessionController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 32),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            onPressed: () => controller.stopReading(),
            icon: const Icon(Icons.stop_circle_outlined, size: 40, color: Colors.redAccent),
          ),
          FloatingActionButton.large(
            onPressed: () {
              if (state.isPlaying) {
                controller.pauseReading();
              } else {
                controller.resumeReading();
              }
            },
            backgroundColor: Colors.deepPurple,
            child: Icon(state.isPlaying ? Icons.pause : Icons.play_arrow, size: 48, color: Colors.white),
          ),
          IconButton(
            onPressed: () => controller.startTypingTest(),
            icon: const Icon(Icons.arrow_forward_ios, size: 32, color: Colors.deepPurple),
          ),
        ],
      ),
    );
  }
}

class _TokenChip extends ConsumerWidget {
  final int index;

  const _TokenChip({
    super.key,
    required this.index,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Optimization: ref.select to only rebuild when THIS token's highlight state changes
    final highlightIndex = ref.watch(
      learningSessionProvider.select((s) => s.highlightedTokenIndex),
    );
    
    final token = ref.read(learningSessionProvider).processedText.tokens[index];
    final isHighlighted = highlightIndex == index;
    final isPast = index < highlightIndex;

    // Colors and Styles
    final color = isHighlighted
        ? Colors.deepPurple
        : (isPast ? Colors.grey.withOpacity(0.4) : Colors.black87);
    
    final fontWeight = isHighlighted ? FontWeight.bold : FontWeight.normal;
    final fontSize = isHighlighted ? 28.0 : 24.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.symmetric(
        horizontal: token.isWord ? 4 : 1,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: isHighlighted
            ? Colors.deepPurple.withOpacity(0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        token.text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          height: 1.5,
        ),
      ),
    );
  }
}
