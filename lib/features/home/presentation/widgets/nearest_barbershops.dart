import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_card.dart';
import 'package:flutter/material.dart';

class NearestBarbershops extends StatelessWidget {
  final List<BarberShop> shops;

  const NearestBarbershops({super.key, required this.shops});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final nearestShops = shops.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Barbearias Próximas',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: nearestShops.length,
          separatorBuilder: (context, index) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            final shop = nearestShops[index];
            return FadeSlideIn(
              delay: Duration(milliseconds: 50 * index),
              child: BarberCard(
                barberShop: shop,
                heroTag: 'nearest-${shop.id}',
                name: '${shop.name} - ${shop.subtitle}',
                address: shop.address,
                rating: shop.rating,
                distance: shop.distance,
                imageUrl: shop.imageUrl,
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        Center(
          child: OutlinedButton(
            onPressed: () {
              Navigator.pushNamed(context, '/explore_barbers');
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: palette.brandPurple,
              side: BorderSide(color: palette.brandPurple.withValues(alpha: 0.6)),
              minimumSize: const Size(0, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Ver Todos',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_outward_rounded, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
