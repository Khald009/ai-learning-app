import 'package:flutter/material.dart';
import '../../theme/nova_theme.dart';
import 'widgets/quiz_option_tile.dart';
import 'widgets/nova_progress_bar.dart';
import 'widgets/quiz_results_card.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentQuestionIndex = 0;
  int? _selectedOptionIndex;
  int _score = 0;
  bool _isQuizFinished = false;

  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'What is the primary background color of Nova Academy?',
      'options': ['Ocean Blue', 'Deep Navy', 'Midnight Black', 'Slate Grey'],
      'correctIndex': 1,
    },
    {
      'question': 'Which design rule is strictly followed in the Ethereal system?',
      'options': ['1px Borders', 'High Contrast Outlines', 'No-Line Rule', 'Material Shadows'],
      'correctIndex': 2,
    },
    {
      'question': 'What effect is used for high-end surface cards?',
      'options': ['Glassmorphism', 'Neumorphism', 'Skeuomorphism', 'Flat Design'],
      'correctIndex': 0,
    },
  ];

  void _nextQuestion() {
    if (_selectedOptionIndex == _questions[_currentQuestionIndex]['correctIndex']) {
      _score++;
    }

    setState(() {
      if (_currentQuestionIndex < _questions.length - 1) {
        _currentQuestionIndex++;
        _selectedOptionIndex = null;
      } else {
        _isQuizFinished = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isQuizFinished) {
      return Scaffold(
        body: QuizResultsCard(
          score: _score,
          total: _questions.length,
          onReset: () => Navigator.pop(context),
        ),
      );
    }

    final currentQuestion = _questions[_currentQuestionIndex];
    final progress = (_currentQuestionIndex + 1) / _questions.length;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top Progress Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: NovaProgressBar(progress: progress),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'QUESTION ${_currentQuestionIndex + 1} OF ${_questions.length}',
                      style: const TextStyle(
                        color: NovaColors.accentLavender,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.0,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      currentQuestion['question'],
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 28),
                    ),
                    const SizedBox(height: 48),
                    ...List.generate(
                      currentQuestion['options'].length,
                      (index) => QuizOptionTile(
                        text: currentQuestion['options'][index],
                        isSelected: _selectedOptionIndex == index,
                        onTap: () => setState(() => _selectedOptionIndex = index),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _selectedOptionIndex != null
          ? Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: const LinearGradient(
                  colors: [NovaColors.accentLavender, NovaColors.accentPurple],
                ),
                boxShadow: [
                  BoxShadow(
                    color: NovaColors.accentLavender.withOpacity(0.4),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: InkWell(
                onTap: _nextQuestion,
                borderRadius: BorderRadius.circular(30),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'NEXT',
                      style: TextStyle(
                        color: NovaColors.background,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward_ios_rounded, size: 16, color: NovaColors.background),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}
