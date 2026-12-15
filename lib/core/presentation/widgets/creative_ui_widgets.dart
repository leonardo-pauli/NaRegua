import 'dart:ui';

import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Signature "Na Régua" progress bar with subtle ruler tick marks and animated
/// orange gradient fill across booking steps.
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
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 10),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 8,
              width: double.infinity,
              child: Stack(
                children: [
                  Container(color: palette.surfaceElevated),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 340),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return FractionallySizedBox(
                        widthFactor: value,
                        heightFactor: 1,
                        alignment: Alignment.centerLeft,
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: AppColors.orangeAccentGradient,
                            borderRadius: BorderRadius.horizontal(
                              right: Radius.circular(999),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _RulerTicksPainter(
                        tickColor: context.isDarkMode
                            ? Colors.white.withValues(alpha: 0.22)
                            : AppColors.darkNavy.withValues(alpha: 0.16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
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
      final tickHeight = isMajor ? size.height * 0.72 : size.height * 0.42;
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

/// Ticket-style perforated divider with semicircular side notches.
class TicketDivider extends StatelessWidget {
  final Color notchColor;
  final Color dashColor;
  final double notchRadius;

  const TicketDivider({
    super.key,
    required this.notchColor,
    required this.dashColor,
    this.notchRadius = 9,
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
              size: const Size(double.infinity, 1.5),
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
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;

    const dashWidth = 6.0;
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

/// Compact "Aberto" / "Fechado" status badge with a gentle live pulsing green
/// indicator when open (automatically static in widget tests so pumpAndSettle
/// never stalls).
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
        duration: const Duration(milliseconds: 1400),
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
    const green = Color(0xFF10B981);
    final label = isOpen
        ? (widget.openLabel ?? 'Aberto')
        : (widget.closedLabel ?? 'Fechado');

    final bgColor = widget.solid
        ? (isOpen ? green : Colors.red.shade600)
        : (isOpen
              ? green.withValues(alpha: 0.14)
              : Colors.red.withValues(alpha: 0.13));

    final fgColor = widget.solid
        ? Colors.white
        : (isOpen ? green : Colors.redAccent);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: widget.solid ? 11 : 8,
        vertical: widget.solid ? 5 : 3,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(widget.solid ? 999 : 8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isOpen) ...[
            _buildPulseDot(widget.solid ? Colors.white : green),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: widget.solid ? 12 : 11,
              fontWeight: FontWeight.w700,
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
        width: 7,
        height: 7,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
    }
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final v = controller.value;
        return SizedBox(
          width: 10,
          height: 10,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 6 + (v * 4),
                height: 6 + (v * 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.35 * (1.0 - v * 0.6)),
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Frosted glass pill badge meant to sit cleanly over barbershop cover photos.
class GlassBadge extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const GlassBadge({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: AppColors.darkNavy.withValues(alpha: 0.62),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Layered concentric medallion for empty states.
class LayeredEmptyMedallion extends StatelessWidget {
  final IconData icon;
  final Color? accentColor;
  final double size;

  const LayeredEmptyMedallion({
    super.key,
    required this.icon,
    this.accentColor,
    this.size = 84,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final accent = accentColor ?? palette.brandOrange;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: palette.brandPurple.withValues(
                alpha: context.isDarkMode ? 0.14 : 0.08,
              ),
            ),
          ),
          Container(
            width: size * 0.74,
            height: size * 0.74,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: context.isDarkMode ? 0.18 : 0.13),
              border: Border.all(
                color: accent.withValues(alpha: 0.28),
                width: 1.5,
              ),
            ),
          ),
          Icon(icon, size: size * 0.38, color: accent),
        ],
      ),
    );
  }
}

/// Subtle ambient radial glow at the top of Dark Mode screens for depth.
class DarkAmbientGlow extends StatelessWidget {
  final double height;

  const DarkAmbientGlow({super.key, this.height = 220});

  @override
  Widget build(BuildContext context) {
    if (!context.isDarkMode) return const SizedBox.shrink();
    return IgnorePointer(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0.65, -0.85),
              radius: 1.15,
              colors: [
                AppColors.purpleVivid.withValues(alpha: 0.22),
                AppColors.primaryOrange.withValues(alpha: 0.08),
                Colors.transparent,
              ],
              stops: const [0.0, 0.48, 1.0],
            ),
          ),
        ),
      ),
    );
  }
}
