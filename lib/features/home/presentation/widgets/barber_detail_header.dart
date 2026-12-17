import 'package:flutter/material.dart';
import 'package:barber_flow/core/presentation/widgets/app_icons.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/app_toast.dart';
import 'package:barber_flow/core/presentation/widgets/shop_cover_placeholder.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/core/utils/external_launcher.dart';
import 'package:barber_flow/features/barber/domain/utils/shop_share_helper.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/state/favorites_state.dart';

class BarberDetailHeader extends StatelessWidget {
  final BarberShop barberShop;
  final String? heroTag;
  final bool showCoverImage;

  const BarberDetailHeader({
    super.key,
    required this.barberShop,
    this.heroTag,
    this.showCoverImage = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showCoverImage) ...[_buildCoverImage(), const SizedBox(height: 16)],
        _buildTitleAndInfo(context),
        const SizedBox(height: 22),
        _buildActionButtons(context),
      ],
    );
  }

  Widget _buildCoverImage() {
    final image = barberShop.imageUrl.isNotEmpty
        ? AppNetworkImage(
            imageUrl: barberShop.imageUrl,
            height: 220,
            width: double.infinity,
            fit: BoxFit.cover,
            errorWidget: (context, url, error) {
              return const ShopCoverPlaceholder(
                height: 220,
                width: double.infinity,
                iconSize: 56,
              );
            },
          )
        : const ShopCoverPlaceholder(
            height: 220,
            width: double.infinity,
            iconSize: 56,
          );

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          heroTag != null ? Hero(tag: heroTag!, child: image) : image,
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: barberShop.isCurrentlyOpen()
                    ? const Color(0xFF10B981)
                    : Colors.red,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                barberShop.isCurrentlyOpen() ? 'Aberto' : 'Fechado',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleAndInfo(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${barberShop.name} - ${barberShop.subtitle}',
          style: AppTheme.displayStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                Icons.location_on_rounded,
                size: 16,
                color: palette.brandOrange,
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                '${barberShop.address} (${barberShop.distance})',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13.5, color: palette.textSecondary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(
              Icons.star_rounded,
              color: AppColors.primaryOrange,
              size: 17,
            ),
            const SizedBox(width: 4),
            Text(
              barberShop.rating.toStringAsFixed(1),
              style: AppTheme.displayStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '(${barberShop.reviewsCount})',
              style: TextStyle(fontSize: 13.5, color: palette.textSecondary),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildActionButton(
          context,
          Icons.location_on_rounded,
          'Mapa',
          context.palette.brandOrange,
          onTap: () {
            ExternalLauncher.openMaps(
              context,
              address: barberShop.address,
              latitude: barberShop.latitude,
              longitude: barberShop.longitude,
            );
          },
        ),
        _buildActionButton(
          context,
          Icons.chat,
          'WhatsApp',
          const Color(0xFF25D366),
          iconWidget: AppIcons.whatsapp(size: 23),
          onTap: () {
            ExternalLauncher.openWhatsApp(
              context,
              phoneNumber: barberShop.phoneNumber,
              message:
                  'Olá! Vi a ${barberShop.name} no Na Régua e gostaria de tirar uma dúvida.',
            );
          },
        ),
        _buildActionButton(
          context,
          Icons.share,
          'Compartilhar',
          context.palette.brandPurple,
          onTap: () => ShopShareHelper.showBarberShopShareSheet(
            context,
            shop: barberShop,
          ),
        ),
        ValueListenableBuilder<Set<String>>(
          valueListenable: favoritesStore,
          builder: (context, _, _) {
            final isFav = favoritesStore.isFavorite(barberShop.id);
            return _buildActionButton(
              context,
              isFav ? Icons.favorite : Icons.favorite_border,
              isFav ? 'Favoritado' : 'Favorito',
              isFav ? const Color(0xFFFF4D67) : context.palette.textSecondary,
              onTap: () {
                favoritesStore.toggleFavorite(barberShop.id);
                if (isFav) {
                  AppToast.info(
                    context,
                    '${barberShop.name} removida dos favoritos.',
                  );
                } else {
                  AppToast.success(
                    context,
                    '${barberShop.name} salva nos favoritos!',
                  );
                }
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    IconData icon,
    String label,
    Color iconColor, {
    Widget? iconWidget,
    VoidCallback? onTap,
  }) {
    final palette = context.palette;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap ?? () {},
        borderRadius: AppRadius.control,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Column(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: palette.surface,
                  border: Border.all(color: palette.border),
                  borderRadius: AppRadius.control,
                ),
                child: Center(
                  child: iconWidget ?? Icon(icon, color: iconColor, size: 20),
                ),
              ),
              const SizedBox(height: 7),
              Text(
                label,
                style: TextStyle(
                  color: palette.textSecondary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
