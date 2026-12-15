import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/shop_cover_placeholder.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/pages/barber_detail_page.dart';
import 'package:barber_flow/features/home/presentation/state/favorites_state.dart';
import 'package:flutter/material.dart';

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
      width: 82,
      height: 82,
      child: imageUrl.isNotEmpty
          ? AppNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              errorWidget: (context, url, error) =>
                  const ShopCoverPlaceholder(
                    width: 82,
                    height: 82,
                    iconSize: 32,
                  ),
            )
          : const ShopCoverPlaceholder(
              width: 82,
              height: 82,
              iconSize: 32,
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
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.border),
          boxShadow: [
            if (!context.isDarkMode)
              BoxShadow(
                color: palette.cardShadow,
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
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
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                      color: palette.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: palette.brandOrange,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '$address ($distance)',
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Colors.amber,
                        size: 16,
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isOpen
                                ? const Color(0xFF10B981).withValues(alpha: 0.14)
                                : Colors.red.withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isOpen ? 'Aberto' : 'Fechado',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isOpen
                                  ? const Color(0xFF10B981)
                                  : Colors.redAccent,
                            ),
                          ),
                        ),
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
