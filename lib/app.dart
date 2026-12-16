import 'package:barber_flow/core/constants/app_constants.dart';
import 'package:barber_flow/core/di/injection_container.dart';
import 'package:barber_flow/core/platform/app_scroll_behavior.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/services/notification_service.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/core/theme/theme_controller.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_event.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_event.dart';
import 'package:barber_flow/features/booking/presentation/widgets/client_bookings_sync_bridge.dart';
import 'package:barber_flow/features/home/presentation/cubit/home_barbers_cubit.dart';
import 'package:barber_flow/features/home/presentation/state/favorites_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class App extends StatelessWidget {
  const App({super.key});

  static const _authRoutes = {
    AppRouter.login,
    AppRouter.register,
    AppRouter.forgotPassword,
    AppRouter.phoneLogin,
  };

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<AuthBloc>()..add(const CheckAuthStatusEvent()),
        ),
        BlocProvider(create: (_) => sl<BarberShopBloc>()),
        BlocProvider(
          create: (_) => sl<HomeBarbersCubit>()..startWatching(),
        ),
      ],
      child: ClientBookingsSyncBridge(
        child: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthSuccess && state is! AuthProfileUpdated) {
              NotificationService.instance.syncUserSession(state.user.uid);
              favoritesStore.syncWithUser(state.user.uid);
              AppRouter.navigatorKey.currentState?.popUntil(
                (route) => !_authRoutes.contains(route.settings.name),
              );
            } else if (state is AuthUnauthenticated) {
              NotificationService.instance.clearUserSession();
              favoritesStore.onUserSignedOut();
              context.read<BarberShopBloc>().add(const ResetBarberShopEvent());
            }
          },
          child: ValueListenableBuilder<ThemeMode>(
            valueListenable: ThemeController.instance,
            builder: (context, themeMode, _) {
              return MaterialApp(
                navigatorKey: AppRouter.navigatorKey,
                title: AppConstants.appName,
                debugShowCheckedModeBanner: false,
                scrollBehavior: const AppScrollBehavior(),
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeMode,
                themeAnimationDuration: const Duration(milliseconds: 280),
                themeAnimationCurve: Curves.easeOutCubic,
                builder: (context, child) {
                  if (!ResponsiveLayout.isDesktopWeb(context) ||
                      child == null) {
                    return child ?? const SizedBox.shrink();
                  }
                  final baseTheme = Theme.of(context);
                  final palette = context.palette;
                  return Theme(
                    data: baseTheme.copyWith(
                      snackBarTheme: SnackBarThemeData(
                        behavior: SnackBarBehavior.floating,
                        width: 400,
                        elevation: 10,
                        backgroundColor: palette.surface,
                        contentTextStyle: TextStyle(
                          color: palette.textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: palette.border),
                        ),
                      ),
                    ),
                    child: child,
                  );
                },
                onGenerateRoute: AppRouter.onGenerateRoute,
                initialRoute: AppRouter.splash,
              );
            },
          ),
        ),
      ),
    );
  }
}
