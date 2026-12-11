import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/utils/external_launcher.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/state/favorites_state.dart';

class BarberDetailHeader extends StatelessWidget {
  final BarberShop barberShop;

  const BarberDetailHeader({super.key, required this.barberShop});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCoverImage(),
        const SizedBox(height: 16),
        _buildTitleAndInfo(),
        const SizedBox(height: 24),
        _buildActionButtons(context),
      ],
    );
  }

  Widget _buildCoverImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          barberShop.imageUrl.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: barberShop.imageUrl,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorWidget: (context, url, error) {
                    return Container(
                      height: 220,
                      width: double.infinity,
                      color: Colors.grey[200],
                      child: const Icon(Icons.broken_image, color: Colors.grey),
                    );
                  },
                )
              : Container(
                  height: 220,
                  width: double.infinity,
                  color: Colors.grey[200],
                  child: const Icon(
                    Icons.storefront,
                    size: 64,
                    color: AppColors.primaryOrange,
                  ),
                ),
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: barberShop.isOpen ? const Color(0xFF10B981) : Colors.red,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                barberShop.isOpen ? 'Aberto' : 'Fechado',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleAndInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${barberShop.name} - ${barberShop.subtitle}',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF111827),
            height: 1.3,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(Icons.location_on, size: 16, color: Colors.grey[400]),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                '${barberShop.address} (${barberShop.distance})',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.star, color: Colors.grey[400], size: 16),
            const SizedBox(width: 4),
            Text(
              barberShop.rating.toStringAsFixed(1),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '(${barberShop.reviewsCount})',
              style: TextStyle(fontSize: 14, color: Colors.grey[400]),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildActionButton(
          Icons.place,
          'Mapa',
          Colors.blue,
          onTap: () {
            ExternalLauncher.openMaps(
              context,
              address: barberShop.address,
              latitude: barberShop.latitude,
              longitude: barberShop.longitude,
            );
          },
        ),
        _buildActionButton(
          Icons.chat,
          'WhatsApp',
          const Color(0xFF25D366),
          onTap: () {
            ExternalLauncher.openWhatsApp(
              context,
              phoneNumber: barberShop.phoneNumber,
              message:
                  'Olá! Vi a ${barberShop.name} no Na Régua e gostaria de tirar uma dúvida.',
            );
          },
        ),
        _buildActionButton(Icons.share, 'Compartilhar', AppColors.darkNavy),
        ValueListenableBuilder<Set<String>>(
          valueListenable: favoritesStore,
          builder: (context, _, _) {
            final isFav = favoritesStore.isFavorite(barberShop.id);
            return _buildActionButton(
              isFav ? Icons.favorite : Icons.favorite_border,
              isFav ? 'Favoritado' : 'Favorito',
              isFav ? Colors.red : Colors.grey[600]!,
              onTap: () {
                favoritesStore.toggleFavorite(barberShop.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isFav
                          ? '${barberShop.name} removida dos favoritos.'
                          : '${barberShop.name} salva nos favoritos!',
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionButton(
    IconData icon,
    String label,
    Color iconColor, {
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap ?? () {},
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
