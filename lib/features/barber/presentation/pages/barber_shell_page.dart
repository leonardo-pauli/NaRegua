import 'package:barber_flow/core/di/injection_container.dart';
import 'package:barber_flow/core/presentation/cubit/navigation_cubit.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_state.dart';
import 'package:barber_flow/features/barber/presentation/pages/barber_agenda_page.dart';
import 'package:barber_flow/features/barber/presentation/pages/barber_dashboard_page.dart';
import 'package:barber_flow/features/barber/presentation/pages/barber_shop_profile_page.dart';
import 'package:barber_flow/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BarberShellPage extends StatelessWidget {
  final BarberProfileEntity profile;

  const BarberShellPage({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => NavigationCubit()),
        BlocProvider(
          create: (_) =>
              sl<BarberAgendaBloc>()..add(WatchBarberAgendaEvent(profile.id)),
        ),
      ],
      child: _BarberShellView(profile: profile),
    );
  }
}

class _BarberShellView extends StatelessWidget {
  final BarberProfileEntity profile;

  const _BarberShellView({required this.profile});

  @override
  Widget build(BuildContext context) {
    return BlocListener<BarberShopBloc, BarberShopState>(
      listener: (context, state) {
        if (state is BarberShopLoaded) {
          if (state.actionError != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.actionError!),
                backgroundColor: Colors.red.shade700,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                margin: const EdgeInsets.all(16),
              ),
            );
          } else if (state.actionSuccessMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.actionSuccessMessage!),
                backgroundColor: Colors.green.shade700,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                margin: const EdgeInsets.all(16),
              ),
            );
          }
        }
      },
      child: BlocBuilder<NavigationCubit, int>(
        builder: (context, currentIndex) {
          return Scaffold(
            body: IndexedStack(
              index: currentIndex,
              children: [
                BarberDashboardPage(profile: profile),
                BarberAgendaPage(
                  barberShopId: profile.id,
                  profile: profile,
                ),
                BarberShopProfilePage(profile: profile),
                const ProfilePage(),
              ],
            ),
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: currentIndex,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: AppColors.primaryOrange,
              unselectedItemColor: Colors.grey[400],
              showUnselectedLabels: true,
              selectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.normal,
                fontSize: 12,
              ),
              onTap: (index) {
                context.read<NavigationCubit>().updateIndex(index);
              },
              items: [
                BottomNavigationBarItem(
                  icon: Icon(
                    currentIndex == 0
                        ? Icons.dashboard_rounded
                        : Icons.dashboard_outlined,
                  ),
                  label: 'Painel',
                ),
                BottomNavigationBarItem(
                  icon: Icon(
                    currentIndex == 1
                        ? Icons.calendar_today
                        : Icons.calendar_today_outlined,
                  ),
                  label: 'Agenda',
                ),
                BottomNavigationBarItem(
                  icon: Icon(
                    currentIndex == 2
                        ? Icons.storefront_rounded
                        : Icons.storefront_outlined,
                  ),
                  label: 'Barbearia',
                ),
                BottomNavigationBarItem(
                  icon: Icon(
                    currentIndex == 3 ? Icons.person : Icons.person_outline,
                  ),
                  label: 'Perfil',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
