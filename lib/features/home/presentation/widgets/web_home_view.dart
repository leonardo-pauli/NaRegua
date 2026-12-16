import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/app_icons.dart';
import 'package:barber_flow/core/presentation/widgets/creative_ui_widgets.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/services/location_service.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/booking/presentation/state/booking_state.dart';
import 'package:barber_flow/features/home/domain/entities/barber_filter.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/cubit/home_barbers_cubit.dart';
import 'package:barber_flow/features/home/presentation/pages/explore_barbers_page.dart';
import 'package:barber_flow/features/home/presentation/state/favorites_state.dart';
import 'package:barber_flow/features/home/presentation/widgets/active_booking_card.dart';
import 'package:barber_flow/features/home/presentation/widgets/filter_overlay.dart';
import 'package:barber_flow/features/home/presentation/widgets/web_barber_grid_card.dart';
import 'package:barber_flow/features/profile/presentation/widgets/profile_header_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Bespoke Desktop Website Home for Clients:
/// Editorial Hero Banner + integrated search + 3-column barbershop showcase
/// + split map banner + minimal website footer.
class WebHomeView extends StatefulWidget {
  const WebHomeView({super.key});

  @override
  State<WebHomeView> createState() => _WebHomeViewState();
}

class _WebHomeViewState extends State<WebHomeView> {
  final _searchController = TextEditingController();

  static const _quickFilters = [
    ('Aberto agora', Icons.bolt_rounded),
    ('Corte básico', Icons.content_cut_rounded),
    ('Coloração', Icons.brush_outlined),
    ('Tratamento', Icons.spa_outlined),
  ];

