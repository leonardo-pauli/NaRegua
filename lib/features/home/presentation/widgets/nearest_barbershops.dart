import 'package:flutter/material.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_card.dart';

class NearestBarbershops extends StatelessWidget {
  const NearestBarbershops({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF322C5C);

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
        Builder(
          builder: (context) {
            const barbers = [
              {
                'name': 'Barbearia Alana - Corte & Spa',
                'address': 'Pinheiros, São Paulo',
                'distance': '1.2 km',
                'rating': 4.8,
                'image':
                    'https://images.unsplash.com/photo-1585747860715-2ba37e788b70?q=80&w=150&auto=format&fit=crop',
              },
              {
                'name': 'Hercha Barbershop - Estilo & Barba',
                'address': 'Vila Madalena, São Paulo',
                'distance': '2.5 km',
                'rating': 5.0,
                'image':
                    'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?q=80&w=150&auto=format&fit=crop',
              },
              {
                'name': 'Barber King - Cortes Clássicos',
                'address': 'Jardins, São Paulo',
                'distance': '3.8 km',
                'rating': 4.7,
                'image':
                    'https://images.unsplash.com/photo-1622286342621-4bd786c2447c?q=80&w=150&auto=format&fit=crop',
              },
            ];

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: barbers.length,
              separatorBuilder: (context, index) => const SizedBox(height: 20),
              itemBuilder: (context, index) {
                final barber = barbers[index];
                return BarberCard(
                  name: barber['name'] as String,
                  address: barber['address'] as String,
                  rating: barber['rating'] as double,
                  distance: barber['distance'] as String,
                  imageUrl: barber['image'] as String,
                );
              },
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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Ver Todos',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_outward, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
