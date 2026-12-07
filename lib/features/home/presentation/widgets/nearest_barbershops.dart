import 'package:flutter/material.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_card.dart';

class NearestBarbershops extends StatelessWidget {
  final List<BarberShop> shops;

  const NearestBarbershops({super.key, required this.shops});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF322C5C);
    final nearestShops = shops.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Barbearias Próximas',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 16),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: nearestShops.length,
          separatorBuilder: (context, index) => const SizedBox(height: 20),
          itemBuilder: (context, index) {
            final shop = nearestShops[index];
            return BarberCard(
              barberShop: shop,
              name: '${shop.name} - ${shop.subtitle}',
              address: shop.address,
              rating: shop.rating,
              distance: shop.distance,
              imageUrl: shop.imageUrl,
            );
          },
        ),
        const SizedBox(height: 24),
        Center(
          child: OutlinedButton(
            onPressed: () {
              Navigator.pushNamed(context, '/explore_barbers');
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryColor,
              side: const BorderSide(color: primaryColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Ver Todos',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_outward, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
