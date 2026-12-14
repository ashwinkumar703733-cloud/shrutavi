import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';

/// Custom-drawn glowing purple soundwave icon paired with the Shrutivi title.
class ShrutiviLogo extends StatelessWidget {
  final double iconSize;
  final bool showTagline;

  const ShrutiviLogo({
    super.key,
    this.iconSize = 34,
    this.showTagline = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(iconSize * 0.3),
            gradient: LinearGradient(
              colors: [
                AppColors.electricViolet.withValues(alpha: 0.28),
                AppColors.deepViolet.withValues(alpha: 0.16),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: AppColors.softLavender.withValues(alpha: 0.45),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.electricViolet.withValues(alpha: 0.45),
                blurRadius: 16,
                spreadRadius: -2,
              ),
            ],
          ),
          padding: EdgeInsets.all(iconSize * 0.18),
          child: CustomPaint(
            painter: _WaveformPainter(),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppConstants.appName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: AppColors.textPrimary,
                  ),
            ),
            if (showTagline)
              Text(
                AppConstants.appTagline,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 10.5,
                      color: AppColors.softLavender,
                      letterSpacing: 0.5,
                    ),
              ),
          ],
        ),
      ],
    );
  }
}

class _WaveformPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const heights = [0.42, 0.78, 1.0, 0.65, 0.38];
    final barCount = heights.length;
    final barWidth = size.width / (barCount * 1.75);
    final gap = (size.width - barWidth * barCount) / (barCount - 1);

    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.softLavender, AppColors.electricViolet],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    for (var i = 0; i < barCount; i++) {
      final h = size.height * heights[i];
      final x = i * (barWidth + gap);
      final y = (size.height - h) / 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, barWidth, h),
        Radius.circular(barWidth / 2),
      );
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
