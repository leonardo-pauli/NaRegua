import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/app_icons.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/presentation/widgets/creative_ui_widgets.dart';
import 'package:barber_flow/core/presentation/widgets/shop_cover_placeholder.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/utils/external_launcher.dart';
import 'package:barber_flow/features/barber/domain/utils/shop_share_helper.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/cubit/home_barbers_cubit.dart';
import 'package:barber_flow/features/home/presentation/state/favorites_state.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_about_tab.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_detail_header.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_services_tab.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_schedule_tab.dart';

class BarberDetailArgs {
  final BarberShop barberShop;
  final String? heroTag;

  const BarberDetailArgs({required this.barberShop, this.heroTag});
}

class BarberDetailPage extends StatefulWidget {
  final BarberShop barberShop;
  final String? heroTag;

  const BarberDetailPage({
    super.key,
    required this.barberShop,
    this.heroTag,
  });

  @override
  State<BarberDetailPage> createState() => _BarberDetailPageState();
}

class _BarberDetailPageState extends State<BarberDetailPage> {
  int _selectedTabIndex = 0;
  String? _selectedTimeSlot;
  DateTime _selectedDate = DateTime.now();

  BarberShop _resolveShop(BuildContext context) {
    try {
      final state = context.watch<HomeBarbersCubit>().state;
      if (state is HomeBarbersLoaded) {
        for (final shop in state.shops) {
          if (shop.id == widget.barberShop.id) return shop;
        }
      }
    } catch (_) {
      // HomeBarbersCubit may not be provided in isolated widget tests.
    }
    return widget.barberShop;
  }

