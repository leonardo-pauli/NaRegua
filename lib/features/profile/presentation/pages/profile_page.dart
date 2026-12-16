import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/platform/platform_capabilities.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/presentation/widgets/app_icons.dart';
import 'package:barber_flow/core/presentation/widgets/creative_ui_widgets.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/services/notification_service.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/theme_controller.dart';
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
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.scaffold,
      body: Stack(
        children: [
          Container(
            height: MediaQuery.of(context).size.height * 0.45,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: AppColors.purpleHeaderGradient,
            ),
            child: const BarberPatternOverlay(),
          ),
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: DarkAmbientGlow(height: 220),
          ),
          SafeArea(
            bottom: false,
            child: WebContentContainer(
              maxWidth: 880,
              child: Column(
                children: [
                  if (!ResponsiveLayout.isDesktopWeb(context)) _buildAppBar(),
                  const SizedBox(height: 16),
                  const ProfileHeaderSection(),
                  const SizedBox(height: 24),
                  _buildSettingsCard(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Perfil',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Row(
            children: [
              AppIcons.scissorsComb(color: AppColors.white, size: 20),
              const SizedBox(width: 6),
              const Text(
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
    final palette = context.palette;

    return Expanded(
      child: Material(
        color: palette.surface,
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
                        Text(
                          'Configurações',
                          style: TextStyle(
                            color: palette.textSecondary,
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
                            child: Text(
                              'Conta Barbeiro',
                              style: TextStyle(
                                color: palette.brandOrange,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildThemeSelector(context),
                    const SizedBox(height: 12),
                    Divider(height: 1, color: palette.divider),
                    if (isAuthenticated) ...[
                      if (PlatformCapabilities.supportsLocalNotifications) ...[
                        ValueListenableBuilder<bool>(
                          valueListenable:
                              NotificationService.instance.notificationsEnabled,
                          builder: (context, isEnabled, _) {
                            return _buildSettingTile(
                              context,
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
                                activeTrackColor: AppColors.primaryOrange,
                              ),
                            );
                          },
                        ),
                        Divider(height: 1, color: palette.divider),
                      ],
                      _buildSettingTile(
                        context,
                        title: 'Conta',
                        onTap: () => Navigator.pushNamed(context, '/account'),
                      ),
                      Divider(height: 1, color: palette.divider),
                      _buildSettingTile(
                        context,
                        title: 'Segurança',
                        onTap: () => Navigator.pushNamed(context, '/security'),
                      ),
                      Divider(height: 1, color: palette.divider),
                    ],
                    _buildSettingTile(
                      context,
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
                    Divider(height: 1, color: palette.divider),
                    _buildSettingTile(
                      context,
                      title: 'Ajuda',
                      onTap: () => Navigator.pushNamed(context, '/help'),
                    ),
                    Divider(height: 1, color: palette.divider),
                    _buildSettingTile(
                      context,
                      title: 'Sobre',
                      onTap: () => Navigator.pushNamed(context, '/about'),
                    ),
                    Divider(height: 1, color: palette.divider),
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
                            foregroundColor: palette.brandPurple,
                            side: BorderSide(color: palette.brandPurple),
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

  Widget _buildThemeSelector(BuildContext context) {
    final palette = context.palette;

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.instance,
      builder: (context, currentMode, _) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: palette.surfaceElevated,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    currentMode == ThemeMode.dark
                        ? Icons.dark_mode_rounded
                        : currentMode == ThemeMode.light
                        ? Icons.light_mode_rounded
                        : Icons.brightness_auto_rounded,
                    size: 18,
                    color: palette.brandOrange,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Aparência',
                    style: TextStyle(
                      color: palette.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _ThemeOptionChip(
                    label: 'Claro',
                    icon: Icons.light_mode_outlined,
                    selected: currentMode == ThemeMode.light,
                    onTap: () =>
                        ThemeController.instance.setThemeMode(ThemeMode.light),
                  ),
                  const SizedBox(width: 8),
                  _ThemeOptionChip(
                    label: 'Escuro',
                    icon: Icons.dark_mode_outlined,
                    selected: currentMode == ThemeMode.dark,
                    onTap: () =>
                        ThemeController.instance.setThemeMode(ThemeMode.dark),
                  ),
                  const SizedBox(width: 8),
                  _ThemeOptionChip(
                    label: 'Sistema',
                    icon: Icons.settings_brightness_outlined,
                    selected: currentMode == ThemeMode.system,
                    onTap: () =>
                        ThemeController.instance.setThemeMode(ThemeMode.system),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSettingTile(
    BuildContext context, {
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final palette = context.palette;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: TextStyle(
          color: palette.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      trailing:
          trailing ??
          Icon(Icons.chevron_right, color: palette.textSecondary),
      onTap: onTap ?? () {},
    );
  }
}

class _ThemeOptionChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeOptionChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Expanded(
      child: BouncyTap(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.orangeAccentGradient : null,
            color: selected ? null : palette.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? Colors.transparent : palette.border,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? AppColors.white : palette.textSecondary,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? AppColors.white : palette.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
