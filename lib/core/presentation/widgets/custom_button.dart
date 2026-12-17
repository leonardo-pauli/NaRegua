import 'package:barber_flow/core/platform/app_haptics.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Botão arquitetônico do Na Régua — cantos precisos, cor sólida intencional
/// e resposta tátil discreta.
class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final bool isAccent;
  final IconData? icon;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.isAccent = false,
    this.icon,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _pressed = false;

  void _handlePress() {
    AppHaptics.lightImpact();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final enabled = !widget.isLoading && widget.onPressed != null;

    final labelContent = widget.isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(
                widget.isOutlined ? palette.textPrimary : AppColors.white,
              ),
            ),
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 18),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  widget.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    final Widget button;
    if (widget.isOutlined) {
      button = OutlinedButton(
        onPressed: enabled ? _handlePress : null,
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.textPrimary,
          side: BorderSide(color: palette.border, width: 1.3),
          minimumSize: const Size(double.infinity, 52),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.control),
        ),
        child: labelContent,
      );
    } else {
      final bgColor = widget.isAccent
          ? AppColors.primaryOrange
          : (context.isDarkMode ? AppColors.primaryOrange : AppColors.darkNavy);
      button = ElevatedButton(
        onPressed: enabled ? _handlePress : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: bgColor.withValues(alpha: 0.4),
          minimumSize: const Size(double.infinity, 52),
          elevation: 0,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.control),
        ),
        child: labelContent,
      );
    }

    return Listener(
      onPointerDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onPointerUp: enabled ? (_) => setState(() => _pressed = false) : null,
      onPointerCancel: enabled ? (_) => setState(() => _pressed = false) : null,
      child: AnimatedScale(
        scale: _pressed ? 0.985 : 1.0,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOutCubic,
        child: button,
      ),
    );
  }
}
