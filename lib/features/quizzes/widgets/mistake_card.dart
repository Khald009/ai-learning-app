import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../theme/nova_theme.dart';

class MistakeCard extends StatelessWidget {
  final String question;
  final String userAnswer;
  final String correctAnswer;
  final String aiReasoning;

  const MistakeCard({
    super.key,
    required this.question,
    required this.userAnswer,
    required this.correctAnswer,
    required this.aiReasoning,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: NovaTheme.glassDecoration(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Question Section
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  question,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),

              // 2. User Answer (Wrong - Red Glow)
              _buildAnswerSection(
                label: 'YOUR ANSWER',
                answer: userAnswer,
                glowColor: Colors.redAccent.withOpacity(0.3),
                textColor: Colors.redAccent,
              ),

              // 3. Correct Answer (Success - Green Glow)
              _buildAnswerSection(
                label: 'CORRECT ANSWER',
                answer: correctAnswer,
                glowColor: Colors.greenAccent.withOpacity(0.3),
                textColor: Colors.greenAccent,
                tonalOpacity: 0.04, // Slight tonal shift
              ),

              // 4. AI Reasoning (Tonal Shift)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: NovaColors.accentLavender.withOpacity(0.05), // Tonal Layering
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.auto_awesome_rounded, color: NovaColors.accentLavender, size: 16),
                        SizedBox(width: 8),
                        Text(
                          'AI REASONING',
                          style: TextStyle(
                            color: NovaColors.accentLavender,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      aiReasoning,
                      style: const TextStyle(
                        color: NovaColors.textSecondary,
                        fontSize: 13,
                        height: 1.5,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnswerSection({
    required String label,
    required String answer,
    required Color glowColor,
    required Color textColor,
    double tonalOpacity = 0.0,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(tonalOpacity),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: textColor.withOpacity(0.7),
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: glowColor,
                  blurRadius: 15,
                  spreadRadius: -2,
                ),
              ],
            ),
            child: Text(
              answer,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
