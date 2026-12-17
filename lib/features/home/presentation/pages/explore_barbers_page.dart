import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/presentation/widgets/web_client_navbar.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/features/home/domain/entities/barber_filter.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/cubit/home_barbers_cubit.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_card.dart';
import 'package:barber_flow/features/home/presentation/widgets/explore_featured_carousel.dart';
import 'package:barber_flow/features/home/presentation/widgets/filter_overlay.dart';
import 'package:barber_flow/features/home/presentation/widgets/web_barber_grid_card.dart';

class ExploreBarbersArgs {
  final String initialQuery;
  final BarberFilterCriteria initialCriteria;

  const ExploreBarbersArgs({
    this.initialQuery = '',
    this.initialCriteria = const BarberFilterCriteria(),
  });
}

class ExploreBarbersPage extends StatefulWidget {
  final String initialQuery;
  final BarberFilterCriteria initialCriteria;

  const ExploreBarbersPage({
    super.key,
    this.initialQuery = '',
    this.initialCriteria = const BarberFilterCriteria(),
  });

  @override
  State<ExploreBarbersPage> createState() => _ExploreBarbersPageState();
}

class _ExploreBarbersPageState extends State<ExploreBarbersPage> {
  static const List<String> _categories = [
    'Todos os serviços',
    'Aberto agora',
    'Corte básico',
    'Coloração',
    'Tratamento',
    'Massagem',
    'Corte infantil',
  ];

  late final TextEditingController _searchController;
  late BarberFilterCriteria _criteria;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    _criteria = widget.initialCriteria;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BarberShop> _filterShops(List<BarberShop> source) => filterBarberShops(
    source,
    query: _searchController.text,
    criteria: _criteria,
  );

  bool _isChipSelected(String chip) {
    if (chip == 'Todos os serviços') {
      return _criteria.category == null && !_criteria.onlyOpenNow;
    }
    if (chip == 'Aberto agora') {
      return _criteria.onlyOpenNow;
    }
    return _criteria.category == chip;
  }

  void _onChipTapped(String chip) {
    setState(() {
      if (chip == 'Todos os serviços') {
        _criteria = _criteria.copyWith(clearCategory: true, onlyOpenNow: false);
      } else if (chip == 'Aberto agora') {
        _criteria = _criteria.copyWith(onlyOpenNow: !_criteria.onlyOpenNow);
      } else {
        final isSame = _criteria.category == chip;
        _criteria = isSame
            ? _criteria.copyWith(clearCategory: true)
            : _criteria.copyWith(category: chip);
      }
    });
  }

  Future<void> _openFilterOverlay() async {
    final result = await FilterOverlay.show(
      context,
      initialCriteria: _criteria,
    );
    if (result != null && mounted) {
      setState(() {
        _criteria = result;
      });
    }
  }

