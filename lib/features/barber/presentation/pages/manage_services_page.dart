import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_service_entity.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_state.dart';
import 'package:barber_flow/features/barber/presentation/widgets/service_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ManageServicesPage extends StatelessWidget {
  const ManageServicesPage({super.key});

  Future<void> _openForm(
    BuildContext context,
    BarberProfileEntity profile, {
    ShopServiceEntity? service,
  }) async {
    final result = await showModalBottomSheet<ShopServiceEntity>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ServiceFormSheet(initialService: service),
    );

    if (result == null || !context.mounted) return;

    final updatedList = List<ShopServiceEntity>.from(profile.services);
    final index = updatedList.indexWhere((s) => s.id == result.id);
    if (index >= 0) {
      updatedList[index] = result;
    } else {
      updatedList.add(result);
    }

    context.read<BarberShopBloc>().add(
      SaveBarberShopEvent(
        profile.copyWith(services: updatedList),
        successMessage: index >= 0
            ? 'Serviço atualizado com sucesso!'
            : 'Serviço adicionado com sucesso!',
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    BarberProfileEntity profile,
    ShopServiceEntity service,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover serviço?'),
        content: Text('Deseja excluir "${service.name}" do catálogo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Voltar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final updatedList = profile.services
        .where((s) => s.id != service.id)
        .toList();

    context.read<BarberShopBloc>().add(
      SaveBarberShopEvent(
        profile.copyWith(services: updatedList),
        successMessage: 'Serviço removido.',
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
        final services = profile.services;
        final isDesktop = ResponsiveLayout.isDesktopWeb(context);

        return Scaffold(
          backgroundColor: palette.scaffold,
          appBar: AppBar(
            backgroundColor: AppColors.darkNavy,
            foregroundColor: AppColors.white,
            title: const Text(
              'Gestão de Serviços',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              if (isDesktop)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: ElevatedButton.icon(
                      onPressed: state.isSaving
                          ? null
                          : () => _openForm(context, profile),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(
                        state.isSaving ? 'Salvando...' : 'Novo Serviço',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryOrange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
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
            child: WebContentContainer(
              maxWidth: 1120,
              child: Column(
                children: [
                  Expanded(
                    child: AppRefreshIndicator(
                      onRefresh: () => context.read<BarberShopBloc>().refresh(
                        profile.ownerId,
                      ),
                      child: services.isEmpty
                          ? ScrollableRefreshEmpty(
                              child: _buildEmptyState(palette),
                            )
                          : isDesktop
                          ? LayoutBuilder(
                              builder: (context, constraints) {
                                final cardWidth =
                                    (constraints.maxWidth - 48 - 18) / 2;
                                return SingleChildScrollView(
                                  padding: const EdgeInsets.all(24),
                                  child: Wrap(
                                    spacing: 18,
                                    runSpacing: 6,
                                    children: services.map((item) {
                                      return SizedBox(
                                        width: cardWidth.clamp(320, 540),
                                        child: _ServiceCard(
                                          key: ValueKey(item.id),
                                          service: item,
                                          disabled: state.isSaving,
                                          onEdit: () => _openForm(
                                            context,
                                            profile,
                                            service: item,
                                          ),
                                          onDelete: () => _confirmDelete(
                                            context,
                                            profile,
                                            item,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                );
                              },
                            )
                          : ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(20),
                              itemCount: services.length,
                              itemBuilder: (context, index) {
                                final item = services[index];
                                return _ServiceCard(
                                  key: ValueKey(item.id),
                                  service: item,
                                  disabled: state.isSaving,
                                  onEdit: () =>
                                      _openForm(context, profile, service: item),
                                  onDelete: () =>
                                      _confirmDelete(context, profile, item),
                                );
                              },
                            ),
                    ),
                  ),
                  if (!isDesktop)
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        border: Border(top: BorderSide(color: palette.border)),
                      ),
                      child: CustomButton(
                        text: state.isSaving ? 'Salvando...' : 'Novo Serviço',
                        onPressed: state.isSaving
                            ? null
                            : () => _openForm(context, profile),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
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
              Icons.content_cut_rounded,
              size: 54,
              color: palette.textMuted,
            ),
            const SizedBox(height: 14),
            Text(
              'Nenhum serviço cadastrado',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Adicione cortes, barba, sobrancelha e combos com preço e duração para seus clientes agendarem.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final ShopServiceEntity service;
  final bool disabled;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ServiceCard({
    super.key,
    required this.service,
    required this.disabled,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: AppRadius.control,
        border: Border.all(color: palette.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: palette.surfaceElevated,
              borderRadius: AppRadius.chip,
              border: Border.all(color: palette.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: AppImageHelper.imageProvider(service.imageUrl) != null
                ? Image(
                    image: AppImageHelper.imageProvider(service.imageUrl)!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.content_cut_rounded,
                      color: AppColors.primaryOrange,
                      size: 20,
                    ),
                  )
                : const Icon(
                    Icons.content_cut_rounded,
                    color: AppColors.primaryOrange,
                    size: 20,
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        service.name,
                        style: AppTheme.displayStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    if (!service.isActive)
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
                          'Pausado',
                          style: TextStyle(
                            fontSize: 11,
                            color: palette.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                if (service.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    service.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      service.formattedPrice,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: palette.brandOrange,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '• ${service.formattedDuration}',
                      style: TextStyle(
                        fontSize: 13,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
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
            tooltip: 'Excluir',
          ),
        ],
      ),
    );
  }
}
