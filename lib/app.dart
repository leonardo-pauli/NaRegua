import 'package:barber_flow/core/constants/app_constants.dart';
import 'package:barber_flow/core/di/injection_container.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_event.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class App extends StatelessWidget {
  const App({super.key});

  static const _authRoutes = {
    AppRouter.login,
    AppRouter.register,
    AppRouter.forgotPassword,
    AppRouter.phoneLogin,
    AppRouter.authentication,
  };

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthBloc>()..add(const CheckAuthStatusEvent()),
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, current) =>
            current is AuthSuccess &&
            current is! AuthProfileUpdated &&
            previous is! AuthSuccess,
        listener: (context, state) {
          AppRouter.navigatorKey.currentState?.popUntil(
            (route) => !_authRoutes.contains(route.settings.name),
          );
        },
        child: MaterialApp(
          navigatorKey: AppRouter.navigatorKey,
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.light,
          onGenerateRoute: AppRouter.onGenerateRoute,
          initialRoute: AppRouter.home,
        ),
      ),
    );
  }
}
