import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/na_regua_ui.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/services/location_service.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/theme_controller.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Top website navigation bar used exclusively on Desktop Web for Clients.
class WebClientNavbar extends StatelessWidget implements PreferredSizeWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  const WebClientNavbar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(bottom: BorderSide(color: palette.border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ResponsiveLayout.maxContentWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                // Brand Mark
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => onTabSelected(0),
                    child: const NaReguaLogo(height: 30, onDarkSurface: false),
                  ),
                ),
                const SizedBox(width: 24),
                // Main Navigation Links
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _NavLink(
                          label: 'Início',
                          icon: Icons.home_rounded,
                          isActive: currentIndex == 0,
                          onTap: () => onTabSelected(0),
                        ),
                        const SizedBox(width: 4),
                        _NavLink(
                          label: 'Explorar',
                          icon: Icons.explore_outlined,
                          isActive: false,
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRouter.exploreBarbers,
                          ),
                        ),
                        const SizedBox(width: 4),
                        _NavLink(
                          label: 'Mapa',
                          icon: Icons.map_outlined,
                          isActive: false,
                          onTap: () =>
                              Navigator.pushNamed(context, AppRouter.barbersMap),
                        ),
                        const SizedBox(width: 4),
                        _NavLink(
                          label: 'Agendamentos',
                          icon: Icons.calendar_today_rounded,
                          isActive: currentIndex == 1,
                          onTap: () => onTabSelected(1),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Location pill
                ValueListenableBuilder<String>(
                  valueListenable: LocationService.instance.displayLocation,
                  builder: (context, city, _) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: palette.surfaceElevated,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: palette.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            size: 15,
                            color: palette.brandOrange,
                          ),
                          const SizedBox(width: 5),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 140),
                            child: Text(
                              city,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(width: 10),
                // Theme toggle
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: ThemeController.instance,
                  builder: (context, mode, _) {
                    final isDark =
                        mode == ThemeMode.dark ||
                        (mode == ThemeMode.system &&
                            Theme.of(context).brightness == Brightness.dark);
                    return IconButton(
                      tooltip: isDark ? 'Modo claro' : 'Modo escuro',
                      onPressed: () {
                        ThemeController.instance.setThemeMode(
                          isDark ? ThemeMode.light : ThemeMode.dark,
                        );
                      },
                      icon: AnimatedThemeIcon(
                        isDark: isDark,
                        color: palette.textPrimary,
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                // Auth / Profile section
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    if (state is AuthSuccess) {
                      final user = state.user;
                      final imageProvider = AppImageHelper.imageProvider(
                        user.photoUrl ?? '',
                      );
                      return InkWell(
                        onTap: () => onTabSelected(2),
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(6, 5, 14, 5),
                          decoration: BoxDecoration(
                            color: currentIndex == 2
                                ? palette.brandPurple.withValues(alpha: 0.14)
                                : palette.surfaceElevated,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: currentIndex == 2
                                  ? palette.brandPurple
                                  : palette.border,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 15,
                                backgroundColor: palette.brandPurple,
                                backgroundImage: imageProvider,
                                child: imageProvider == null
                                    ? Text(
                                        user.name.isNotEmpty
                                            ? user.name[0].toUpperCase()
                                            : 'U',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 8),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 120,
                                ),
                                child: Text(
                                  user.name.split(' ').first,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: palette.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pushNamed(context, AppRouter.login),
                          child: Text(
                            'Entrar',
                            style: TextStyle(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        ElevatedButton(
                          onPressed: () =>
                              Navigator.pushNamed(context, AppRouter.register),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryOrange,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Criar conta',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _NavLink({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: widget.isActive
                ? palette.brandOrange.withValues(alpha: 0.12)
                : _hovered
                ? palette.surfaceElevated
                : Colors.transparent,
            borderRadius: AppRadius.chip,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.icon,
                size: 17,
                color: widget.isActive
                    ? palette.brandOrange
                    : palette.textSecondary,
              ),
              const SizedBox(width: 7),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      widget.isActive ? FontWeight.w700 : FontWeight.w600,
                  color: widget.isActive
                      ? palette.brandOrange
                      : palette.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Barra superior própria para páginas internas na Web Desktop (PC).
/// Substitui a AppBar mobile (setinha solta + ícones isolados) por uma barra
/// com logotipo clicável, botão textual "Voltar", trilha de navegação e ações
/// com rótulo explícito.
class WebDesktopPageBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String backLabel;
  final VoidCallback? onBack;
  final Widget? titleBadge;
  final List<Widget> actions;
  final double maxWidth;

  const WebDesktopPageBar({
    super.key,
    required this.title,
    this.backLabel = 'Voltar',
    this.onBack,
    this.titleBadge,
    this.actions = const [],
    this.maxWidth = ResponsiveLayout.maxContentWidth,
  });

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final canPop = Navigator.canPop(context);

    return Container(
      height: 68,
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(bottom: BorderSide(color: palette.border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        AppRouter.home,
                        (route) => false,
                      );
                    },
                    child: const NaReguaLogo(height: 26, onDarkSurface: false),
                  ),
                ),
                const SizedBox(width: 18),
                Container(width: 1, height: 22, color: palette.border),
                const SizedBox(width: 14),
                if (canPop || onBack != null) ...[
                  WebDesktopActionButton(
                    icon: Icons.chevron_left_rounded,
                    label: backLabel,
                    onPressed: onBack ?? () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 10),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: palette.textMuted,
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      if (titleBadge != null) ...[
                        const SizedBox(width: 12),
                        titleBadge!,
                      ],
                    ],
                  ),
                ),
                if (actions.isNotEmpty) ...[
                  const SizedBox(width: 16),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (int i = 0; i < actions.length; i++) ...[
                        if (i > 0) const SizedBox(width: 10),
                        actions[i],
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Botão de ação com ícone + rótulo textual para cabeçalhos na Web Desktop.
class WebDesktopActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool isPrimary;
  final Color? iconColor;

  const WebDesktopActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
    this.iconColor,
  });

  @override
  State<WebDesktopActionButton> createState() => _WebDesktopActionButtonState();
}

class _WebDesktopActionButtonState extends State<WebDesktopActionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    final bgColor = widget.isPrimary
        ? (_hovered ? AppColors.orangeDark : AppColors.primaryOrange)
        : (_hovered ? palette.surfaceElevated : palette.scaffold);
    final borderColor = widget.isPrimary
        ? Colors.transparent
        : (_hovered ? palette.brandOrange : palette.border);
    final fgColor = widget.isPrimary ? Colors.white : palette.textPrimary;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: AppRadius.chip,
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.icon,
                size: 16,
                color: widget.iconColor ??
                    (widget.isPrimary ? Colors.white : palette.brandOrange),
              ),
              const SizedBox(width: 7),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: fgColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