  void _clearAllFilters() {
    setState(() {
      _searchController.clear();
      _criteria = const BarberFilterCriteria();
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDesktopWeb = ResponsiveLayout.isDesktopWeb(context);

    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: isDesktopWeb
          ? WebDesktopPageBar(
              title: 'Explorar Barbearias',
              backLabel: 'Início',
              actions: [
                WebDesktopActionButton(
                  icon: Icons.map_outlined,
                  label: 'Ver no mapa',
                  onPressed: () {
                    Navigator.pushNamed(context, AppRouter.barbersMap);
                  },
                ),
              ],
            )
          : AppBar(
              backgroundColor: palette.scaffold,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: palette.textPrimary),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(
                'Explorar Barbearias',
                style: AppTheme.displayStyle(
                  color: palette.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 19,
                ),
              ),
              centerTitle: false,
              actions: [
                IconButton(
                  tooltip: 'Ver no mapa',
                  icon: Icon(Icons.map_outlined, color: palette.brandPurple),
                  onPressed: () {
                    Navigator.pushNamed(context, AppRouter.barbersMap);
                  },
                ),
              ],
            ),
      body: BlocBuilder<HomeBarbersCubit, HomeBarbersState>(
        builder: (context, state) {
          final loadedShops = state is HomeBarbersLoaded
              ? state.shops
              : const <BarberShop>[];

          return AppRefreshIndicator(
            onRefresh: () => context.read<HomeBarbersCubit>().refresh(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: WebContentContainer(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      if (loadedShops.isNotEmpty &&
                          !ResponsiveLayout.isDesktopWeb(context)) ...[
                        ExploreFeaturedCarousel(shops: loadedShops),
                        const SizedBox(height: 24),
                      ],
                      _buildSearchBar(context),
                      const SizedBox(height: 20),
                      _buildCategories(context),
                      const SizedBox(height: 12),
                      _buildSortBar(context),
                      const SizedBox(height: 20),
                      if (state is HomeBarbersLoading)
                        const Column(
                          children: [
                            AppShimmerCard(height: 112),
                            SizedBox(height: 14),
                            AppShimmerCard(height: 112),
                            SizedBox(height: 14),
                            AppShimmerCard(height: 112),
                          ],
                        )
                      else if (state is HomeBarbersError)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: Column(
                              children: [
                                Text(
                                  state.message,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: palette.textPrimary),
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton(
                                  onPressed: () {
                                    context
                                        .read<HomeBarbersCubit>()
                                        .startWatching();
                                  },
                                  child: const Text('Tentar novamente'),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: KeyedSubtree(
                            key: ValueKey(
                              '${_searchController.text}|${_criteria.category}|${_criteria.onlyOpenNow}|${_criteria.minRating}|${_criteria.maxDistanceKm}|${_criteria.sortBy.name}',
                            ),
                            child: _buildBarbersList(
                              context,
                              _filterShops(
                                state is HomeBarbersLoaded
                                    ? state.shops
                                    : const [],
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final palette = context.palette;

    return Row(
      children: [
        Expanded(
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: AppRadius.control,
              border: Border.all(color: palette.border),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              textInputAction: TextInputAction.search,
              style: TextStyle(color: palette.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Buscar barbeiros, serviços...',
                hintStyle: TextStyle(color: palette.textMuted, fontSize: 14),
                prefixIcon: Icon(Icons.search, color: palette.textSecondary),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.close, color: palette.textSecondary),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                          });
                        },
                      )
                    : null,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Stack(
          children: [
            BouncyTap(
              onTap: _openFilterOverlay,
              child: Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? AppColors.primaryOrange
                      : AppColors.darkNavy,
                  borderRadius: AppRadius.control,
                ),
                child: const Icon(
                  Icons.tune_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
            if (_criteria.hasActiveFilters)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryOrange,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildSortBar(BuildContext context) {
    final palette = context.palette;

    return Row(
      children: [
        Icon(Icons.sort_rounded, size: 16, color: palette.textSecondary),
        const SizedBox(width: 6),
        Text(
          'Ordenar:',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: BarberSortOption.values.map((option) {
                final selected = _criteria.sortBy == option;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _criteria = _criteria.copyWith(sortBy: option);
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? (context.isDarkMode
                                  ? AppColors.primaryOrange
                                  : AppColors.darkNavy)
                            : palette.surface,
                        borderRadius: AppRadius.chip,
                        border: Border.all(
                          color: selected ? Colors.transparent : palette.border,
                        ),
                      ),
                      child: Text(
                        option.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: selected
                              ? Colors.white
                              : palette.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategories(BuildContext context) {
    final palette = context.palette;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _categories.map((category) {
          final isSelected = _isChipSelected(category);
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: BouncyTap(
              onTap: () => _onChipTapped(category),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryOrange : palette.surface,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primaryOrange
                        : palette.border,
                    width: 1,
                  ),
                  borderRadius: AppRadius.chip,
                ),
                child: Text(
                  category,
                  style: TextStyle(
                    color: isSelected ? Colors.white : palette.textSecondary,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBarbersList(BuildContext context, List<BarberShop> shops) {
    final palette = context.palette;

    if (shops.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              Icon(Icons.search_off, size: 48, color: palette.textMuted),
              const SizedBox(height: 12),
              Text(
                'Nenhuma barbearia encontrada',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Tente ajustar os filtros ou a busca.',
                style: TextStyle(color: palette.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: _clearAllFilters,
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.brandPurple,
                  side: BorderSide(color: palette.brandPurple),
                ),
                child: const Text('Limpar filtros'),
              ),
            ],
          ),
        ),
      );
    }

    if (ResponsiveLayout.isDesktopWeb(context)) {
      final cols = ResponsiveLayout.gridColumns(context);
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: shops.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: 22,
          mainAxisSpacing: 22,
          childAspectRatio: 0.92,
        ),
        itemBuilder: (context, index) => WebBarberGridCard(
          barberShop: shops[index],
          heroPrefix: 'explore-grid',
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: shops.length,
      itemBuilder: (context, index) {
        final shop = shops[index];
        return FadeSlideIn(
          delay: Duration(milliseconds: (index.clamp(0, 6)) * 40),
          child: BarberCard(
            barberShop: shop,
            heroTag: 'explore-list-${shop.id}',
            name: '${shop.name} - ${shop.subtitle}',
            address: shop.address,
            rating: shop.rating,
            distance: shop.distance,
            imageUrl: shop.imageUrl,
          ),
        );
      },
    );
  }
}
