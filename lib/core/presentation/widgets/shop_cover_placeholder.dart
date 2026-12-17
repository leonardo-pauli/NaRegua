import 'package:barber_flow/core/presentation/widgets/app_icons.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Architectural solid deep-plum cover shown for barbershops without a photo.
/// Uses subtle geometric hairline framing inspired by razor precision instead
/// of decorative gradients.
class ShopCoverPlaceholder extends StatelessWidget {
  final double? width;
  final double? height;
  final double iconSize;

  const ShopCoverPlaceholder({
    super.key,
    this.width,
    this.height,
    this.iconSize = 32,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: AppColors.darkNavy,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _ArchitecturalGridPainter()),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIcons.scissorsComb(
                  size: iconSize,
                  color: Colors.white.withValues(alpha: 0.72),
                ),
                const SizedBox(height: 10),
                Container(
                  width: 24,
                  height: 2,
                  color: AppColors.primaryOrange,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArchitecturalGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1;

    // Inset hairline architectural frame
    const inset = 14.0;
    if (size.width > inset * 3 && size.height > inset * 3) {
      canvas.drawRect(
        Rect.fromLTRB(inset, inset, size.width - inset, size.height - inset),
        linePaint..style = PaintingStyle.stroke,
      );
    }

    // Subtle precision ticks on the top-right edge
    final tickPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..strokeWidth = 1;
    const tickSpacing = 8.0;
    for (int i = 0; i < 6; i++) {
      final x = size.width - 20 - (i * tickSpacing);
      if (x > inset) {
        final h = i % 2 == 0 ? 8.0 : 4.0;
        canvas.drawLine(Offset(x, inset), Offset(x, inset + h), tickPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
