import 'package:flutter/material.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/na_regua_ui.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';

class BarberServicesTab extends StatelessWidget {
  final BarberShop barberShop;

  const BarberServicesTab({super.key, required this.barberShop});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const NaReguaSectionHeader(
          eyebrow: 'Menu de serviços',
          title: 'Nossos Serviços',
        ),
        const SizedBox(height: 10),
        const NaReguaPrecisionRule(),
        const SizedBox(height: 4),
        if (barberShop.services.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                'Nenhum serviço cadastrado',
                style: TextStyle(color: palette.textMuted),
              ),
            ),
          )
        else
          ...barberShop.services.map(
            (service) => _buildServiceItem(
              context,
              service.name,
              service.description,
              service.price,
              service.formattedDuration,
              service.imageUrl,
            ),
          ),
      ],
    );
  }

  Widget _buildServiceItem(
    BuildContext context,
    String name,
    String description,
    double price,
    String duration,
    String imageUrl,
  ) {
    final palette = context.palette;
    final imageProvider = AppImageHelper.imageProvider(imageUrl);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.divider)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: palette.surfaceElevated,
              borderRadius: AppRadius.chip,
              border: Border.all(color: palette.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: imageProvider != null
                ? Image(
                    image: imageProvider,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Icon(
                      Icons.content_cut_rounded,
                      color: palette.brandOrange,
                      size: 20,
                    ),
                  )
                : Icon(
                    Icons.content_cut_rounded,
                    color: palette.brandOrange,
                    size: 20,
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTheme.displayStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15.5,
                    color: palette.textPrimary,
                  ),
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: palette.textSecondary, fontSize: 12.5),
                  ),
                ],
                const SizedBox(height: 5),
                Text(
                  duration,
                  style: TextStyle(
                    color: palette.textMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'R\$ ${price.toInt()}',
            style: AppTheme.displayStyle(
              fontWeight: FontWeight.w700,
              fontSize: 17,
              color: palette.brandOrange,
            ),
          ),
        ],
      ),
    );
  }
}
