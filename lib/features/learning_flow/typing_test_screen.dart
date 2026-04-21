import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/nova_theme.dart';
import '../../controllers/learning_session_controller.dart';
import '../lectures/widgets/nova_action_button.dart';

class TypingTestScreen extends ConsumerStatefulWidget {
  const TypingTestScreen({super.key});

  @override
  ConsumerState<TypingTestScreen> createState() => _TypingTestScreenState();
}

class _TypingTestScreenState extends ConsumerState<TypingTestScreen> {
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _typingAreaKey = GlobalKey();
  
  String _inputText = "";
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _statsTimer;
  int _wpm = 0;

  @override
  void initState() {
    super.initState();
    _stopwatch.start();
    _startStatsTimer();
    // Auto-focus after a short delay to ensure UI is ready
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _focusNode.requestFocus();
    });
  }

  void _startStatsTimer() {
    _statsTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && _inputText.isNotEmpty) {
        setState(() {
          final minutes = _stopwatch.elapsed.inSeconds / 60;
          if (minutes > 0) {
            _wpm = ((_inputText.length / 5) / minutes).toInt();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _scrollController.dispose();
    _statsTimer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  void _handleInputChange(String val) {
    if (ref.read(learningSessionProvider).isTypingFinished) return;

    setState(() {
      _inputText = val;
    });

    // Notify controller for real-time accuracy and completion check
    ref.read(learningSessionProvider.notifier).updateTypingProgress(val);
    
    // Auto-scroll logic
    _scrollToCursor();
  }

  void _scrollToCursor() {
    // Basic heuristic for scrolling: keep the bottom of the typed text visible
    // In a more advanced version, we'd use GlobalKeys for words, 
    // but char-by-char RichText makes that complex.
    // For now, we'll ensure the scroll position moves with content length.
    if (_scrollController.hasClients) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final progress = _inputText.length / ref.read(learningSessionProvider).content.length;
      _scrollController.animateTo(
        maxScroll * progress,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(learningSessionProvider);
    final targetText = state.content;
    final isFinished = state.isTypingFinished;

    return Scaffold(
      backgroundColor: NovaColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 24),
              _buildHeader(context),
              const SizedBox(height: 32),
              _buildStatsRow(state.typingAccuracy),
              const SizedBox(height: 32),
              Expanded(
                child: _buildTypingArea(targetText, isFinished),
              ),
              if (isFinished) 
                _buildResultsFooter()
              else
                _buildInputPrompt(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: () {
            ref.read(learningSessionProvider.notifier).resetSession();
            Navigator.pop(context);
          },
          icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 28),
        ),
        Text(
          'Typing Test',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 48), // Spacer to center title
      ],
    );
  }

  Widget _buildStatsRow(double accuracy) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: NovaTheme.glassDecoration(
        color: Colors.white.withOpacity(0.05),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('WPM', '$_wpm', NovaColors.accentLavender),
          Container(height: 40, width: 1, color: Colors.white10),
          _buildStatItem('ACCURACY', '${accuracy.toInt()}%', accuracy > 90 ? NovaColors.accentLavender : Colors.redAccent),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: NovaColors.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            fontFamily: 'NovaDisplay',
          ),
        ),
      ],
    );
  }

  Widget _buildTypingArea(String targetText, bool isFinished) {
    return GestureDetector(
      onTap: () {
        if (!isFinished) _focusNode.requestFocus();
      },
      child: Container(
        key: _typingAreaKey,
        padding: const EdgeInsets.all(24),
        decoration: NovaTheme.glassDecoration(),
        child: Stack(
          children: [
            SingleChildScrollView(
              controller: _scrollController,
              child: RichText(
                textAlign: TextAlign.left,
                text: TextSpan(
                  children: _buildTextSpans(targetText),
                ),
              ),
            ),
            if (!isFinished)
              Opacity(
                opacity: 0,
                child: TextField(
                  focusNode: _focusNode,
                  autofocus: true,
                  onChanged: _handleInputChange,
                  maxLines: null,
                  enableSuggestions: false,
                  autocorrect: false,
                  cursorWidth: 0,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<InlineSpan> _buildTextSpans(String targetText) {
    final spans = <InlineSpan>[];
    
    for (int i = 0; i < targetText.length; i++) {
      final char = targetText[i];
      Color color = NovaColors.textSecondary.withOpacity(0.2);
      FontWeight weight = FontWeight.normal;
      List<Shadow>? shadows;

      if (i < _inputText.length) {
        if (_inputText[i] == char) {
          color = NovaColors.accentLavender;
          weight = FontWeight.bold;
          shadows = [
            Shadow(
              color: NovaColors.accentLavender.withOpacity(0.5),
              blurRadius: 8,
            ),
          ];
        } else {
          color = Colors.redAccent;
          weight = FontWeight.bold;
          shadows = [
            Shadow(
              color: Colors.redAccent.withOpacity(0.4),
              blurRadius: 6,
            ),
          ];
        }
      } else if (i == _inputText.length) {
        // Current cursor position
        color = Colors.white;
        weight = FontWeight.bold;
      }

      spans.add(TextSpan(
        text: char,
        style: TextStyle(
          color: color,
          fontSize: 20,
          fontWeight: weight,
          shadows: shadows,
          height: 1.5,
        ),
      ));
    }
    return spans;
  }

  Widget _buildInputPrompt() {
    return const Padding(
      padding: EdgeInsets.only(top: 16),
      child: Text(
        'TAP TO TYPE',
        style: TextStyle(
          color: Colors.white24,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildResultsFooter() {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        children: [
          const Text(
            'TEST COMPLETED',
            style: TextStyle(
              color: NovaColors.accentLavender,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 16),
          NovaActionButton(
            label: 'VIEW RESULTS',
            onPressed: () {
              ref.read(learningSessionProvider.notifier).showResults();
            },
          ),
        ],
      ),
    );
  }
}
