import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class NewspulseLogo extends StatelessWidget {
  final double size;
  final bool showWordmark;
  final Color? wordmarkColor;

  const NewspulseLogo({
    super.key,
    this.size = 56,
    this.showWordmark = false,
    this.wordmarkColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.navyPrimary,
            borderRadius: BorderRadius.circular(size * 0.24),
            border: Border.all(
              color: AppColors.royalBlue.withValues(alpha: 0.45),
              width: 1.5,
            ),
          ),
          child: CustomPaint(
            painter: _PulseEmblemPainter(),
          ),
        ),
        if (showWordmark) ...[
          const SizedBox(width: 12),
          Text(
            'Newspulse',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: wordmarkColor ?? AppColors.white,
                  letterSpacing: -0.4,
                ),
          ),
        ],
      ],
    );
  }
}

class _PulseEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final nPaint = Paint()
      ..color = AppColors.white
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final nPath = Path()
      ..moveTo(w * 0.26, h * 0.72)
      ..lineTo(w * 0.26, h * 0.28)
      ..lineTo(w * 0.74, h * 0.72)
      ..lineTo(w * 0.74, h * 0.28);

    canvas.drawPath(nPath, nPaint);

    final pulsePaint = Paint()
      ..color = AppColors.goldBright
      ..strokeWidth = w * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final pulsePath = Path()
      ..moveTo(w * 0.14, h * 0.52)
      ..lineTo(w * 0.34, h * 0.52)
      ..lineTo(w * 0.44, h * 0.68)
      ..lineTo(w * 0.55, h * 0.30)
      ..lineTo(w * 0.65, h * 0.58)
      ..lineTo(w * 0.86, h * 0.52);

    canvas.drawPath(pulsePath, pulsePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
