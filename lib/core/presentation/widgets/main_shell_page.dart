import 'package:barber_flow/core/presentation/cubit/navigation_cubit.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/app_bottom_nav_bar.dart';
import 'package:barber_flow/core/presentation/widgets/web_client_navbar.dart';
import 'package:barber_flow/features/booking/presentation/pages/my_bookings_page.dart';
import 'package:barber_flow/features/home/presentation/pages/home_page.dart';
import 'package:barber_flow/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MainShellPage extends StatelessWidget {
  const MainShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NavigationCubit(),
      child: const MainShellView(),
    );
  }
}

class MainShellView extends StatelessWidget {
  const MainShellView({super.key});

  static const _navItems = [
    AppBottomNavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Início',
    ),
    AppBottomNavItem(
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_today_rounded,
      label: 'Agenda',
    ),
    AppBottomNavItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Perfil',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktopWeb = ResponsiveLayout.isDesktopWeb(context);

    return BlocBuilder<NavigationCubit, int>(
      builder: (context, currentIndex) {
        return Scaffold(
          appBar: isDesktopWeb
              ? WebClientNavbar(
                  currentIndex: currentIndex,
                  onTabSelected: (index) {
                    context.read<NavigationCubit>().updateIndex(index);
                  },
                )
              : null,
          body: AnimatedTabStack(
            index: currentIndex,
            children: const [
              HomePage(),
              MyBookingsPage(showBackButton: false),
              ProfilePage(),
            ],
          ),
          bottomNavigationBar: isDesktopWeb
              ? null
              : AppBottomNavBar(
                  currentIndex: currentIndex,
                  items: _navItems,
                  onTap: (index) {
                    context.read<NavigationCubit>().updateIndex(index);
                  },
                ),
        );
      },
    );
  }
}
