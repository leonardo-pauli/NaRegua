import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/creative_ui_widgets.dart';
import 'package:barber_flow/core/presentation/widgets/shop_cover_placeholder.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/pages/barber_detail_page.dart';
import 'package:flutter/material.dart';

class ExploreFeaturedCarousel extends StatefulWidget {
  final List<BarberShop> shops;

  const ExploreFeaturedCarousel({super.key, this.shops = const []});

  @override
  State<ExploreFeaturedCarousel> createState() =>
      _ExploreFeaturedCarouselState();
}

class _ExploreFeaturedCarouselState extends State<ExploreFeaturedCarousel> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final featured = widget.shops.take(4).toList();
    if (featured.isEmpty) {
      return const SizedBox.shrink();
    }

    final palette = context.palette;
    final activeIndex = _currentPage.clamp(0, featured.length - 1);

    return Column(
      children: [
        SizedBox(
          height: 292,
          child: PageView.builder(
            controller: _pageController,
            itemCount: featured.length,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemBuilder: (context, index) {
              final shop = featured[index];
              final heroTag = 'explore-feat-${shop.id}';
              final cover = shop.imageUrl.trim().isNotEmpty
                  ? AppNetworkImage(
                      imageUrl: shop.imageUrl,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) => const ShopCoverPlaceholder(
                        height: 200,
                        width: double.infinity,
                        iconSize: 48,
                      ),
                    )
                  : const ShopCoverPlaceholder(
                      height: 200,
                      width: double.infinity,
                      iconSize: 48,
                    );
              return BouncyTap(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/barber_detail',
                    arguments: BarberDetailArgs(
                      barberShop: shop,
                      heroTag: heroTag,
                    ),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: AppRadius.card,
                          child: Hero(tag: heroTag, child: cover),
                        ),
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
                                  shop.rating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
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
                                bottomRight: Radius.circular(AppRadius.lg),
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
                    const SizedBox(height: 12),
                    Text(
                      shop.subtitle.trim().isNotEmpty
                          ? '${shop.name} - ${shop.subtitle}'
                          : shop.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.displayStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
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
                            shop.distance.trim().isNotEmpty
                                ? '${shop.address} (${shop.distance})'
                                : shop.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Colors.amber,
                          size: 15,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          shop.rating.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: palette.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        if (featured.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: List.generate(featured.length, (index) {
              final selected = index == activeIndex;
              return Padding(
                padding: const EdgeInsets.only(left: 4),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: selected ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: selected ? palette.brandOrange : palette.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}
