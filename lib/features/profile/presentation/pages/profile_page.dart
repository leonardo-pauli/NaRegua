import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/services/notification_service.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_event.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:barber_flow/features/home/presentation/state/favorites_state.dart';
import 'package:barber_flow/features/profile/presentation/widgets/profile_header_section.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _onRefresh(BuildContext context) async {
    final authBloc = context.read<AuthBloc>();
    await authBloc.refreshUser();
    final state = authBloc.state;
    if (state is AuthSuccess) {
      await Future.wait([
        favoritesStore.syncWithUser(state.user.uid),
        NotificationService.instance.syncUserSession(state.user.uid),
      ]);
    }
  }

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
            final isBarber = isAuthenticated && state.user.role == 'barber';

            return AppRefreshIndicator(
              onRefresh: () => _onRefresh(context),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Configurações',
                        style: TextStyle(
                          color: AppColors.textGray,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (isBarber)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryOrange.withValues(
                              alpha: 0.14,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Conta Barbeiro',
                            style: TextStyle(
                              color: AppColors.primaryOrange,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (isAuthenticated) ...[
                    ValueListenableBuilder<bool>(
                      valueListenable:
                          NotificationService.instance.notificationsEnabled,
                      builder: (context, isEnabled, _) {
                        return _buildSettingTile(
                          title: 'Notificações',
                          trailing: Switch(
                            value: isEnabled,
                            onChanged: (val) async {
                              await NotificationService.instance
                                  .setNotificationsEnabled(
                                    uid: state.user.uid,
                                    enabled: val,
                                  );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    val
                                        ? 'Notificações ativadas!'
                                        : 'Notificações desativadas.',
                                  ),
                                ),
                              );
                            },
                            activeThumbColor: AppColors.white,
                            activeTrackColor: AppColors.darkNavy,
                          ),
                        );
                      },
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
                    title: 'Rever guia do app',
                    onTap: () {
                      if (isBarber) {
                        Navigator.pushNamed(
                          context,
                          AppRouter.barberTour,
                          arguments: {
                            'userId': state.user.uid,
                            'shopName': state.user.displayName,
                            'isReplay': true,
                          },
                        );
                      } else {
                        Navigator.pushNamed(
                          context,
                          AppRouter.clientOnboarding,
                          arguments: true,
                        );
                      }
                    },
                  ),
                  const Divider(height: 1),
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
                  else ...[
                    CustomButton(
                      text: 'Entrar ou Criar Conta',
                      onPressed: () {
                        Navigator.pushNamed(context, AppRouter.login);
                      },
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            AppRouter.register,
                            arguments: 'barber',
                          );
                        },
                        icon: const Icon(Icons.storefront_outlined, size: 20),
                        label: const Text(
                          'Sou barbeiro? Cadastre sua barbearia',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.darkNavy,
                          side: const BorderSide(color: AppColors.darkNavy),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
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
