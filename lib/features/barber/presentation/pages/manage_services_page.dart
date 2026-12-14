import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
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
      backgroundColor: AppColors.white,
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

        final profile = state.profile;
        final services = profile.services;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FB),
          appBar: AppBar(
            backgroundColor: AppColors.darkNavy,
            foregroundColor: AppColors.white,
            title: const Text(
              'Gestão de Serviços',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: AppRefreshIndicator(
                    onRefresh: () => context.read<BarberShopBloc>().refresh(
                      profile.ownerId,
                    ),
                    child: services.isEmpty
                        ? ScrollableRefreshEmpty(child: _buildEmptyState())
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
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    border: Border(
                      top: BorderSide(color: Colors.grey.shade200),
                    ),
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
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.content_cut_rounded,
              size: 54,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 14),
            const Text(
              'Nenhum serviço cadastrado',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.darkNavy,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Adicione cortes, barba, sobrancelha e combos com preço e duração para seus clientes agendarem.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.textGray),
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
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primaryOrange.withValues(alpha: 0.14),
            backgroundImage: AppImageHelper.imageProvider(service.imageUrl),
            onBackgroundImageError:
                AppImageHelper.imageProvider(service.imageUrl) != null
                    ? (_, _) {}
                    : null,
            child: AppImageHelper.imageProvider(service.imageUrl) == null
                ? const Icon(
                    Icons.content_cut_rounded,
                    color: AppColors.primaryOrange,
                    size: 22,
                  )
                : null,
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
                        service.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkNavy,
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
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Pausado',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textGray,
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
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textGray,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      service.formattedPrice,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkNavy,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '• ${service.formattedDuration}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textGray,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: disabled ? null : onEdit,
            icon: const Icon(Icons.edit_outlined, color: AppColors.darkNavy),
            tooltip: 'Editar',
          ),
          IconButton(
            onPressed: disabled ? null : onDelete,
            icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
            tooltip: 'Excluir',
          ),
        ],
      ),
    );
  }
}