  Future<void> _onRefresh() async {
    try {
      await context.read<HomeBarbersCubit>().refresh();
    } catch (_) {
      // Isolated test fallback.
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _startBooking(BarberShop currentShop) {
    final booking = BookingEntity(
      barberShop: currentShop,
      selectedDate: _selectedTimeSlot != null ? _selectedDate : null,
      selectedTime: _selectedTimeSlot,
    );
    Navigator.pushNamed(context, '/booking_service', arguments: booking);
  }

  @override
  Widget build(BuildContext context) {
    final currentShop = _resolveShop(context);
    if (ResponsiveLayout.isDesktopWeb(context)) {
      return _buildDesktopWebLayout(context, currentShop);
    }

    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.scaffold,
      body: Stack(
        children: [
          AppRefreshIndicator(
            onRefresh: _onRefresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverAppBar(
                  expandedHeight: 248,
                  pinned: true,
                  stretch: true,
                  backgroundColor: AppColors.darkNavy,
                  elevation: 0,
                  leading: Padding(
                    padding: const EdgeInsets.all(8),
                    child: _FrostedCircleButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Voltar',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
                      child: ValueListenableBuilder<Set<String>>(
                        valueListenable: favoritesStore,
                        builder: (context, _, _) {
                          final isFav = favoritesStore.isFavorite(currentShop.id);
                          return _FrostedCircleButton(
                            icon: isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            iconColor: isFav
                                ? const Color(0xFFFF4D67)
                                : Colors.white,
                            tooltip: isFav ? 'Remover favorito' : 'Favoritar',
                            onPressed: () =>
                                favoritesStore.toggleFavorite(currentShop.id),
                          );
                        },
                      ),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    collapseMode: CollapseMode.parallax,
                    background: _buildParallaxCover(currentShop),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 112),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BarberDetailHeader(
                          barberShop: currentShop,
                          showCoverImage: false,
                        ),
                        const SizedBox(height: 24),
                        _buildTabs(),
                        const SizedBox(height: 24),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: KeyedSubtree(
                            key: ValueKey(_selectedTabIndex),
                            child: _buildTabContent(currentShop),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              decoration: BoxDecoration(
                color: palette.surface,
                border: Border(top: BorderSide(color: palette.border)),
                boxShadow: [
                  if (!context.isDarkMode)
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, -4),
                    ),
                ],
              ),
              child: CustomButton(
                text: 'Agendar Agora',
                onPressed: () => _startBooking(currentShop),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopWebLayout(BuildContext context, BarberShop currentShop) {
    final palette = context.palette;
    final lowestPrice = currentShop.services.isEmpty
        ? null
        : currentShop.services
              .map((s) => s.price)
              .reduce((a, b) => a < b ? a : b);

    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: AppBar(
        backgroundColor: palette.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: palette.textPrimary),
          tooltip: 'Voltar',
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                currentShop.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: palette.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 12),
            PulsingOpenBadge(isOpen: currentShop.isCurrentlyOpen()),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Compartilhar',
            icon: Icon(Icons.share_rounded, color: palette.brandPurple),
            onPressed: () => ShopShareHelper.showBarberShopShareSheet(
              context,
              shop: currentShop,
            ),
          ),
          ValueListenableBuilder<Set<String>>(
            valueListenable: favoritesStore,
            builder: (context, _, _) {
              final isFav = favoritesStore.isFavorite(currentShop.id);
              return IconButton(
                tooltip: isFav ? 'Remover favorito' : 'Favoritar',
                icon: Icon(
                  isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: isFav ? const Color(0xFFFF4D67) : palette.textPrimary,
                ),
                onPressed: () => favoritesStore.toggleFavorite(currentShop.id),
              );
            },
          ),
          const SizedBox(width: 12),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: palette.border),
        ),
      ),
      body: SingleChildScrollView(
        child: WebContentContainer(
          desktopPadding: const EdgeInsets.fromLTRB(24, 28, 24, 56),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Wide panoramic hero banner
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SizedBox(
                  height: 310,
                  width: double.infinity,
                  child: _buildParallaxCover(currentShop),
                ),
              ),
              const SizedBox(height: 32),
              // 2-column content + booking sidebar
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 7,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${currentShop.name} - ${currentShop.subtitle}',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: palette.textPrimary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              size: 18,
                              color: palette.brandOrange,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${currentShop.address} (${currentShop.distance})',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Icon(
                              Icons.star_rounded,
                              color: Colors.amber,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${currentShop.rating.toStringAsFixed(1)} (${currentShop.reviewsCount})',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        _buildTabs(),
                        const SizedBox(height: 24),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: palette.border),
                          ),
                          child: _buildTabContent(currentShop),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 32),
                  // Right Booking & Actions Card
                  SizedBox(
                    width: 360,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: palette.border),
                        boxShadow: [
                          BoxShadow(
                            color: palette.cardShadow,
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      lowestPrice != null
                                          ? 'Serviços a partir de'
                                          : 'Agendamento Online',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: palette.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      lowestPrice != null
                                          ? 'R\$ ${lowestPrice.toStringAsFixed(2).replaceAll('.', ',')}'
                                          : 'Pague no local',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.brandOrange.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'No local',
                                  style: TextStyle(
                                    color: palette.brandOrange,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_selectedTimeSlot != null) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: palette.brandPurple.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: palette.brandPurple.withValues(
                                    alpha: 0.3,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 18,
                                    color: palette.brandPurple,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Horário selecionado: ${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')} às $_selectedTimeSlot',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          CustomButton(
                            text: 'Agendar Agora',
                            onPressed: () => _startBooking(currentShop),
                          ),
                          const SizedBox(height: 18),
                          Divider(color: palette.divider, height: 1),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Seg - Sex',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: palette.textSecondary,
                                ),
                              ),
                              Text(
                                currentShop.weekdayHours,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: palette.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Sáb - Dom',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: palette.textSecondary,
                                ),
                              ),
                              Text(
                                currentShop.weekendHours,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: palette.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Divider(color: palette.divider, height: 1),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: () {
                              ExternalLauncher.openWhatsApp(
                                context,
                                phoneNumber: currentShop.phoneNumber,
                                message:
                                    'Olá! Vi a ${currentShop.name} no Na Régua e gostaria de tirar uma dúvida.',
                              );
                            },
                            icon: AppIcons.whatsapp(size: 18),
                            label: const Text(
                              'Falar no WhatsApp',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF25D366),
                              side: const BorderSide(color: Color(0xFF25D366)),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () {
                              ExternalLauncher.openMaps(
                                context,
                                address: currentShop.address,
                                latitude: currentShop.latitude,
                                longitude: currentShop.longitude,
                              );
                            },
                            icon: const Icon(
                              Icons.location_on_rounded,
                              size: 18,
                            ),
                            label: const Text(
                              'Como chegar (Maps)',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: palette.brandPurple,
                              side: BorderSide(color: palette.brandPurple),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Expanded(child: _buildTabItem(0, Icons.info_outline, 'Sobre')),
          _buildTabSeparator(),
          Expanded(child: _buildTabItem(1, Icons.content_cut, 'Serviços')),
          _buildTabSeparator(),
          Expanded(child: _buildTabItem(2, Icons.calendar_month, 'Horários')),
        ],
      ),
    );
  }

