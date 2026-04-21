import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../theme/nova_theme.dart';

class GlassSubjectCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final double progress;
  final VoidCallback onTap;

  const GlassSubjectCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(28),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: NovaTheme.glassDecoration(),
              child: Row(
                children: [
                  // Icon with soft glow
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: NovaColors.accentLavender.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      icon,
                      color: NovaColors.accentLavender,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 20),
                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Hero(
                          tag: 'subject_title_$title',
                          child: Material(
                            color: Colors.transparent,
                            child: Text(
                              title,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        // Minimalist progress bar
                        _buildProgressBar(context),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Percentage stat
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: const TextStyle(
                      fontFamily: 'NovaDisplay', // Mock font family refered as display-sm
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: NovaColors.accentLavender,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar(BuildContext context) {
    return Container(
      height: 6,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(3),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        child: Container(
          decoration: BoxDecoration(
            color: NovaColors.accentLavender,
            borderRadius: BorderRadius.circular(3),
            boxShadow: [
              BoxShadow(
                color: NovaColors.accentLavender.withOpacity(0.3),
                blurRadius: 10,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
