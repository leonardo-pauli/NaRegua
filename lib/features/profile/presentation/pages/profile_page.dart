import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_event.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:barber_flow/features/profile/presentation/widgets/profile_header_section.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          Container(
            height: MediaQuery.of(context).size.height * 0.45,
            width: double.infinity,
            color: AppColors.darkNavy,
            child: const BarberPatternOverlay(),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildAppBar(),
                const SizedBox(height: 16),
                const ProfileHeaderSection(),
                const SizedBox(height: 24),
                _buildSettingsCard(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Perfil',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Row(
            children: [
              Icon(Icons.content_cut, color: AppColors.white, size: 20),
              SizedBox(width: 6),
              Text(
                'Na Régua',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard(BuildContext context) {
    return Expanded(
      child: Material(
        color: AppColors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            final isAuthenticated = state is AuthSuccess;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Configurações',
                    style: TextStyle(
                      color: AppColors.textGray,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (isAuthenticated) ...[
                    _buildSettingTile(
                      title: 'Notificações',
                      trailing: Switch(
                        value: true,
                        onChanged: (val) {},
                        activeThumbColor: AppColors.white,
                        activeTrackColor: AppColors.darkNavy,
                      ),
                    ),
                    const Divider(height: 1),
                    _buildSettingTile(
                      title: 'Conta',
                      onTap: () => Navigator.pushNamed(context, '/account'),
                    ),
                    const Divider(height: 1),
                    _buildSettingTile(
                      title: 'Segurança',
                      onTap: () => Navigator.pushNamed(context, '/security'),
                    ),
                    const Divider(height: 1),
                  ],
                  _buildSettingTile(
                    title: 'Ajuda',
                    onTap: () => Navigator.pushNamed(context, '/help'),
                  ),
                  const Divider(height: 1),
                  _buildSettingTile(
                    title: 'Sobre',
                    onTap: () => Navigator.pushNamed(context, '/about'),
                  ),
                  const Divider(height: 1),
                  const SizedBox(height: 32),
                  if (isAuthenticated)
                    CustomButton(
                      text: 'Sair',
                      onPressed: () {
                        context.read<AuthBloc>().add(const SignOutEvent());
                      },
                    )
                  else
                    CustomButton(
                      text: 'Entrar ou Criar Conta',
                      onPressed: () {
                        Navigator.pushNamed(context, AppRouter.login);
                      },
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.darkNavy,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      trailing:
          trailing ??
          const Icon(Icons.chevron_right, color: AppColors.textGray),
      onTap: onTap ?? () {},
    );
  }
}
