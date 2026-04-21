import 'dart:math';
import 'package:flutter/material.dart';
import '../../../theme/nova_theme.dart';

class GlowingCircularProgress extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final String label;
  final String stat;
  final IconData icon;

  const GlowingCircularProgress({
    super.key,
    required this.progress,
    required this.label,
    required this.stat,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 20),
      padding: const EdgeInsets.all(20),
      decoration: NovaTheme.tonalDecoration(opacity: 0.03),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              // Glowing Shadow Circle
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: NovaColors.accentLavender.withOpacity(0.15),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
              // Custom Painter for the progress arc
              SizedBox(
                width: 80,
                height: 80,
                child: CustomPaint(
                  painter: _ProgressPainter(
                    progress: progress,
                    color: NovaColors.accentLavender,
                  ),
                ),
              ),
              Icon(
                icon,
                color: NovaColors.accentLavender,
                size: 28,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            stat,
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _ProgressPainter extends CustomPainter {
  final double progress;
  final Color color;

  _ProgressPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2);

    final bgPaint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    // Draw background circle
    canvas.drawCircle(center, radius, bgPaint);

    // Draw progress arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
