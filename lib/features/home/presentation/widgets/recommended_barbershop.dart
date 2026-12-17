import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/creative_ui_widgets.dart';
import 'package:barber_flow/core/presentation/widgets/na_regua_ui.dart';
import 'package:barber_flow/core/presentation/widgets/shop_cover_placeholder.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/pages/barber_detail_page.dart';
import 'package:flutter/material.dart';

class RecommendedBarbershop extends StatelessWidget {
  final BarberShop shop;

  const RecommendedBarbershop({super.key, required this.shop});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final heroTag = 'recommended-${shop.id}';
    final cover = shop.imageUrl.trim().isNotEmpty
        ? AppNetworkImage(
            imageUrl: shop.imageUrl,
            height: 196,
            width: double.infinity,
            fit: BoxFit.cover,
            errorWidget: (_, _, _) => const ShopCoverPlaceholder(
              height: 196,
              width: double.infinity,
              iconSize: 44,
            ),
          )
        : const ShopCoverPlaceholder(
            height: 196,
            width: double.infinity,
            iconSize: 44,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const NaReguaSectionHeader(
          eyebrow: 'Curadoria',
          title: 'Mais Recomendadas',
        ),
        const SizedBox(height: 10),
        const NaReguaPrecisionRule(),
        const SizedBox(height: 16),
        BouncyTap(
          onTap: () {
            Navigator.pushNamed(
              context,
              '/barber_detail',
              arguments: BarberDetailArgs(barberShop: shop, heroTag: heroTag),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: AppRadius.card,
                child: Stack(
                  children: [
                    Hero(tag: heroTag, child: cover),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: GlassBadge(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: AppColors.orangeLight,
                              size: 13,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${shop.rating.toStringAsFixed(1)} · TOP AVALIADA',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: PulsingOpenBadge(
                        isOpen: shop.isCurrentlyOpen(),
                        solid: true,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 11,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.primaryOrange,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(AppRadius.sm),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Text(
                              'Agendar',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: 6),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 15,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${shop.name} - ${shop.subtitle}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.displayStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          shop.address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.primaryOrange,
                        size: 16,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        shop.rating.toStringAsFixed(1),
                        style: AppTheme.displayStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