  @override
  void initState() {
    super.initState();
    LocationService.instance.fetchInitialLocationOnce();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _submitSearch({BarberFilterCriteria? criteria}) {
    Navigator.pushNamed(
      context,
      AppRouter.exploreBarbers,
      arguments: ExploreBarbersArgs(
        initialQuery: _searchController.text.trim(),
        initialCriteria: criteria ?? const BarberFilterCriteria(),
      ),
    );
  }

  Future<void> _openFilterModal() async {
    final result = await FilterOverlay.show(context);
    if (result != null && mounted) {
      _submitSearch(criteria: result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.scaffold,
      body: ValueListenableBuilder<List<BookingEntity>>(
        valueListenable: bookingStore,
        builder: (context, _, _) {
          final activeBooking = bookingStore.nextActiveBooking;
          return BlocBuilder<HomeBarbersCubit, HomeBarbersState>(
            builder: (context, state) {
              final shops = state is HomeBarbersLoaded
                  ? state.shops
                  : const <BarberShop>[];

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeroBanner(
                      context,
                      shopsCount: shops.length,
                      activeBooking: activeBooking,
                    ),
                    const SizedBox(height: 44),
                    WebContentContainer(
                      desktopPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (state is HomeBarbersLoading)
                            _buildLoadingGrid(context)
                          else if (state is HomeBarbersError)
                            _buildErrorState(context, state.message)
                          else if (shops.isEmpty)
                            _buildEmptyState(context)
                          else ...[
                            _buildFavoritesSection(context, shops),
                            _buildShowcaseSection(context, shops),
                          ],
                          const SizedBox(height: 52),
                          _buildMapDiscoveryBanner(context, shops.length),
                          const SizedBox(height: 56),
                        ],
                      ),
                    ),
                    _buildFooter(context),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildHeroBanner(
    BuildContext context, {
    required int shopsCount,
    required BookingEntity? activeBooking,
  }) {
    final palette = context.palette;

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.purpleHeaderGradient),
      child: Stack(
        children: [
          const Positioned.fill(child: BarberPatternOverlay()),
          Positioned(
            right: -60,
            top: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryOrange.withValues(alpha: 0.14),
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ResponsiveLayout.maxContentWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 52,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Left: Editorial copy + Search bar + Quick categories
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ValueListenableBuilder<String>(
                            valueListenable:
                                LocationService.instance.displayLocation,
                            builder: (_, city, _) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.location_on_rounded,
                                      size: 15,
                                      color: AppColors.primaryOrange,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      shopsCount > 0
                                          ? '$city • $shopsCount barbearias disponíveis'
                                          : city,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Seu próximo corte,\nsem fila e no horário certo.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 40,
                              fontWeight: FontWeight.w800,
                              height: 1.12,
                              letterSpacing: -0.8,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Compare avaliações verificadas, veja o portfólio de cortes e agende direto na agenda do barbeiro — com pagamento no local.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.82),
                              fontSize: 15.5,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 28),
                          // Integrated Web Search Bar
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: palette.surface,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  blurRadius: 24,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                const SizedBox(width: 12),
                                Icon(
                                  Icons.search_rounded,
                                  color: palette.textSecondary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: _searchController,
                                    onSubmitted: (_) => _submitSearch(),
                                    style: TextStyle(
                                      color: palette.textPrimary,
                                      fontSize: 15,
                                    ),
                                    decoration: InputDecoration(
                                      hintText:
                                          'Buscar por barbearia, bairro ou serviço...',
                                      hintStyle: TextStyle(
                                        color: palette.textMuted,
                                      ),
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      filled: false,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 12,
                                          ),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Filtros avançados',
                                  onPressed: _openFilterModal,
                                  icon: Icon(
                                    Icons.tune_rounded,
                                    color: palette.brandPurple,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                ElevatedButton(
                                  onPressed: () => _submitSearch(),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryOrange,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    minimumSize: const Size(0, 48),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                  ),
                                  child: const Text(
                                    'Buscar',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          // Quick Filter Chips
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: _quickFilters.map((entry) {
                              final (label, icon) = entry;
                              return InkWell(
                                onTap: () {
                                  if (label == 'Aberto agora') {
                                    _submitSearch(
                                      criteria: const BarberFilterCriteria(
                                        onlyOpenNow: true,
                                      ),
                                    );
                                  } else {
                                    _submitSearch(
                                      criteria: BarberFilterCriteria(
                                        category: label,
                                      ),
                                    );
                                  }
                                },
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.18,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        icon,
                                        size: 15,
                                        color: AppColors.primaryOrange,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        label,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 44),
                    // Right: Active Booking Card or Brand Highlights Card
                    Expanded(
                      flex: 4,
                      child: activeBooking != null
                          ? ActiveBookingCard(activeBooking: activeBooking)
                          : _buildHeroValueCard(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroValueCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primaryOrange.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: AppIcons.scissorsComb(
                  size: 22,
                  color: AppColors.primaryOrange,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Por que agendar pelo Na Régua?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildHighlightRow(
            Icons.event_available_rounded,
            'Horários reais em tempo real',
            'Sem espera ou mensagens sem resposta no WhatsApp.',
          ),
          const SizedBox(height: 14),
          _buildHighlightRow(
            Icons.storefront_rounded,
            'Pagamento direto no local',
            'Agende grátis e pague só quando finalizar seu corte.',
          ),
          const SizedBox(height: 14),
          _buildHighlightRow(
            Icons.star_rounded,
            'Portfólio e avaliações reais',
            'Veja fotos dos cortes e notas de clientes atendidos.',
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRouter.register,
                  arguments: 'barber',
                );
              },
              icon: const Icon(Icons.store_mall_directory_outlined, size: 18),
              label: const Text(
                'Sou barbeiro • Cadastrar barbearia',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightRow(IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primaryOrange, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 12.5,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFavoritesSection(BuildContext context, List<BarberShop> shops) {
    final palette = context.palette;

    return ValueListenableBuilder<Set<String>>(
      valueListenable: favoritesStore,
      builder: (context, _, _) {
        final favs = favoritesStore.favoriteShops(shops);
        if (favs.isEmpty) return const SizedBox.shrink();
        final cols = ResponsiveLayout.gridColumns(context);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.favorite_rounded,
                  color: Color(0xFFFF4D67),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Suas Favoritas',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: favs.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                crossAxisSpacing: 22,
                mainAxisSpacing: 22,
                childAspectRatio: 0.92,
              ),
              itemBuilder: (_, index) => WebBarberGridCard(
                barberShop: favs[index],
                heroPrefix: 'web_fav',
              ),
            ),
            const SizedBox(height: 44),
          ],
        );
      },
    );
  }

  Widget _buildShowcaseSection(BuildContext context, List<BarberShop> shops) {
    final palette = context.palette;
    final cols = ResponsiveLayout.gridColumns(context);
    final displayShops = shops.take(6).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Barbearias em Destaque',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Escolha a barbearia ideal perto de você e marque seu horário.',
                  style: TextStyle(fontSize: 14, color: palette.textSecondary),
                ),
              ],
            ),
            OutlinedButton.icon(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRouter.exploreBarbers),
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: const Text(
                'Ver todas',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.brandPurple,
                side: BorderSide(color: palette.brandPurple),
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: displayShops.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: 22,
            mainAxisSpacing: 22,
            childAspectRatio: 0.92,
          ),
          itemBuilder: (_, index) => WebBarberGridCard(
            barberShop: displayShops[index],
            heroPrefix: 'web_home',
          ),
        ),
      ],
    );
  }

  Widget _buildMapDiscoveryBanner(BuildContext context, int shopsCount) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: palette.cardShadow,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: palette.brandPurple.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.map_rounded,
                        size: 16,
                        color: palette.brandPurple,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Mapa Interativo',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: palette.brandPurple,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Prefere encontrar uma barbearia pelo bairro?',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Visualize todas as barbearias cadastradas no mapa, confira distância em tempo real e trace rotas direto pelo Google Maps.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRouter.barbersMap),
                  icon: const Icon(Icons.location_on_rounded, size: 18),
                  label: Text(
                    shopsCount > 0
                        ? 'Abrir Mapa ($shopsCount barbearias)'
                        : 'Abrir Mapa Interativo',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkNavy,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 32),
          Expanded(
            flex: 4,
            child: Container(
              height: 190,
              decoration: BoxDecoration(
                gradient: AppColors.purpleHeaderGradient,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Positioned.fill(child: BarberPatternOverlay()),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primaryOrange,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryOrange.withValues(
                                alpha: 0.4,
                              ),
                              blurRadius: 18,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.location_on_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Ver barbearias perto de mim',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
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
    );
  }

  Widget _buildLoadingGrid(BuildContext context) {
    final cols = ResponsiveLayout.gridColumns(context);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cols * 2,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 22,
        mainAxisSpacing: 22,
        childAspectRatio: 0.92,
      ),
      itemBuilder: (_, _) => const AppShimmerCard(height: 260),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    final palette = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.textPrimary),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: () => context.read<HomeBarbersCubit>().startWatching(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryOrange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: [
          const LayeredEmptyMedallion(icon: Icons.storefront_outlined),
          const SizedBox(height: 16),
          Text(
            'Nenhuma barbearia cadastrada ainda',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Assim que barbearias publicarem seus perfis, elas aparecerão aqui.',
            style: TextStyle(color: palette.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ResponsiveLayout.maxContentWidth,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  AppIcons.scissorsComb(
                    size: 18,
                    color: palette.brandOrange,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Na Régua • Agendamento para Barbearias',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRouter.exploreBarbers),
                    child: const Text('Explorar'),
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRouter.help),
                    child: const Text('Ajuda e Suporte'),
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRouter.about),
                    child: const Text('Sobre'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
