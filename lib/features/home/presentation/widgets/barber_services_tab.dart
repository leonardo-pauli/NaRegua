import 'package:flutter/material.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:cached_network_image/cached_network_image.dart';

class BarberServicesTab extends StatelessWidget {
  final BarberShop barberShop;

  const BarberServicesTab({super.key, required this.barberShop});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nossos Serviços',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.darkNavy,
          ),
        ),
        const SizedBox(height: 16),
        if (barberShop.services.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Text(
                'Nenhum serviço cadastrado',
                style: TextStyle(color: Colors.grey[400]),
              ),
            ),
          )
        else
          ...barberShop.services.map(
            (service) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildServiceItem(
                service.name,
                service.description,
                service.price,
                service.formattedDuration,
                service.imageUrl,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildServiceItem(
    String name,
    String description,
    double price,
    String duration,
    String imageUrl,
  ) {
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.scaffoldBg,
          backgroundImage: imageUrl.isNotEmpty
              ? CachedNetworkImageProvider(imageUrl)
              : null,
          onBackgroundImageError:
              imageUrl.isNotEmpty ? (exception, stackTrace) {} : null,
          child: imageUrl.isEmpty
              ? const Icon(
                  Icons.content_cut_rounded,
                  color: AppColors.primaryOrange,
                )
              : null,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.darkNavy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(color: Colors.grey[500], fontSize: 12),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.schedule, size: 13, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    duration,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Text(
          'R\$ ${price.toInt()}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: AppColors.darkNavy,
          ),
        ),
      ],
    );
  }
}
