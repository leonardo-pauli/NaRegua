import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/presentation/cubit/navigation_cubit.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/home/presentation/pages/home_page.dart';
import 'package:barber_flow/features/booking/presentation/pages/my_bookings_page.dart';
import 'package:barber_flow/features/profile/presentation/pages/profile_page.dart';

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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavigationCubit, int>(
      builder: (context, currentIndex) {
        return Scaffold(
          body: IndexedStack(
            index: currentIndex,
            children: const [
              HomePage(),
              MyBookingsPage(showBackButton: false),
              ProfilePage(),
            ],
          ),
          bottomNavigationBar: _buildBottomNav(context, currentIndex),
        );
      },
    );
  }

  Widget _buildBottomNav(BuildContext context, int currentIndex) {
    return BottomNavigationBar(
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
          icon: Icon(currentIndex == 0 ? Icons.home : Icons.home_outlined),
          label: 'Início',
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
          icon: Icon(currentIndex == 2 ? Icons.person : Icons.person_outline),
          label: 'Perfil',
        ),
      ],
    );
  }
}
