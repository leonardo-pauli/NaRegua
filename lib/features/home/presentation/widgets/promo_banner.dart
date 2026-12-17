import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Editorial Modern Barbershop hero block on Home.
/// Solid deep plum with burnt-orange precision bar and crisp typography —
/// zero decorative gradients or floating icon clutter.
class PromoBanner extends StatelessWidget {
  final Color primaryColor;
  final String? illustrationAsset;

  const PromoBanner({
    super.key,
    required this.primaryColor,
    this.illustrationAsset,
  });

  @override
  Widget build(BuildContext context) {
    return BouncyTap(
      onTap: () => Navigator.pushNamed(context, '/explore_barbers'),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 176),
        decoration: BoxDecoration(
          color: AppColors.darkNavy,
          borderRadius: AppRadius.card,
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Subtle architectural precision lines on the right
            Positioned.fill(
              child: CustomPaint(painter: _EditorialPrecisionPainter()),
            ),
            // Left burnt-orange precision bar
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(width: 4, color: AppColors.primaryOrange),
            ),
            if (illustrationAsset != null)
              Positioned(
                right: 16,
                bottom: 16,
                top: 16,
                child: Image.asset(illustrationAsset!, fit: BoxFit.contain),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                22,
                illustrationAsset != null ? 108 : 24,
                22,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 14,
                        height: 2,
                        color: AppColors.primaryOrange,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'NA RÉGUA',
                        style: TextStyle(
                          color: AppColors.orangeLight,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Seu corte no\nhorário certo.',
                    style: AppTheme.displayStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.12,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryOrange,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Agendar Agora',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.1,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditorialPrecisionPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;

    // Minimal geometric vertical hairlines on right side
    final x1 = size.width - 28;
    final x2 = size.width - 56;
    canvas.drawLine(Offset(x1, 16), Offset(x1, size.height - 16), linePaint);
    canvas.drawLine(Offset(x2, 36), Offset(x2, size.height - 16), linePaint);

    // Precision ruler ticks along top-right
    final tickPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..strokeWidth = 1;
    for (int i = 0; i < 8; i++) {
      final x = size.width - 20 - (i * 8.0);
      final h = i % 2 == 0 ? 10.0 : 5.0;
      canvas.drawLine(Offset(x, 0), Offset(x, h), tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
