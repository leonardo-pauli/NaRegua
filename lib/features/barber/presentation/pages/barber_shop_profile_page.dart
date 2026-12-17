import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/na_regua_ui.dart';
import 'package:barber_flow/core/presentation/widgets/shop_cover_placeholder.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:barber_flow/features/barber/domain/utils/shop_share_helper.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BarberShopProfilePage extends StatelessWidget {
  final BarberProfileEntity profile;

  const BarberShopProfilePage({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDesktopWeb = ResponsiveLayout.isDesktopWeb(context);

    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: isDesktopWeb
          ? null
          : AppBar(
              backgroundColor: AppColors.darkNavy,
              foregroundColor: AppColors.white,
              automaticallyImplyLeading: false,
              title: const Text(
                'Minha Barbearia',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
      body: AppRefreshIndicator(
        onRefresh: () => context.read<BarberShopBloc>().refresh(profile.ownerId),
        child: isDesktopWeb
            ? _buildDesktopBody(context, palette)
            : _buildMobileBody(context, palette),
      ),
    );
  }

  Widget _buildDesktopBody(BuildContext context, AppPalette palette) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: WebContentContainer(
        maxWidth: 1160,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Perfil da Barbearia',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: palette.brandOrange,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        profile.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: palette.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () => ShopShareHelper.showShareSheet(
                    context,
                    profile: profile,
                  ),
                  icon: const Icon(Icons.share_outlined, size: 16),
                  label: const Text('Compartilhar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.textPrimary,
                    side: BorderSide(color: palette.border),
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      AppRouter.barberEditShop,
                      arguments: profile,
                    );
                  },
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Editar Dados'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryOrange,
                    foregroundColor: AppColors.white,
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 7,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildCoverHeader(height: 210),
                      const SizedBox(height: 18),
                      _buildGeneralInfoCard(palette),
                      const SizedBox(height: 18),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildAddressCard(palette)),
                          const SizedBox(width: 18),
                          Expanded(child: _buildHoursCard(palette)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 22),
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Gestão Rápida',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildManagementSection(context),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: palette.border),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.menu_book_outlined,
                              size: 20,
                              color: palette.brandPurple,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Precisa revisar os recursos do painel?',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pushNamed(
                                  context,
                                  AppRouter.barberTour,
                                  arguments: {
                                    'userId': profile.ownerId,
                                    'shopName': profile.name,
                                    'isReplay': true,
                                  },
                                );
                              },
                              child: Text(
                                'Ver guia',
                                style: TextStyle(
                                  color: palette.brandPurple,
                                  fontWeight: FontWeight.w700,
                                ),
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
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileBody(BuildContext context, AppPalette palette) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCoverHeader(),
          const SizedBox(height: 16),
          _buildManagementSection(context),
          const SizedBox(height: 16),
          _buildGeneralInfoCard(palette),
          const SizedBox(height: 16),
          _buildAddressCard(palette),
          const SizedBox(height: 16),
          _buildHoursCard(palette),
          const SizedBox(height: 24),
          CustomButton(
            text: 'Editar Dados da Barbearia',
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRouter.barberEditShop,
                arguments: profile,
              );
            },
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRouter.barberTour,
                arguments: {
                  'userId': profile.ownerId,
                  'shopName': profile.name,
                  'isReplay': true,
                },
              );
            },
            icon: Icon(
              Icons.menu_book_outlined,
              size: 18,
              color: palette.brandPurple,
            ),
            label: Text(
              'Rever guia do barbeiro',
              style: TextStyle(
                color: palette.brandPurple,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildGeneralInfoCard(AppPalette palette) {
    return _buildInfoCard(
      palette,
      title: 'Informações Gerais',
      children: [
        _InfoRow(
          icon: Icons.storefront_outlined,
          label: 'Modelo',
          value: profile.operationModelLabel,
        ),
        _InfoRow(
          icon: profile.requireConfirmation
              ? Icons.how_to_reg_outlined
              : Icons.flash_on_rounded,
          label: 'Agendamentos',
          value: profile.requireConfirmation
              ? 'Confirmação manual'
              : 'Agendamento direto (automático)',
        ),
        if (profile.subtitle.isNotEmpty)
          _InfoRow(
            icon: Icons.auto_awesome_outlined,
            label: 'Slogan',
            value: profile.subtitle,
          ),
        if (profile.aboutText.isNotEmpty)
          _InfoRow(
            icon: Icons.info_outline,
            label: 'Sobre',
            value: profile.aboutText,
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: profile.categories
              .map(
                (cat) => Chip(
                  label: Text(
                    cat,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: palette.textPrimary,
                    ),
                  ),
                  backgroundColor: palette.surfaceElevated,
                  side: BorderSide.none,
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildAddressCard(AppPalette palette) {
    return _buildInfoCard(
      palette,
      title: 'Endereço e Contato',
      children: [
        _InfoRow(
          icon: Icons.location_on_outlined,
          label: 'Endereço',
          value: profile.fullAddress,
        ),
        if (profile.cep.isNotEmpty)
          _InfoRow(
            icon: Icons.pin_drop_outlined,
            label: 'CEP',
            value: profile.cep,
          ),
        _InfoRow(
          icon: Icons.phone_outlined,
          label: 'WhatsApp',
          value: profile.phoneNumber.isEmpty
              ? 'Não informado'
              : profile.phoneNumber,
        ),
      ],
    );
  }

  Widget _buildHoursCard(AppPalette palette) {
    return _buildInfoCard(
      palette,
      title: 'Horários de Funcionamento',
      children: DayWorkingHours.orderedDayKeys.map((key) {
        final day = profile.workingHours[key];
        final label = DayWorkingHours.dayLabels[key] ?? key;
        final isOpen = day?.isOpen ?? false;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: palette.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                day?.formattedRange ?? 'Fechado',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isOpen ? palette.brandOrange : palette.textSecondary,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCoverHeader({double height = 160}) {
    final hasImage = profile.imageUrl.trim().isNotEmpty;
    return ClipRRect(
      borderRadius: AppRadius.card,
      child: Container(
        height: height,
        color: AppColors.darkNavy,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasImage)
              AppNetworkImage(
                imageUrl: profile.imageUrl,
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => _defaultCoverPlaceholder(),
              )
            else
              _defaultCoverPlaceholder(),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    AppColors.darkNavy.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      profile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.displayStyle(
                        color: AppColors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  NaReguaStatusTag(
                    label: profile.isCurrentlyOpen() ? 'Aberta' : 'Fechada',
                    color: profile.isCurrentlyOpen()
                        ? AppColors.success
                        : AppColors.error,
                    solid: true,
                    showDot: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _defaultCoverPlaceholder() {
    return const ShopCoverPlaceholder(iconSize: 48);
  }

  Widget _buildManagementSection(BuildContext context) {
    final servicesCount = profile.services.length;
    final teamLabel = profile.isSoloBarber
        ? 'Modo Autônomo'
        : '${profile.team.length} ${profile.team.length == 1 ? 'profissional' : 'profissionais'}';
    final upcomingBlocksCount = profile.timeBlocks
        .where((b) => b.isUpcomingFrom(DateTime.now()))
        .length;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _QuickManageCard(
                icon: Icons.content_cut_rounded,
                title: 'Serviços',
                subtitle:
                    '$servicesCount ${servicesCount == 1 ? 'cadastrado' : 'cadastrados'}',
                onTap: () {
                  Navigator.pushNamed(context, AppRouter.barberManageServices);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickManageCard(
                icon: Icons.groups_outlined,
                title: 'Equipe',
                subtitle: teamLabel,
                onTap: () {
                  Navigator.pushNamed(context, AppRouter.barberManageTeam);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickManageCard(
                icon: Icons.event_busy_outlined,
                title: 'Folgas',
                subtitle: upcomingBlocksCount == 0
                    ? 'Nenhuma futura'
                    : '$upcomingBlocksCount ${upcomingBlocksCount == 1 ? 'folga' : 'folgas'}',
                onTap: () {
                  Navigator.pushNamed(context, AppRouter.barberManageTimeBlocks);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickManageCard(
                icon: Icons.people_outline_rounded,
                title: 'Clientes',
                subtitle: 'Histórico e notas',
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AppRouter.barberClients,
                    arguments: context.read<BarberAgendaBloc>(),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickManageCard(
                icon: Icons.star_outline_rounded,
                title: 'Avaliações',
                subtitle: profile.reviewsCount > 0
                    ? '${profile.rating.toStringAsFixed(1)} (${profile.reviewsCount})'
                    : 'Ver e responder',
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AppRouter.barberReviews,
                    arguments: profile,
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickManageCard(
                icon: Icons.share_outlined,
                title: 'Compartilhar',
                subtitle: 'WhatsApp / Link',
                onTap: () {
                  ShopShareHelper.showShareSheet(context, profile: profile);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoCard(
    AppPalette palette, {
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTheme.displayStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const NaReguaPrecisionRule(),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _QuickManageCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickManageCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return BouncyTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: AppRadius.control,
          border: Border.all(color: palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryOrange.withValues(alpha: 0.12),
                    borderRadius: AppRadius.chip,
                  ),
                  child: Icon(icon, size: 18, color: palette.brandOrange),
                ),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: palette.textMuted,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: AppTheme.displayStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: palette.brandOrange),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
