import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/app_icons.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/theme_controller.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/utils/shop_share_helper.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Fixed SaaS left sidebar used exclusively on Desktop Web for Barbers.
class WebBarberSidebar extends StatelessWidget {
  final BarberProfileEntity fallbackProfile;
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  const WebBarberSidebar({
    super.key,
    required this.fallbackProfile,
    required this.currentIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BarberShopBloc, BarberShopState>(
      builder: (context, shopState) {
        final profile =
            shopState is BarberShopLoaded ? shopState.profile : fallbackProfile;
        final isOpen = profile.isCurrentlyOpen();

        return Container(
          width: 264,
          decoration: const BoxDecoration(
            color: AppColors.darkNavy,
            border: Border(
              right: BorderSide(color: Color(0xFF3E2B6B), width: 1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Brand + Shop Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.primaryOrange.withValues(
                              alpha: 0.2,
                            ),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Center(
                            child: AppIcons.scissorsComb(
                              size: 20,
                              color: AppColors.primaryOrange,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Flexible(
                          child: Text(
                            'Na Régua',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryOrange,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'PRO',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isOpen
                                  ? const Color(0xFF10B981)
                                  : Colors.redAccent,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  isOpen ? 'Aberta agora' : 'Fechada',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.65),
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionLabel('PRINCIPAL'),
                      _SidebarItem(
                        icon: Icons.dashboard_outlined,
                        activeIcon: Icons.dashboard_rounded,
                        label: 'Painel',
                        isActive: currentIndex == 0,
                        onTap: () => onTabSelected(0),
                      ),
                      _SidebarItem(
                        icon: Icons.calendar_today_outlined,
                        activeIcon: Icons.calendar_today_rounded,
                        label: 'Agenda',
                        isActive: currentIndex == 1,
                        onTap: () => onTabSelected(1),
                      ),
                      _SidebarItem(
                        icon: Icons.storefront_outlined,
                        activeIcon: Icons.storefront_rounded,
                        label: 'Minha Barbearia',
                        isActive: currentIndex == 2,
                        onTap: () => onTabSelected(2),
                      ),
                      _SidebarItem(
                        icon: Icons.person_outline_rounded,
                        activeIcon: Icons.person_rounded,
                        label: 'Perfil',
                        isActive: currentIndex == 3,
                        onTap: () => onTabSelected(3),
                      ),
                      const SizedBox(height: 18),
                      _sectionLabel('GESTÃO RÁPIDA'),
                      _SidebarItem(
                        icon: Icons.bar_chart_rounded,
                        label: 'Financeiro',
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRouter.barberFinancial,
                          arguments: context.read<BarberAgendaBloc>(),
                        ),
                      ),
                      _SidebarItem(
                        icon: Icons.people_outline_rounded,
                        label: 'Clientes (CRM)',
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRouter.barberClients,
                          arguments: context.read<BarberAgendaBloc>(),
                        ),
                      ),
                      _SidebarItem(
                        icon: Icons.content_cut_rounded,
                        label: 'Serviços',
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRouter.barberManageServices,
                        ),
                      ),
                      _SidebarItem(
                        icon: Icons.event_busy_outlined,
                        label: 'Folgas',
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRouter.barberManageTimeBlocks,
                        ),
                      ),
                      _SidebarItem(
                        icon: Icons.star_outline_rounded,
                        label: 'Avaliações',
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRouter.barberReviews,
                          arguments: profile,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              // Bottom Footer Actions
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ShopShareHelper.showShareSheet(
                            context,
                            profile: profile,
                          );
                        },
                        icon: const Icon(Icons.share_rounded, size: 16),
                        label: const Text(
                          'Compartilhar',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryOrange,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ValueListenableBuilder<ThemeMode>(
                      valueListenable: ThemeController.instance,
                      builder: (context, mode, _) {
                        final isDark =
                            mode == ThemeMode.dark ||
                            (mode == ThemeMode.system &&
                                Theme.of(context).brightness ==
                                    Brightness.dark);
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            tooltip: isDark ? 'Modo claro' : 'Modo escuro',
                            onPressed: () {
                              ThemeController.instance.setThemeMode(
                                isDark ? ThemeMode.light : ThemeMode.dark,
                              );
                            },
                            icon: AnimatedThemeIcon(
                              isDark: isDark,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.45),
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}

class _SidebarItem extends StatefulWidget {
  final IconData icon;
  final IconData? activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    this.activeIcon,
    required this.label,
    this.isActive = false,
    required this.onTap,
  });

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: widget.isActive
                ? AppColors.primaryOrange.withValues(alpha: 0.2)
                : _hovered
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: widget.isActive
                ? Border.all(
                    color: AppColors.primaryOrange.withValues(alpha: 0.45),
                  )
                : null,
          ),
          child: Row(
            children: [
              Icon(
                widget.isActive ? (widget.activeIcon ?? widget.icon) : widget.icon,
                size: 19,
                color: widget.isActive
                    ? AppColors.primaryOrange
                    : Colors.white.withValues(alpha: 0.72),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: widget.isActive
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.82),
                    fontSize: 13.5,
                    fontWeight:
                        widget.isActive ? FontWeight.w700 : FontWeight.w500,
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
