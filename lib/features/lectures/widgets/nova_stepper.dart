import 'package:flutter/material.dart';
import '../../../theme/nova_theme.dart';

class NovaStepper extends StatelessWidget {
  final int totalSteps;
  final int currentStep; // 0-indexed

  const NovaStepper({
    super.key,
    this.totalSteps = 3,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps * 2 - 1, (index) {
        if (index.isEven) {
          final stepIndex = index ~/ 2;
          final isActive = stepIndex <= currentStep;
          return _buildStepIcon(context, stepIndex + 1, isActive);
        } else {
          final isCompleted = (index ~/ 2) < currentStep;
          return Expanded(child: _buildLine(isCompleted));
        }
      }),
    );
  }

  Widget _buildStepIcon(BuildContext context, int stepNumber, bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: isActive ? NovaColors.accentLavender : NovaColors.surfaceContainerLow,
        shape: BoxShape.circle,
        boxShadow: isActive ? [
          BoxShadow(
            color: NovaColors.accentLavender.withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 2,
          )
        ] : [],
      ),
      child: Center(
        child: Text(
          '$stepNumber',
          style: TextStyle(
            color: isActive ? NovaColors.background : Color(0xFF4A5565),
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildLine(bool isCompleted) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: 2,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isCompleted ? NovaColors.accentLavender.withOpacity(0.5) : NovaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }
}
