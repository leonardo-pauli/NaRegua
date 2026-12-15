import 'package:barber_flow/core/presentation/widgets/app_icons.dart';
import 'package:flutter/material.dart';

/// Custom purple gradient placeholder shown for barbershops without a cover photo.
class ShopCoverPlaceholder extends StatelessWidget {
  final double? width;
  final double? height;
  final double iconSize;

  const ShopCoverPlaceholder({
    super.key,
    this.width,
    this.height,
    this.iconSize = 36,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF5B2C8E),
            Color(0xFF321B54),
          ],
        ),
      ),
      child: Center(
        child: AppIcons.scissorsComb(
          size: iconSize,
          color: Colors.white.withValues(alpha: 0.78),
        ),
      ),
    );
  }
}
