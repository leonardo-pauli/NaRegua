import 'package:barber_flow/core/presentation/widgets/main_shell_page.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:barber_flow/features/barber/presentation/pages/barber_gate_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RoleShellPage extends StatelessWidget {
  const RoleShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthSuccess && state.user.role == 'barber') {
          return BarberGatePage(user: state.user);
        }
        return const MainShellPage();
      },
    );
  }
}