  Widget _buildTabSeparator() {
    return Container(
      height: 20,
      width: 1,
      color: context.palette.border,
      margin: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  Widget _buildTabItem(int index, IconData icon, String label) {
    final isSelected = _selectedTabIndex == index;
    final palette = context.palette;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: isSelected ? palette.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: isSelected
            ? Border.all(color: palette.brandOrange.withValues(alpha: 0.45))
            : null,
        boxShadow: isSelected && !context.isDarkMode
            ? [
                BoxShadow(
                  color: palette.cardShadow,
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedTabIndex = index;
            });
          },
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: isSelected
                      ? palette.brandOrange
                      : palette.textSecondary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected
                          ? palette.textPrimary
                          : palette.textSecondary,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(BarberShop shop) {
    switch (_selectedTabIndex) {
      case 1:
        return BarberServicesTab(barberShop: shop);
      case 2:
        return BarberScheduleTab(
          barberShop: shop,
          selectedDate: _selectedDate,
          selectedTimeSlot: _selectedTimeSlot,
          onDateChanged: (date) {
            setState(() {
              _selectedDate = date;
              _selectedTimeSlot = null;
            });
          },
          onTimeSlotChanged: (time) {
            setState(() {
              _selectedTimeSlot = time;
            });
          },
        );
      case 0:
      default:
        return BarberAboutTab(barberShop: shop);
    }
  }

  Widget _buildParallaxCover(BarberShop shop) {
    final image = shop.imageUrl.isNotEmpty
        ? AppNetworkImage(
            imageUrl: shop.imageUrl,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            errorWidget: (context, url, error) => const ShopCoverPlaceholder(
              width: double.infinity,
              height: double.infinity,
              iconSize: 60,
            ),
          )
        : const ShopCoverPlaceholder(
            width: double.infinity,
            height: double.infinity,
            iconSize: 60,
          );

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.heroTag != null
            ? Hero(tag: widget.heroTag!, child: image)
            : image,
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.35),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.55),
              ],
              stops: const [0.0, 0.45, 1.0],
            ),
          ),
        ),
        Positioned(
          left: 20,
          bottom: 16,
          child: PulsingOpenBadge(
            isOpen: shop.isCurrentlyOpen(),
            solid: true,
          ),
        ),
        Positioned(
          right: 20,
          bottom: 16,
          child: GlassBadge(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, color: Colors.amber, size: 15),
                const SizedBox(width: 4),
                Text(
                  shop.rating.toStringAsFixed(1),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FrostedCircleButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String tooltip;
  final VoidCallback onPressed;

  const _FrostedCircleButton({
    required this.icon,
    this.iconColor = Colors.white,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.darkNavy.withValues(alpha: 0.58),
        shape: CircleBorder(
          side: BorderSide(color: Colors.white.withValues(alpha: 0.24)),
        ),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, color: iconColor, size: 20),
          ),
        ),
      ),
    );
  }
}
