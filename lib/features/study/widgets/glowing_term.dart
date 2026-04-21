import 'package:flutter/material.dart';
import '../../../theme/nova_theme.dart';

class GlowingTerm extends StatelessWidget {
  final String term;
  final TextStyle? style;

  const GlowingTerm({
    super.key,
    required this.term,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: NovaColors.accentLavender.withOpacity(0.05),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        term,
        style: (style ?? const TextStyle()).copyWith(
          color: NovaColors.accentLavender,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              color: NovaColors.accentLavender.withOpacity(0.5),
              blurRadius: 8,
              offset: Offset.zero,
            ),
          ],
        ),
      ),
    );
  }
}
