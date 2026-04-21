import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../theme/nova_theme.dart';
import 'glowing_term.dart';

class StudyContentCard extends StatelessWidget {
  final String title;
  final String definition;
  final String example;
  final int index;

  const StudyContentCard({
    super.key,
    required this.title,
    required this.definition,
    required this.example,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    // Asymmetric breathing room logic: staggered horizontal padding
    final double leftPadding = index.isEven ? 24 : 48;
    final double rightPadding = index.isEven ? 48 : 24;

    return Padding(
      padding: EdgeInsets.only(
        left: leftPadding,
        right: rightPadding,
        bottom: 32,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: NovaTheme.glassDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Definition Section (Upper tonal layer)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GlowingTerm(
                        term: title.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 12,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        definition,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          height: 1.6,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Example Section (Lower tonal layer - slightly brighter navy shift)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04), // Tonal shift
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'EXAMPLE',
                        style: TextStyle(
                          color: NovaColors.textSecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        example,
                        style: const TextStyle(
                          color: NovaColors.textSecondary,
                          fontSize: 14,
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
      ),
    );
  }
}
