import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../theme/nova_theme.dart';

class NovaDashedUpload extends StatelessWidget {
  final VoidCallback onTap;
  final String? fileName;

  const NovaDashedUpload({
    super.key,
    required this.onTap,
    this.fileName,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 220,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.02),
          borderRadius: BorderRadius.circular(24),
        ),
        child: CustomPaint(
          painter: _DashedGlowPainter(
            color: NovaColors.accentLavender.withOpacity(0.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: NovaColors.accentLavender.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.cloud_upload_rounded,
                  color: NovaColors.accentLavender,
                  size: 32,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                fileName ?? 'Drop your lecture here',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'PDF, DOCX, JPG, PNG (Max 10MB)',
                style: TextStyle(
                  color: NovaColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedGlowPainter extends CustomPainter {
  final Color color;

  _DashedGlowPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      // Glow effect via MaskFilter
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 4);

    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(24),
      ));

    // Dashing logic
    const dashWidth = 8.0;
    const dashSpace = 8.0;
    final pathMetrics = path.computeMetrics();
    
    for (var metric in pathMetrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + dashWidth),
          paint,
        );
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
