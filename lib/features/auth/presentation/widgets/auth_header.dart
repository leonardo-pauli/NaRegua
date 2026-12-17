import 'package:flutter/material.dart';
import 'package:barber_flow/core/presentation/widgets/app_icons.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/features/profile/presentation/widgets/profile_header_section.dart';

/// Editorial Modern Barbershop auth hero header — solid deep plum with
/// crisp architectural framing and burnt-orange precision rule.
class AuthHeader extends StatelessWidget {
  final double height;

  const AuthHeader({super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      color: AppColors.darkNavy,
      child: Stack(
        children: [
          const Positioned.fill(child: BarberPatternOverlay()),
          _buildBranding(),
        ],
      ),
    );
  }

  Widget _buildBranding() {
    return Positioned(
      bottom: 52,
      left: 0,
      right: 0,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.07),
              borderRadius: AppRadius.card,
              border: Border.all(
                color: AppColors.primaryOrange,
                width: 1.5,
              ),
            ),
            child: Center(
              child: AppIcons.scissorsComb(
                size: 32,
                color: AppColors.orangeLight,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'NA RÉGUA',
            style: AppTheme.displayStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.2,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 28,
            height: 2.5,
            color: AppColors.primaryOrange,
          ),
        ],
      ),
    );
  }
}
