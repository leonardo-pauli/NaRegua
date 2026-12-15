import 'package:flutter/material.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';

class BarberServicesTab extends StatelessWidget {
  final BarberShop barberShop;

  const BarberServicesTab({super.key, required this.barberShop});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nossos Serviços',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        if (barberShop.services.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Text(
                'Nenhum serviço cadastrado',
                style: TextStyle(color: palette.textMuted),
              ),
            ),
          )
        else
          ...barberShop.services.map(
            (service) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _buildServiceItem(
                context,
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
    BuildContext context,
    String name,
    String description,
    double price,
    String duration,
    String imageUrl,
  ) {
    final palette = context.palette;
    final imageProvider = AppImageHelper.imageProvider(imageUrl);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: palette.surfaceElevated,
            backgroundImage: imageProvider,
            onBackgroundImageError:
                imageProvider != null ? (exception, stackTrace) {} : null,
            child: imageProvider == null
                ? Icon(
                    Icons.content_cut_rounded,
                    color: palette.brandOrange,
                  )
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15.5,
                    color: palette.textPrimary,
                  ),
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: TextStyle(color: palette.textSecondary, fontSize: 12),
                  ),
                ],
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.schedule, size: 13, color: palette.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      duration,
                      style: TextStyle(
                        color: palette.textSecondary,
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
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: palette.brandOrange,
            ),
          ),
        ],
      ),
    );
  }
}
