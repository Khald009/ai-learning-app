import 'package:flutter/material.dart';
import '../../../theme/nova_theme.dart';

class LectureCard extends StatelessWidget {
  final String title;
  final String date;
  final String duration;
  final VoidCallback onTap;
  final int index;

  const LectureCard({
    super.key,
    required this.title,
    required this.date,
    required this.duration,
    required this.onTap,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    // Editorial Asymmetric Padding
    final double leftPadding = index.isEven ? 32 : 16;
    final double rightPadding = index.isEven ? 16 : 32;

    return Padding(
      padding: EdgeInsets.fromLTRB(leftPadding, 0, rightPadding, 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: NovaColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              // Decorative Index / Order
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: NovaColors.accentLavender,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          date,
                          style: const TextStyle(
                            color: NovaColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: NovaColors.textSecondary.withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          duration,
                          style: const TextStyle(
                            color: NovaColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: NovaColors.textSecondary,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
