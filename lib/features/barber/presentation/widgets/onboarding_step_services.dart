import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_service_entity.dart';
import 'package:barber_flow/features/barber/presentation/widgets/service_form_sheet.dart';
import 'package:flutter/material.dart';

class _ServicePreset {
  final String name;
  final double price;
  final int durationMinutes;
  final String description;
  final String imageUrl;

  const _ServicePreset({
    required this.name,
    required this.price,
    required this.durationMinutes,
    this.description = '',
    required this.imageUrl,
  });
}

class OnboardingStepServices extends StatelessWidget {
  final List<ShopServiceEntity> services;
  final ValueChanged<List<ShopServiceEntity>> onChanged;

  const OnboardingStepServices({
    super.key,
    required this.services,
    required this.onChanged,
  });

  static const List<_ServicePreset> _presets = [
    _ServicePreset(
      name: 'Corte Tradicional',
      price: 40,
      durationMinutes: 30,
      description: 'Corte social ou clássico com finalização',
      imageUrl:
          'https://images.unsplash.com/photo-1599351431202-1e0f0137899a?q=80&w=400&auto=format&fit=crop',
    ),
    _ServicePreset(
      name: 'Corte Degradê',
      price: 45,
      durationMinutes: 45,
      description: 'Degradê navalhado ou na máquina',
      imageUrl:
          'https://images.unsplash.com/photo-1621605815971-fbc98d665033?q=80&w=400&auto=format&fit=crop',
    ),
    _ServicePreset(
      name: 'Barba',
      price: 30,
      durationMinutes: 30,
      description: 'Alinhamento e finalização com toalha quente',
      imageUrl:
          'https://images.unsplash.com/photo-1622286342621-4bd786c2447c?q=80&w=400&auto=format&fit=crop',
    ),
    _ServicePreset(
      name: 'Corte + Barba',
      price: 65,
      durationMinutes: 60,
      description: 'Combo completo de corte e barba',
      imageUrl:
          'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?q=80&w=400&auto=format&fit=crop',
    ),
    _ServicePreset(
      name: 'Sobrancelha',
      price: 15,
      durationMinutes: 15,
      description: 'Design e acabamento na navalha',
      imageUrl:
          'https://images.unsplash.com/photo-1585747860715-2ba37e788b70?q=80&w=400&auto=format&fit=crop',
    ),
  ];

  bool _hasServiceNamed(String name) {
    final target = name.trim().toLowerCase();
    return services.any((s) => s.name.trim().toLowerCase() == target);
  }

  void _addPreset(_ServicePreset preset) {
    if (_hasServiceNamed(preset.name)) return;
    final created = ShopServiceEntity(
      id: 'srv_${DateTime.now().microsecondsSinceEpoch}',
      name: preset.name,
      description: preset.description,
      price: preset.price,
      durationMinutes: preset.durationMinutes,
      imageUrl: preset.imageUrl,
      isActive: true,
    );
    onChanged([...services, created]);
  }

  Future<void> _openServiceSheet(
    BuildContext context, {
    ShopServiceEntity? initialService,
  }) async {
    final result = await showModalBottomSheet<ShopServiceEntity>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ServiceFormSheet(initialService: initialService),
    );
    if (result == null) return;

    if (initialService == null) {
      onChanged([...services, result]);
    } else {
      final updated = services
          .map((item) => item.id == initialService.id ? result : item)
          .toList();
      onChanged(updated);
    }
  }

  void _removeService(String id) {
    onChanged(services.where((item) => item.id != id).toList());
  }

  String _formatPrice(double price) =>
      'R\$ ${price.toStringAsFixed(2).replaceAll('.', ',')}';

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final activeCount = services.where((s) => s.isActive).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Serviços iniciais',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Cadastre pelo menos 1 serviço ativo para que os clientes já possam agendar com você.',
          style: TextStyle(fontSize: 14, color: palette.textSecondary),
        ),
        const SizedBox(height: 20),
        Text(
          'Sugestões rápidas (toque para adicionar)',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _presets.map((preset) {
            final added = _hasServiceNamed(preset.name);
            return ActionChip(
              avatar: Icon(
                added ? Icons.check_circle : Icons.add_circle_outline,
                size: 18,
                color: added ? AppColors.success : palette.brandOrange,
              ),
              label: Text(
                '${preset.name} • ${_formatPrice(preset.price)}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: added ? AppColors.success : palette.textPrimary,
                ),
              ),
              backgroundColor: added
                  ? AppColors.success.withValues(alpha: 0.14)
                  : palette.surfaceElevated,
              side: BorderSide(
                color: added
                    ? AppColors.success.withValues(alpha: 0.4)
                    : palette.border,
              ),
              onPressed: added ? null : () => _addPreset(preset),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () => _openServiceSheet(context),
            icon: const Icon(Icons.add_rounded, size: 20),
            label: const Text(
              'Adicionar serviço personalizado',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: palette.brandPurple,
              side: BorderSide(color: palette.brandPurple),
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Seus serviços',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: palette.textPrimary,
              ),
            ),
            Text(
              '$activeCount ativo${activeCount == 1 ? '' : 's'}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: activeCount > 0
                    ? AppColors.success
                    : palette.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (services.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: palette.surfaceElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.border),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.content_cut_rounded,
                  size: 32,
                  color: palette.textMuted,
                ),
                const SizedBox(height: 8),
                Text(
                  'Nenhum serviço adicionado ainda',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Escolha uma sugestão acima ou crie um serviço personalizado. Você poderá editar valores depois.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: palette.textSecondary),
                ),
              ],
            ),
          )
        else
          Column(
            children: services.map((service) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: palette.border),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor:
                          AppColors.primaryOrange.withValues(alpha: 0.14),
                      backgroundImage: AppImageHelper.imageProvider(
                        service.imageUrl,
                      ),
                      onBackgroundImageError:
                          AppImageHelper.imageProvider(service.imageUrl) != null
                              ? (_, _) {}
                              : null,
                      child:
                          AppImageHelper.imageProvider(service.imageUrl) == null
                              ? const Icon(
                                  Icons.content_cut_rounded,
                                  color: AppColors.primaryOrange,
                                  size: 20,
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
                              Flexible(
                                child: Text(
                                  service.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    color: palette.textPrimary,
                                  ),
                                ),
                              ),
                              if (!service.isActive) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.surfaceElevated,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Inativo',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_formatPrice(service.price)} • ${service.durationMinutes} min',
                            style: TextStyle(
                              fontSize: 13,
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Editar serviço',
                      onPressed: () => _openServiceSheet(
                        context,
                        initialService: service,
                      ),
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 20,
                        color: palette.brandPurple,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remover serviço',
                      onPressed: () => _removeService(service.id),
                      icon: Icon(
                        Icons.delete_outline,
                        size: 20,
                        color: Colors.red.shade400,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
      ],
    );
  }
}
