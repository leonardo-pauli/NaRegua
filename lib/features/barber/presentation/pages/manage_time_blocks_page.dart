import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/time_block_entity.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_state.dart';
import 'package:barber_flow/features/barber/presentation/widgets/time_block_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ManageTimeBlocksPage extends StatelessWidget {
  const ManageTimeBlocksPage({super.key});

  Future<void> _addBlock(
    BuildContext context,
    BarberProfileEntity profile,
  ) async {
    final activeTeam = profile.team.where((m) => m.isActive).toList();
    final created = await TimeBlockFormSheet.show(
      context,
      isSoloBarber: profile.isSoloBarber,
      activeTeam: activeTeam,
    );
    if (created == null || !context.mounted) return;

    final updatedBlocks = [...profile.timeBlocks, created]
      ..sort((a, b) {
        final dateCmp = a.date.compareTo(b.date);
        if (dateCmp != 0) return dateCmp;
        return a.startTime.compareTo(b.startTime);
      });

    context.read<BarberShopBloc>().add(
      SaveBarberShopEvent(
        profile.copyWith(timeBlocks: updatedBlocks),
        successMessage: 'Bloqueio adicionado com sucesso!',
      ),
    );
  }

  Future<void> _removeBlock(
    BuildContext context,
    BarberProfileEntity profile,
    TimeBlockEntity block,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Remover bloqueio?'),
        content: Text(
          'Os horários de ${block.formattedDate} (${block.formattedPeriod}) voltarão a ficar disponíveis.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: const Text('Remover'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final updatedBlocks =
        profile.timeBlocks.where((b) => b.id != block.id).toList();
    context.read<BarberShopBloc>().add(
      SaveBarberShopEvent(
        profile.copyWith(timeBlocks: updatedBlocks),
        successMessage: 'Bloqueio removido.',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BarberShopBloc, BarberShopState>(
      builder: (context, state) {
        final palette = context.palette;
        final profile = state is BarberShopLoaded ? state.profile : null;
        final isSaving = state is BarberShopLoaded && state.isSaving;
        final isDesktopWeb = ResponsiveLayout.isDesktopWeb(context);

        return Scaffold(
          backgroundColor: palette.scaffold,
          appBar: AppBar(
            backgroundColor: AppColors.darkNavy,
            foregroundColor: AppColors.white,
            title: const Text(
              'Folgas',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              if (isDesktopWeb && profile != null)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: ElevatedButton.icon(
                      onPressed: isSaving
                          ? null
                          : () => _addBlock(context, profile),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Nova Folga'),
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
          floatingActionButton: (profile == null || isDesktopWeb)
              ? null
              : FloatingActionButton.extended(
                  onPressed: isSaving
                      ? null
                      : () => _addBlock(context, profile),
                  backgroundColor: AppColors.primaryOrange,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.control,
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text(
                    'Novo bloqueio',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
          body: profile == null
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryOrange,
                  ),
                )
              : _buildBody(context, profile, isSaving),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    BarberProfileEntity profile,
    bool isSaving,
  ) {
    final palette = context.palette;
    final blocks = [...profile.timeBlocks]
      ..sort((a, b) {
        final dateCmp = a.date.compareTo(b.date);
        if (dateCmp != 0) return dateCmp;
        return a.startTime.compareTo(b.startTime);
      });

    if (blocks.isEmpty) {
      return AppRefreshIndicator(
        onRefresh: () => context.read<BarberShopBloc>().refresh(
          profile.ownerId,
        ),
        child: ScrollableRefreshEmpty(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.event_available_rounded,
                  size: 56,
                  color: palette.textMuted,
                ),
                const SizedBox(height: 14),
                Text(
                  'Nenhuma folga ou bloqueio cadastrado',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Bloqueie feriados, folgas ou faixas de horário pontuais sem alterar sua grade semanal.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: palette.textSecondary),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final now = DateTime.now();
    final isDesktopWeb = ResponsiveLayout.isDesktopWeb(context);

    Widget buildBlockCard(TimeBlockEntity block) {
      final isUpcoming = block.isUpcomingFrom(now);
      final accentColor = isUpcoming ? AppColors.primaryOrange : palette.border;
      return Container(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: AppRadius.control,
          border: Border.all(color: palette.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: accentColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${block.formattedDate} · ${block.formattedPeriod}',
                              style: AppTheme.displayStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: isUpcoming
                                    ? palette.textPrimary
                                    : palette.textSecondary,
                              ),
                            ),
                            if (block.professionalName.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Profissional: ${block.professionalName}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: palette.textPrimary,
                                ),
                              ),
                            ],
                            if (block.reason.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                block.reason,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: isSaving
                            ? null
                            : () => _removeBlock(context, profile, block),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.error,
                          size: 20,
                        ),
                        tooltip: 'Remover bloqueio',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (isDesktopWeb) {
      return AppRefreshIndicator(
        onRefresh: () => context.read<BarberShopBloc>().refresh(profile.ownerId),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: WebContentContainer(
            maxWidth: 1080,
            child: LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 16.0;
                final columns = constraints.maxWidth >= 700 ? 2 : 1;
                final cardWidth =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: blocks
                      .map((b) => SizedBox(width: cardWidth, child: buildBlockCard(b)))
                      .toList(),
                );
              },
            ),
          ),
        ),
      );
    }

    return AppRefreshIndicator(
      onRefresh: () => context.read<BarberShopBloc>().refresh(profile.ownerId),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
        itemCount: blocks.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) => buildBlockCard(blocks[index]),
      ),
    );
  }
}
