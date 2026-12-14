import 'package:flutter/material.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/shop_cover_placeholder.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/state/favorites_state.dart';

class BarberCard extends StatelessWidget {
  final BarberShop? barberShop;
  final String name;
  final String address;
  final double rating;
  final String distance;
  final String imageUrl;

  const BarberCard({
    super.key,
    this.barberShop,
    required this.name,
    required this.address,
    required this.rating,
    required this.distance,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          '/barber_detail',
          arguments: barberShop,
        );
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 80,
              height: 80,
              child: imageUrl.isNotEmpty
                  ? AppNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) =>
                          const ShopCoverPlaceholder(
                            width: 80,
                            height: 80,
                            iconSize: 32,
                          ),
                    )
                  : const ShopCoverPlaceholder(
                      width: 80,
                      height: 80,
                      iconSize: 32,
                    ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 14,
                      color: Color(0xFF9CA3AF),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '$address ($distance)',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF9CA3AF),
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
                    const Icon(Icons.star, color: Color(0xFF9CA3AF), size: 14),
                    const SizedBox(width: 4),
                    Text(
                      rating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                    if (barberShop != null) ...[
                      const SizedBox(width: 10),
                      Text(
                        barberShop!.isCurrentlyOpen() ? 'Aberto' : 'Fechado',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: barberShop!.isCurrentlyOpen()
                              ? const Color(0xFF10B981)
                              : Colors.red[400],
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
                return IconButton(
                  onPressed: () =>
                      favoritesStore.toggleFavorite(barberShop!.id),
                  icon: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? Colors.red : Colors.grey[400],
                  ),
                  tooltip: isFav
                      ? 'Remover dos favoritos'
                      : 'Adicionar aos favoritos',
                );
              },
            ),
        ],
      ),
    );
  }
}
