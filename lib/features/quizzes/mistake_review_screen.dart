import 'package:flutter/material.dart';
import '../../theme/nova_theme.dart';
import 'widgets/mistake_card.dart';
import '../lectures/widgets/nova_action_button.dart';

class MistakeReviewScreen extends StatelessWidget {
  const MistakeReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> _mockMistakes = [
      {
        'question': 'Which of the following describes the function of Crystal Violet in a Gram stain procedure?',
        'userAnswer': 'A counterstain that colors Gram-negative cells.',
        'correctAnswer': 'The primary stain that binds to peptidoglycan in both cell types.',
        'aiReasoning': 'Crystal Violet is the first reagent used. It colors all cells purple initially. The counterstain (Safranin) is only applied after decolorization to reveal Gram-negative bacteria.',
      },
      {
        'question': 'What is the composition of the fungal cell wall, and how does it differ from plants?',
        'userAnswer': 'Cellulose, identical to terrestrial plant life.',
        'correctAnswer': 'Chitin, providing structural rigidity without cellulose.',
        'aiReasoning': 'Fungi are phylogenetically distinct from plants. Chitin is a fibrous substance consisting of polysaccharides, which is also found in the exoskeletons of arthropods.',
      },
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                    padding: EdgeInsets.zero,
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'MISTAKE ANALYSIS',
                        style: TextStyle(
                          color: NovaColors.accentLavender,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2.0,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Cognitive Review',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Mistake List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                physics: const BouncingScrollPhysics(),
                itemCount: _mockMistakes.length,
                itemBuilder: (context, index) {
                  final mistake = _mockMistakes[index];
                  return MistakeCard(
                    question: mistake['question']!,
                    userAnswer: mistake['userAnswer']!,
                    correctAnswer: mistake['correctAnswer']!,
                    aiReasoning: mistake['aiReasoning']!,
                  );
                },
              ),
            ),

            // Footer Action
            Padding(
              padding: const EdgeInsets.all(24),
              child: NovaActionButton(
                label: 'Finish Review',
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
