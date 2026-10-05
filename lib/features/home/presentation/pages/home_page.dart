import 'package:flutter/material.dart';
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
        child: ValueListenableBuilder<BookingEntity?>(
          valueListenable: activeBookingNotifier,
          builder: (context, activeBooking, child) {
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
