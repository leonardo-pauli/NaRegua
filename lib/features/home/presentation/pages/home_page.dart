import 'package:flutter/material.dart';
import 'package:barber_flow/features/home/domain/entities/mock_barber_data.dart';
import 'package:barber_flow/features/home/presentation/state/favorites_state.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_card.dart';
import 'package:barber_flow/features/home/presentation/widgets/home_header.dart';
import 'package:barber_flow/features/home/presentation/widgets/promo_banner.dart';
import 'package:barber_flow/features/home/presentation/widgets/active_booking_card.dart';
import 'package:barber_flow/features/home/presentation/widgets/home_search_and_filter.dart';
import 'package:barber_flow/features/home/presentation/widgets/nearest_barbershops.dart';
import 'package:barber_flow/features/home/presentation/widgets/recommended_barbershop.dart';
import 'package:barber_flow/features/home/presentation/widgets/find_barber_map.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/booking/presentation/state/booking_state.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF322C5C);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ValueListenableBuilder<List<BookingEntity>>(
          valueListenable: bookingStore,
          builder: (context, bookings, child) {
            final activeBooking = bookingStore.nextActiveBooking;
            final bool hasActiveBooking = activeBooking != null;

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    const HomeHeader(),
                    const SizedBox(height: 24),
                    if (hasActiveBooking)
                      ActiveBookingCard(activeBooking: activeBooking)
                    else
                      const PromoBanner(primaryColor: primaryColor),
                    const SizedBox(height: 24),
                    const HomeSearchAndFilter(),
                    const SizedBox(height: 32),
                    ValueListenableBuilder<Set<String>>(
                      valueListenable: favoritesStore,
                      builder: (context, _, _) {
                        final favorites = favoritesStore.favoriteShops(
                          mockBarberShops,
                        );
                        if (favorites.isEmpty) return const SizedBox.shrink();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Suas Favoritas',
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
                              itemCount: favorites.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 20),
                              itemBuilder: (context, index) {
                                final shop = favorites[index];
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
                            const SizedBox(height: 32),
                          ],
                        );
                      },
                    ),
                    const NearestBarbershops(),
                    const SizedBox(height: 32),
                    const RecommendedBarbershop(),
                    const SizedBox(height: 32),
                    const FindBarberMap(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
