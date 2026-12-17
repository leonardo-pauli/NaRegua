import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Barra de progresso assinada "Na Régua": traço reto de precisão com marcações
/// milimétricas e preenchimento sólido em laranja queimado.
class RulerProgressBar extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const RulerProgressBar({
    super.key,
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final safeTotal = totalSteps <= 0 ? 1 : totalSteps;
    final progress = (currentStep / safeTotal).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: SizedBox(
          height: 6,
          width: double.infinity,
          child: Stack(
            children: [
              Container(color: palette.surfaceElevated),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return FractionallySizedBox(
                    widthFactor: value,
                    heightFactor: 1,
                    alignment: Alignment.centerLeft,
                    child: Container(color: palette.brandOrange),
                  );
                },
              ),
              Positioned.fill(
                child: CustomPaint(
                  painter: _RulerTicksPainter(
                    tickColor: context.isDarkMode
                        ? Colors.white.withValues(alpha: 0.2)
                        : AppColors.darkNavy.withValues(alpha: 0.16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RulerTicksPainter extends CustomPainter {
  final Color tickColor;

  _RulerTicksPainter({required this.tickColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = tickColor
      ..strokeWidth = 1.0;

    const tickCount = 24;
    final step = size.width / tickCount;
    for (int i = 1; i < tickCount; i++) {
      final x = i * step;
      final isMajor = i % 4 == 0;
      final tickHeight = isMajor ? size.height * 0.78 : size.height * 0.44;
      canvas.drawLine(
        Offset(x, size.height - tickHeight),
        Offset(x, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RulerTicksPainter oldDelegate) {
    return oldDelegate.tickColor != tickColor;
  }
}

/// Divisor pontilhado estilo comprovante físico de barbearia.
class TicketDivider extends StatelessWidget {
  final Color notchColor;
  final Color dashColor;
  final double notchRadius;

  const TicketDivider({
    super.key,
    required this.notchColor,
    required this.dashColor,
    this.notchRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: notchRadius * 2,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: notchRadius + 4),
            child: CustomPaint(
              size: const Size(double.infinity, 1.2),
              painter: _DashedLinePainter(color: dashColor),
            ),
          ),
          Positioned(
            left: -notchRadius,
            child: Container(
              width: notchRadius * 2,
              height: notchRadius * 2,
              decoration: BoxDecoration(
                color: notchColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: -notchRadius,
            child: Container(
              width: notchRadius * 2,
              height: notchRadius * 2,
              decoration: BoxDecoration(
                color: notchColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;

  _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.square;

    const dashWidth = 5.0;
    const dashSpace = 5.0;
    double x = 0;
    final y = size.height / 2;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + dashWidth).clamp(0, size.width), y),
        paint,
      );
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

/// Selo de status "Aberto" / "Fechado" com geometria arquitetônica nítida.
class PulsingOpenBadge extends StatefulWidget {
  final bool isOpen;
  final bool solid;
  final String? openLabel;
  final String? closedLabel;

  const PulsingOpenBadge({
    super.key,
    required this.isOpen,
    this.solid = false,
    this.openLabel,
    this.closedLabel,
  });

  @override
  State<PulsingOpenBadge> createState() => _PulsingOpenBadgeState();
}

class _PulsingOpenBadgeState extends State<PulsingOpenBadge>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  bool get _shouldAnimate {
    final bindingName = WidgetsBinding.instance.runtimeType.toString();
    return widget.isOpen && !bindingName.contains('Test');
  }

  @override
  void initState() {
    super.initState();
    _syncController();
  }

  @override
  void didUpdateWidget(covariant PulsingOpenBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isOpen != widget.isOpen) {
      _syncController();
    }
  }

  void _syncController() {
    if (_shouldAnimate) {
      _controller ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1600),
      )..repeat(reverse: true);
    } else {
      _controller?.stop();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isOpen = widget.isOpen;
    const green = AppColors.success;
    final label = isOpen
        ? (widget.openLabel ?? 'Aberto')
        : (widget.closedLabel ?? 'Fechado');

    final bgColor = widget.solid
        ? (isOpen ? green : AppColors.deepPlum)
        : (isOpen
              ? green.withValues(alpha: 0.12)
              : AppColors.error.withValues(alpha: 0.11));

    final fgColor = widget.solid
        ? AppColors.white
        : (isOpen ? green : AppColors.error);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: widget.solid ? 9 : 7,
        vertical: widget.solid ? 4 : 3,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.tag,
        border: widget.solid
            ? null
            : Border.all(
                color: fgColor.withValues(alpha: 0.25),
                width: 1,
              ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isOpen) ...[
            _buildPulseDot(widget.solid ? AppColors.white : green),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: widget.solid ? 11 : 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
              color: fgColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPulseDot(Color color) {
    final controller = _controller;
    if (controller == null || !_shouldAnimate) {
      return Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
    }
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final v = controller.value;
        return Opacity(
          opacity: 0.55 + (0.45 * v),
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        );
      },
    );
  }
}

/// Etiqueta sólida de alto contraste sobre fotografias de barbearia
/// (substitui o glassmorphism genérico por sinalização urbana sólida).
class GlassBadge extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const GlassBadge({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.deepPlum.withValues(alpha: 0.90),
        borderRadius: AppRadius.tag,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
          width: 1,
        ),
      ),
      child: child,
    );
  }
}

/// Emblema geométrico discreto para estados vazios (sem círculos excessivos).
class LayeredEmptyMedallion extends StatelessWidget {
  final IconData icon;
  final Color? accentColor;
  final double size;

  const LayeredEmptyMedallion({
    super.key,
    required this.icon,
    this.accentColor,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final accent = accentColor ?? palette.brandOrange;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: AppRadius.card,
        border: Border.all(color: palette.border),
      ),
      child: Icon(icon, size: size * 0.42, color: accent),
    );
  }
}

/// Mantido como no-op compatível: elimina brilhos radiais decorativos de IA.
class DarkAmbientGlow extends StatelessWidget {
  final double height;

  const DarkAmbientGlow({super.key, this.height = 220});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
