import 'package:flutter/material.dart';
import 'package:barber_flow/core/presentation/widgets/na_regua_ui.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/profile/presentation/widgets/profile_header_section.dart';

/// Editorial Modern Barbershop auth hero header — solid deep plum with
/// the official Na Régua logo mark.
class AuthHeader extends StatelessWidget {
  final double height;

  const AuthHeader({super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      color: AppColors.deepPlum,
      child: Stack(
        children: [
          const Positioned.fill(child: BarberPatternOverlay()),
          _buildBranding(),
        ],
      ),
    );
  }

  Widget _buildBranding() {
    return const Positioned(
      bottom: 58,
      left: 24,
      right: 24,
      child: Center(
        child: NaReguaLogo(height: 54),
      ),
    );
  }
}
