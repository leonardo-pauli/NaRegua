import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/cubit/home_barbers_cubit.dart';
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

  Future<void> _onRefresh(BuildContext context) async {
    final tasks = <Future<void>>[
      context.read<HomeBarbersCubit>().refresh(),
      bookingStore.refresh(),
    ];

    try {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthSuccess) {
        tasks.add(favoritesStore.syncWithUser(authState.user.uid));
      }
    } catch (_) {
      // AuthBloc may not be provided in isolated tests.
    }

    await Future.wait(tasks);
  }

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

            return AppRefreshIndicator(
              onRefresh: () => _onRefresh(context),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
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
                      BlocBuilder<HomeBarbersCubit, HomeBarbersState>(
                        builder: (context, state) {
                          if (state is HomeBarbersLoading) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 40),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primaryOrange,
                                ),
                              ),
                            );
                          }

                          if (state is HomeBarbersError) {
                            return _buildErrorCard(context, state.message);
                          }

                          final shops = state is HomeBarbersLoaded
                              ? state.shops
                              : const <BarberShop>[];

                          if (shops.isEmpty) {
                            return _buildEmptyShopsCard();
                          }

                          final topRecommended = shops.first;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ValueListenableBuilder<Set<String>>(
                                valueListenable: favoritesStore,
                                builder: (context, _, _) {
                                  final favorites = favoritesStore.favoriteShops(
                                    shops,
                                  );
                                  if (favorites.isEmpty) {
                                    return const SizedBox.shrink();
                                  }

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
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemCount: favorites.length,
                                        separatorBuilder: (_, _) =>
                                            const SizedBox(height: 20),
                                        itemBuilder: (context, index) {
                                          final shop = favorites[index];
                                          return BarberCard(
                                            barberShop: shop,
                                            name:
                                                '${shop.name} - ${shop.subtitle}',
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
                              NearestBarbershops(shops: shops),
                              const SizedBox(height: 32),
                              RecommendedBarbershop(shop: topRecommended),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 32),
                      const FindBarberMap(),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyShopsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.storefront_outlined,
            size: 44,
            color: AppColors.primaryOrange,
          ),
          SizedBox(height: 12),
          Text(
            'Nenhuma barbearia cadastrada ainda',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.darkNavy,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Assim que uma barbearia concluir o cadastro no Barber Flow, ela aparecerá aqui em tempo real.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.textGray),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(BuildContext context, String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            size: 40,
            color: AppColors.primaryOrange,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.darkNavy),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {
              context.read<HomeBarbersCubit>().startWatching();
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.darkNavy,
              side: const BorderSide(color: AppColors.darkNavy),
            ),
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}
