import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/na_regua_ui.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_card.dart';
import 'package:flutter/material.dart';

class NearestBarbershops extends StatelessWidget {
  final List<BarberShop> shops;

  const NearestBarbershops({super.key, required this.shops});

  @override
  Widget build(BuildContext context) {
    final nearestShops = shops.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NaReguaSectionHeader(
          eyebrow: 'Por perto',
          title: 'Barbearias Próximas',
          actionLabel: 'Ver Todos',
          onActionTap: () => Navigator.pushNamed(context, '/explore_barbers'),
        ),
        const SizedBox(height: 10),
        const NaReguaPrecisionRule(),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: nearestShops.length,
          itemBuilder: (context, index) {
            final shop = nearestShops[index];
            return FadeSlideIn(
              delay: Duration(milliseconds: 45 * index),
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
      ],
    );
  }
}
