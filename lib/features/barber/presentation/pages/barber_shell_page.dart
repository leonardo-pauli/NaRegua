import 'package:barber_flow/core/di/injection_container.dart';
import 'package:barber_flow/core/presentation/cubit/navigation_cubit.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/app_bottom_nav_bar.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_state.dart';
import 'package:barber_flow/features/barber/presentation/pages/barber_agenda_page.dart';
import 'package:barber_flow/features/barber/presentation/pages/barber_dashboard_page.dart';
import 'package:barber_flow/features/barber/presentation/pages/barber_shop_profile_page.dart';
import 'package:barber_flow/features/barber/presentation/widgets/web_barber_sidebar.dart';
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
          final isDesktopWeb = ResponsiveLayout.isDesktopWeb(context);
          final tabStack = AnimatedTabStack(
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
          );

          if (isDesktopWeb) {
            return Scaffold(
              body: Row(
                children: [
                  WebBarberSidebar(
                    fallbackProfile: profile,
                    currentIndex: currentIndex,
                    onTabSelected: (index) {
                      context.read<NavigationCubit>().updateIndex(index);
                    },
                  ),
                  Expanded(child: tabStack),
                ],
              ),
            );
          }

          return Scaffold(
            body: tabStack,
            bottomNavigationBar: AppBottomNavBar(
              currentIndex: currentIndex,
              onTap: (index) {
                context.read<NavigationCubit>().updateIndex(index);
              },
              items: const [
                AppBottomNavItem(
                  icon: Icons.dashboard_outlined,
                  activeIcon: Icons.dashboard_rounded,
                  label: 'Painel',
                ),
                AppBottomNavItem(
                  icon: Icons.calendar_today_outlined,
                  activeIcon: Icons.calendar_today_rounded,
                  label: 'Agenda',
                ),
                AppBottomNavItem(
                  icon: Icons.storefront_outlined,
                  activeIcon: Icons.storefront_rounded,
                  label: 'Barbearia',
                ),
                AppBottomNavItem(
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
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
