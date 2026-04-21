import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../theme/nova_theme.dart';
import '../../lectures/widgets/nova_action_button.dart';

import '../mistake_review_screen.dart';

class QuizResultsCard extends StatelessWidget {
  final int score;
  final int total;
  final VoidCallback onReset;

  const QuizResultsCard({
    super.key,
    required this.score,
    required this.total,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = (score / total * 100).toInt();
    final bool isMastery = score == total;

    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.all(40),
            decoration: NovaTheme.glassDecoration(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isMastery) ...[
                  const Icon(Icons.workspace_premium_rounded, color: Colors.amberAccent, size: 64),
                  const SizedBox(height: 16),
                  const Text(
                    'SUBJECT MASTERY',
                    style: TextStyle(
                      color: Colors.amberAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.5,
                    ),
                  ),
                ] else ...[
                  const Text(
                    'QUIZ COMPLETE',
                    style: TextStyle(
                      color: NovaColors.accentLavender,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.0,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  '$percentage%',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontSize: 80,
                    color: isMastery ? Colors.amberAccent : Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  isMastery 
                    ? 'Perfect score! You\'ve mastered this content.'
                    : 'You got $score out of $total correct.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 48),
                
                if (!isMastery) ...[
                  NovaActionButton(
                    label: 'Review Mistakes',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const MistakeReviewScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                
                NovaActionButton(
                  label: 'Back to Dashboard',
                  onPressed: onReset,
                  color: isMastery ? Colors.amberAccent : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
