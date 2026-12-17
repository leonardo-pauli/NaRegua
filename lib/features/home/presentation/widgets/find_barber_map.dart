import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/na_regua_ui.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

class FindBarberMap extends StatelessWidget {
  const FindBarberMap({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = context.isDarkMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const NaReguaSectionHeader(
          eyebrow: 'Explorar região',
          title: 'Encontrar barbeiro próximo',
        ),
        const SizedBox(height: 10),
        const NaReguaPrecisionRule(),
        const SizedBox(height: 16),
        BouncyTap(
          onTap: () {
            Navigator.pushNamed(context, AppRouter.barbersMap);
          },
          child: ClipRRect(
            borderRadius: AppRadius.card,
            child: Container(
              height: 172,
              width: double.infinity,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurfaceElevated
                    : const Color(0xFFEBE8E0),
                borderRadius: AppRadius.card,
                border: Border.all(color: palette.border),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _StylizedMapGridPainter(isDark: isDark),
                    ),
                  ),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.darkNavy,
                        borderRadius: AppRadius.control,
                        border: Border.all(
                          color: AppColors.primaryOrange,
                          width: 1.5,
                        ),
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: AppColors.orangeLight,
                        size: 26,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 14,
                    right: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.primaryOrange
                            : AppColors.darkNavy,
                        borderRadius: AppRadius.control,
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Abrir mapa',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            Icons.arrow_outward_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StylizedMapGridPainter extends CustomPainter {
  final bool isDark;

  const _StylizedMapGridPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.08)
          : Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.square;

    final minorRoadPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.04)
          : Colors.white.withValues(alpha: 0.5)
      ..strokeWidth = 1.5;

    canvas.drawLine(
      Offset(0, size.height * 0.35),
      Offset(size.width, size.height * 0.25),
      roadPaint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.72),
      Offset(size.width, size.height * 0.62),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.28, 0),
      Offset(size.width * 0.36, size.height),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.68, 0),
      Offset(size.width * 0.60, size.height),
      roadPaint,
    );

    canvas.drawLine(
      Offset(0, size.height * 0.52),
      Offset(size.width, size.height * 0.48),
      minorRoadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.48, 0),
      Offset(size.width * 0.52, size.height),
      minorRoadPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _StylizedMapGridPainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}
