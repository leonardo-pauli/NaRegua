import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/creative_ui_widgets.dart';
import 'package:barber_flow/core/presentation/widgets/shop_cover_placeholder.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/pages/barber_detail_page.dart';
import 'package:barber_flow/features/home/presentation/state/favorites_state.dart';
import 'package:flutter/material.dart';

/// Bespoke vertical desktop card for 2–3 column grids on Desktop Web.
/// Includes hover elevation, 16:9 cover banner, top services preview, and CTA.
class WebBarberGridCard extends StatefulWidget {
  final BarberShop barberShop;
  final String heroPrefix;

  const WebBarberGridCard({
    super.key,
    required this.barberShop,
    this.heroPrefix = 'web_grid',
  });

  @override
  State<WebBarberGridCard> createState() => _WebBarberGridCardState();
}

class _WebBarberGridCardState extends State<WebBarberGridCard> {
  bool _isHovered = false;

  double? get _lowestPrice {
    if (widget.barberShop.services.isEmpty) return null;
    return widget.barberShop.services
        .map((s) => s.price)
        .reduce((a, b) => a < b ? a : b);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final shop = widget.barberShop;
    final isOpen = shop.isCurrentlyOpen();
    final heroTag = '${widget.heroPrefix}_${shop.id}';
    final lowestPrice = _lowestPrice;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () {
          Navigator.pushNamed(
            context,
            AppRouter.barberDetail,
            arguments: BarberDetailArgs(barberShop: shop, heroTag: heroTag),
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _isHovered ? -4 : 0, 0),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _isHovered
                  ? palette.brandPurple.withValues(alpha: 0.45)
                  : palette.border,
              width: _isHovered ? 1.4 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: palette.cardShadow.withValues(
                  alpha: _isHovered ? 0.16 : 0.07,
                ),
                blurRadius: _isHovered ? 24 : 12,
                offset: Offset(0, _isHovered ? 10 : 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 16:9 Cover Image
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: heroTag,
                      child: shop.imageUrl.isNotEmpty
                          ? AppNetworkImage(
                              imageUrl: shop.imageUrl,
                              fit: BoxFit.cover,
                              errorWidget: (_, _, _) =>
                                  const ShopCoverPlaceholder(iconSize: 40),
                            )
                          : const ShopCoverPlaceholder(iconSize: 40),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.18),
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.35),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: PulsingOpenBadge(isOpen: isOpen),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: ValueListenableBuilder<Set<String>>(
                        valueListenable: favoritesStore,
                        builder: (context, _, _) {
                          final isFav = favoritesStore.isFavorite(shop.id);
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.42),
                              shape: BoxShape.circle,
                            ),
                            child: AnimatedFavoriteHeart(
                              isFavorite: isFav,
                              size: 20,
                              onToggle: () =>
                                  favoritesStore.toggleFavorite(shop.id),
                            ),
                          );
                        },
                      ),
                    ),
                    if (shop.rating > 0)
                      Positioned(
                        bottom: 10,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.68),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: Colors.amber,
                                size: 15,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${shop.rating.toStringAsFixed(1)} (${shop.reviewsCount})',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Card Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shop.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            size: 14,
                            color: palette.brandOrange,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${shop.address} • ${shop.distance}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: palette.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (shop.services.isNotEmpty)
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: shop.services.take(2).map((svc) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: palette.surfaceElevated,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: palette.border),
                              ),
                              child: Text(
                                svc.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: palette.textSecondary,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      const Spacer(),
                      Divider(color: palette.divider, height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lowestPrice != null ? 'A partir de' : 'Horários',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: palette.textMuted,
                                ),
                              ),
                              Text(
                                lowestPrice != null
                                    ? 'R\$ ${lowestPrice.toStringAsFixed(2).replaceAll('.', ',')}'
                                    : shop.weekdayHours,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: palette.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryOrange,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Agendar',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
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
