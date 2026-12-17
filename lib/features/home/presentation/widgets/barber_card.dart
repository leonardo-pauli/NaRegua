import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/creative_ui_widgets.dart';
import 'package:barber_flow/core/presentation/widgets/shop_cover_placeholder.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/pages/barber_detail_page.dart';
import 'package:barber_flow/features/home/presentation/state/favorites_state.dart';
import 'package:flutter/material.dart';

/// Clean editorial barbershop row — crisp architectural photography thumbnail,
/// Space Grotesk heading, flat hairline divider surface, zero heavy shadows.
class BarberCard extends StatelessWidget {
  final BarberShop? barberShop;
  final String name;
  final String address;
  final double rating;
  final String distance;
  final String imageUrl;
  final String? heroTag;

  const BarberCard({
    super.key,
    this.barberShop,
    required this.name,
    required this.address,
    required this.rating,
    required this.distance,
    required this.imageUrl,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isOpen = barberShop?.isCurrentlyOpen() ?? true;

    final cover = SizedBox(
      width: 84,
      height: 84,
      child: imageUrl.isNotEmpty
          ? AppNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              errorWidget: (_, _, _) => const ShopCoverPlaceholder(
                width: 84,
                height: 84,
                iconSize: 28,
              ),
            )
          : const ShopCoverPlaceholder(
              width: 84,
              height: 84,
              iconSize: 28,
            ),
    );

    return BouncyTap(
      onTap: () {
        Navigator.pushNamed(
          context,
          '/barber_detail',
          arguments: barberShop != null && heroTag != null
              ? BarberDetailArgs(barberShop: barberShop!, heroTag: heroTag)
              : barberShop,
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: palette.border),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: heroTag != null
                  ? Hero(tag: heroTag!, child: cover)
                  : cover,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTheme.displayStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    distance.trim().isNotEmpty
                        ? '$address · $distance'
                        : address,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: palette.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.primaryOrange,
                        size: 15,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        rating.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                      if (barberShop != null) ...[
                        const SizedBox(width: 10),
                        PulsingOpenBadge(isOpen: isOpen),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (barberShop != null)
              ValueListenableBuilder<Set<String>>(
                valueListenable: favoritesStore,
                builder: (context, _, _) {
                  final isFav = favoritesStore.isFavorite(barberShop!.id);
                  return AnimatedFavoriteHeart(
                    isFavorite: isFav,
                    onToggle: () =>
                        favoritesStore.toggleFavorite(barberShop!.id),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
