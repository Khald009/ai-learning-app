import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../theme/nova_theme.dart';

class QuizOptionTile extends StatelessWidget {
  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  const QuizOptionTile({
    super.key,
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(24),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              decoration: BoxDecoration(
                color: isSelected 
                    ? NovaColors.accentLavender.withOpacity(0.15) 
                    : NovaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(24),
                boxShadow: isSelected ? [
                  BoxShadow(
                    color: NovaColors.accentLavender.withOpacity(0.2),
                    blurRadius: 20,
                    spreadRadius: 1,
                  )
                ] : [],
              ),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected 
                          ? NovaColors.accentLavender 
                          : Colors.white.withOpacity(0.1),
                    ),
                    child: isSelected 
                        ? const Icon(Icons.check, size: 14, color: NovaColors.background)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      text,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.white.withOpacity(0.7),
                        fontSize: 16,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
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
}
