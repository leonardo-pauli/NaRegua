import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_team_member_entity.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_state.dart';
import 'package:barber_flow/features/barber/presentation/widgets/team_member_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ManageTeamPage extends StatelessWidget {
  const ManageTeamPage({super.key});

  Future<void> _openForm(
    BuildContext context,
    BarberProfileEntity profile, {
    ShopTeamMemberEntity? member,
  }) async {
    final result = await showModalBottomSheet<ShopTeamMemberEntity>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => TeamMemberFormSheet(initialMember: member),
    );

    if (result == null || !context.mounted) return;

    final updatedList = List<ShopTeamMemberEntity>.from(profile.team);
    final index = updatedList.indexWhere((m) => m.id == result.id);
    if (index >= 0) {
      updatedList[index] = result;
    } else {
      updatedList.add(result);
    }

    context.read<BarberShopBloc>().add(
      SaveBarberShopEvent(
        profile.copyWith(team: updatedList),
        successMessage: index >= 0
            ? 'Profissional atualizado!'
            : 'Profissional adicionado à equipe!',
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    BarberProfileEntity profile,
    ShopTeamMemberEntity member,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover profissional?'),
        content: Text('Deseja remover "${member.name}" da sua equipe?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Voltar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
            child: const Text('Remover'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final updatedList = profile.team.where((m) => m.id != member.id).toList();
    context.read<BarberShopBloc>().add(
      SaveBarberShopEvent(
        profile.copyWith(team: updatedList),
        successMessage: 'Profissional removido.',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BarberShopBloc, BarberShopState>(
      builder: (context, state) {
        if (state is! BarberShopLoaded) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primaryOrange),
            ),
          );
        }

        final palette = context.palette;
        final profile = state.profile;
        final isDesktopWeb = ResponsiveLayout.isDesktopWeb(context);

        return Scaffold(
          backgroundColor: palette.scaffold,
          appBar: AppBar(
            backgroundColor: AppColors.darkNavy,
            foregroundColor: AppColors.white,
            title: const Text(
              'Gestão de Equipe',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              if (isDesktopWeb && !profile.isSoloBarber)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: ElevatedButton.icon(
                      onPressed: state.isSaving
                          ? null
                          : () => _openForm(context, profile),
                      icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                      label: Text(
                        state.isSaving
                            ? 'Salvando...'
                            : 'Adicionar Profissional',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryOrange,
                        foregroundColor: AppColors.white,
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          body: SafeArea(
            child: profile.isSoloBarber
                ? AppRefreshIndicator(
                    onRefresh: () => context.read<BarberShopBloc>().refresh(
                      profile.ownerId,
                    ),
                    child: ScrollableRefreshEmpty(
                      child: WebContentContainer(
                        maxWidth: 620,
                        child: _buildSoloModeNotice(
                          context,
                          profile,
                          state.isSaving,
                        ),
                      ),
                    ),
                  )
                : Column(
                    children: [
                      Expanded(
                        child: AppRefreshIndicator(
                          onRefresh: () => context
                              .read<BarberShopBloc>()
                              .refresh(profile.ownerId),
                          child: profile.team.isEmpty
                              ? ScrollableRefreshEmpty(
                                  child: WebContentContainer(
                                    maxWidth: 620,
                                    child: _buildEmptyState(palette),
                                  ),
                                )
                              : isDesktopWeb
                              ? SingleChildScrollView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 28,
                                    vertical: 24,
                                  ),
                                  child: WebContentContainer(
                                    maxWidth: 1120,
                                    child: LayoutBuilder(
                                      builder: (context, constraints) {
                                        const spacing = 16.0;
                                        final columns =
                                            constraints.maxWidth >= 700 ? 2 : 1;
                                        final cardWidth =
                                            (constraints.maxWidth -
                                                spacing * (columns - 1)) /
                                            columns;
                                        return Wrap(
                                          spacing: spacing,
                                          runSpacing: 4,
                                          children: profile.team.map((member) {
                                            return SizedBox(
                                              width: cardWidth,
                                              child: _TeamMemberCard(
                                                key: ValueKey(member.id),
                                                member: member,
                                                disabled: state.isSaving,
                                                onEdit: () => _openForm(
                                                  context,
                                                  profile,
                                                  member: member,
                                                ),
                                                onDelete: () => _confirmDelete(
                                                  context,
                                                  profile,
                                                  member,
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        );
                                      },
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.all(20),
                                  itemCount: profile.team.length,
                                  itemBuilder: (context, index) {
                                    final member = profile.team[index];
                                    return _TeamMemberCard(
                                      key: ValueKey(member.id),
                                      member: member,
                                      disabled: state.isSaving,
                                      onEdit: () => _openForm(
                                        context,
                                        profile,
                                        member: member,
                                      ),
                                      onDelete: () => _confirmDelete(
                                        context,
                                        profile,
                                        member,
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ),
                      if (!isDesktopWeb)
                        Container(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            border: Border(
                              top: BorderSide(color: palette.border),
                            ),
                          ),
                          child: CustomButton(
                            text: state.isSaving
                                ? 'Salvando...'
                                : 'Adicionar Profissional',
                            onPressed: state.isSaving
                                ? null
                                : () => _openForm(context, profile),
                          ),
                        ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _buildSoloModeNotice(
    BuildContext context,
    BarberProfileEntity profile,
    bool isSaving,
  ) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.border),
            ),
            child: Column(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.primaryOrange.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.person_outline,
                    size: 32,
                    color: AppColors.primaryOrange,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Modo Barbeiro Autônomo',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sua conta está configurada para atendimento individual. '
                  'Se você trabalha com outros barbeiros ou contratou equipe, '
                  'ative o modo Com Equipe para cadastrar profissionais.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                CustomButton(
                  text: isSaving ? 'Atualizando...' : 'Ativar modo Com Equipe',
                  onPressed: isSaving
                      ? null
                      : () {
                          context.read<BarberShopBloc>().add(
                            SaveBarberShopEvent(
                              profile.copyWith(isSoloBarber: false),
                              successMessage: 'Modo Com Equipe ativado!',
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
  }

  Widget _buildEmptyState(AppPalette palette) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.groups_outlined,
              size: 54,
              color: palette.textMuted,
            ),
            const SizedBox(height: 14),
            Text(
              'Nenhum profissional cadastrado',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Adicione os barbeiros da sua equipe para que os clientes possam escolher o profissional no agendamento.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamMemberCard extends StatelessWidget {
  final ShopTeamMemberEntity member;
  final bool disabled;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _TeamMemberCard({
    super.key,
    required this.member,
    required this.disabled,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.darkNavy,
            child: Text(
              member.initials,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        member.name,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    if (!member.isActive)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: palette.surfaceElevated,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Inativo',
                          style: TextStyle(
                            fontSize: 11,
                            color: palette.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${member.role} • Comissão: ${member.formattedCommission}',
                  style: TextStyle(
                    fontSize: 13,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: disabled ? null : onEdit,
            icon: Icon(Icons.edit_outlined, color: palette.brandPurple),
            tooltip: 'Editar',
          ),
          IconButton(
            onPressed: disabled ? null : onDelete,
            icon: Icon(Icons.delete_outline, color: Colors.red.shade400),
            tooltip: 'Remover',
          ),
        ],
      ),
    );
  }
}
