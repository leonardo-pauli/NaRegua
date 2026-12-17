import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/app_icons.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/app_toast.dart';
import 'package:barber_flow/core/presentation/widgets/na_regua_ui.dart';
import 'package:barber_flow/core/presentation/widgets/shop_cover_placeholder.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/services/location_service.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/utils/external_launcher.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/cubit/home_barbers_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class BarbersMapPage extends StatefulWidget {
  final List<BarberShop>? shopsOverride;
  final TileProvider? tileProvider;

  const BarbersMapPage({
    super.key,
    this.shopsOverride,
    this.tileProvider,
  });

  @override
  State<BarbersMapPage> createState() => _BarbersMapPageState();
}

class _BarbersMapPageState extends State<BarbersMapPage> {
  // Brazil fallback center (São Paulo) when GPS and shop coordinates are absent.
  static const LatLng _fallbackCenter = LatLng(-23.55052, -46.633308);

  final MapController _mapController = MapController();
  final Map<String, LatLng> _geocodedCoords = <String, LatLng>{};
  final Set<String> _geocodingInFlight = <String>{};

  String? _selectedShopId;
  bool _onlyOpenNow = false;
  bool _locatingUser = false;
  bool _hasCenteredInitially = false;

  @override
  void initState() {
    super.initState();
    LocationService.instance.currentLocation.addListener(_onUserLocationChanged);
  }

  @override
  void dispose() {
    LocationService.instance.currentLocation.removeListener(
      _onUserLocationChanged,
    );
    _mapController.dispose();
    super.dispose();
  }

  void _onUserLocationChanged() {
    if (mounted) setState(() {});
  }

  LatLng? _coordsFor(BarberShop shop) {
    if (shop.latitude != null && shop.longitude != null) {
      return LatLng(shop.latitude!, shop.longitude!);
    }
    return _geocodedCoords[shop.id];
  }

  void _ensureMissingCoordsGeocoded(List<BarberShop> shops) {
    for (final shop in shops) {
      if (_coordsFor(shop) != null) continue;
      if (_geocodingInFlight.contains(shop.id)) continue;
      if (shop.address.trim().isEmpty) continue;

      _geocodingInFlight.add(shop.id);
      LocationService.instance.geocodeAddress(shop.address).then((coords) {
        if (!mounted) return;
        if (coords != null) {
          setState(() {
            _geocodedCoords[shop.id] = LatLng(
              coords.latitude,
              coords.longitude,
            );
          });
          _tryCenterInitially(shops);
        }
      });
    }
  }

  LatLng _resolveInitialCenter(List<BarberShop> shops) {
    final userLoc = LocationService.instance.currentLocation.value;
    if (userLoc != null) {
      return LatLng(userLoc.latitude, userLoc.longitude);
    }
    for (final shop in shops) {
      final pos = _coordsFor(shop);
      if (pos != null) return pos;
    }
    return _fallbackCenter;
  }

  void _tryCenterInitially(List<BarberShop> shops) {
    if (_hasCenteredInitially) return;
    final userLoc = LocationService.instance.currentLocation.value;
    LatLng? target;
    if (userLoc != null) {
      target = LatLng(userLoc.latitude, userLoc.longitude);
    } else {
      for (final shop in shops) {
        final pos = _coordsFor(shop);
        if (pos != null) {
          target = pos;
          break;
        }
      }
    }
    if (target != null) {
      _hasCenteredInitially = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          try {
            _mapController.move(target!, 14.0);
          } catch (_) {}
        }
      });
    }
  }

  Future<void> _centerOnUserLocation() async {
    if (_locatingUser) return;
    setState(() => _locatingUser = true);
    try {
      final loc = await LocationService.instance
          .requestAndFetchCurrentLocation();
      if (!mounted) return;
      if (loc != null) {
        _mapController.move(LatLng(loc.latitude, loc.longitude), 15.0);
      } else {
        AppToast.warning(
          context,
          'Não foi possível acessar seu GPS. Verifique as permissões de localização.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _locatingUser = false);
      }
    }
  }

  void _zoomBy(double delta) {
    final camera = _mapController.camera;
    final nextZoom = (camera.zoom + delta).clamp(4.0, 18.0);
    _mapController.move(camera.center, nextZoom);
  }

  List<BarberShop> _resolveShops(BuildContext context) {
    if (widget.shopsOverride != null) return widget.shopsOverride!;
    final state = context.watch<HomeBarbersCubit>().state;
    if (state is HomeBarbersLoaded) return state.shops;
    return const <BarberShop>[];
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final allShops = _resolveShops(context);
    _ensureMissingCoordsGeocoded(allShops);

    final filteredShops = _onlyOpenNow
        ? allShops.where((s) => s.isCurrentlyOpen()).toList()
        : allShops;

    final pinnedShops = <(BarberShop, LatLng)>[];
    for (final shop in filteredShops) {
      final pos = _coordsFor(shop);
      if (pos != null) {
        pinnedShops.add((shop, pos));
      }
    }

    BarberShop? selectedShop;
    if (_selectedShopId != null) {
      for (final shop in filteredShops) {
        if (shop.id == _selectedShopId) {
          selectedShop = shop;
          break;
        }
      }
    }
    selectedShop ??= pinnedShops.isNotEmpty ? pinnedShops.first.$1 : null;

    final userLoc = LocationService.instance.currentLocation.value;
    final initialCenter = _resolveInitialCenter(filteredShops);

    final markers = <Marker>[
      if (userLoc != null)
        Marker(
          point: LatLng(userLoc.latitude, userLoc.longitude),
          width: 34,
          height: 34,
          child: const _UserLocationDot(),
        ),
      for (final (shop, pos) in pinnedShops)
        Marker(
          point: pos,
          width: selectedShop?.id == shop.id ? 54 : 44,
          height: selectedShop?.id == shop.id ? 54 : 44,
          alignment: Alignment.topCenter,
          child: GestureDetector(
            onTap: () {
              setState(() => _selectedShopId = shop.id);
              _mapController.move(pos, _mapController.camera.zoom.clamp(14.5, 18.0));
            },
            child: _BarberPinMarker(
              isSelected: selectedShop?.id == shop.id,
              isOpen: shop.isCurrentlyOpen(),
            ),
          ),
        ),
    ];

    final isDesktopWeb = ResponsiveLayout.isDesktopWeb(context);

    final mapWidget = FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: initialCenter,
        initialZoom: 13.5,
        minZoom: 4,
        maxZoom: 18,
        onTap: (_, _) {
          if (_selectedShopId != null) {
            setState(() => _selectedShopId = null);
          }
        },
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.barberflow.naregua',
          tileProvider: widget.tileProvider,
        ),
        MarkerLayer(markers: markers),
      ],
    );

    if (isDesktopWeb) {
      return Scaffold(
        backgroundColor: palette.scaffold,
        body: Row(
          children: [
            Container(
              width: 380,
              decoration: BoxDecoration(
                color: palette.surface,
                border: Border(right: BorderSide(color: palette.border)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                    decoration: BoxDecoration(
                      color: AppColors.deepPlum,
                      border: Border(
                        bottom: BorderSide(color: palette.border),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: GestureDetector(
                                onTap: () => Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  AppRouter.home,
                                  (route) => false,
                                ),
                                child: const NaReguaLogo(height: 24),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(
                                Icons.chevron_left_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                              label: const Text(
                                'Voltar',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.22),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                minimumSize: const Size(0, 32),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Mapa de Barbearias',
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () {
                                Navigator.pushReplacementNamed(
                                  context,
                                  AppRouter.exploreBarbers,
                                );
                              },
                              icon: const Icon(
                                Icons.list_rounded,
                                size: 17,
                                color: AppColors.orangeLight,
                              ),
                              label: const Text(
                                'Ver em lista',
                                style: TextStyle(
                                  color: AppColors.orangeLight,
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
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${pinnedShops.length} ${pinnedShops.length == 1 ? 'barbearia' : 'barbearias'}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: palette.textSecondary,
                          ),
                        ),
                        FilterChip(
                          label: const Text('Aberto agora'),
                          selected: _onlyOpenNow,
                          selectedColor: AppColors.primaryOrange,
                          checkmarkColor: AppColors.white,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _onlyOpenNow
                                ? AppColors.white
                                : palette.textPrimary,
                          ),
                          backgroundColor: palette.surfaceElevated,
                          onSelected: (v) => setState(() => _onlyOpenNow = v),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: palette.divider),
                  Expanded(
                    child: filteredShops.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: _EmptyMapNotice(
                                onlyOpenNow: _onlyOpenNow,
                                onClearFilter: _onlyOpenNow
                                    ? () => setState(() => _onlyOpenNow = false)
                                    : null,
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(14),
                            itemCount: filteredShops.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final shop = filteredShops[index];
                              final isSelected = selectedShop?.id == shop.id;
                              final isOpen = shop.isCurrentlyOpen();
                              final pos = _coordsFor(shop);

                              return InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () {
                                  setState(() => _selectedShopId = shop.id);
                                  if (pos != null) {
                                    _mapController.move(
                                      pos,
                                      _mapController.camera.zoom
                                          .clamp(14.5, 18.0),
                                    );
                                  }
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primaryOrange
                                            .withValues(alpha: 0.08)
                                        : palette.surfaceElevated,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primaryOrange
                                          : palette.border,
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: SizedBox(
                                          width: 54,
                                          height: 54,
                                          child: shop.imageUrl.trim().isNotEmpty
                                              ? AppNetworkImage(
                                                  imageUrl: shop.imageUrl,
                                                  fit: BoxFit.cover,
                                                  errorWidget: (_, _, _) =>
                                                      const ShopCoverPlaceholder(
                                                        width: 54,
                                                        height: 54,
                                                        iconSize: 22,
                                                      ),
                                                )
                                              : const ShopCoverPlaceholder(
                                                  width: 54,
                                                  height: 54,
                                                  iconSize: 22,
                                                ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    shop.name,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color:
                                                          palette.textPrimary,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Container(
                                                  width: 8,
                                                  height: 8,
                                                  decoration: BoxDecoration(
                                                    color: isOpen
                                                        ? const Color(
                                                            0xFF10B981,
                                                          )
                                                        : Colors.red.shade400,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              shop.address,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: palette.textSecondary,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.star_rounded,
                                                  size: 14,
                                                  color: Colors.amber,
                                                ),
                                                const SizedBox(width: 3),
                                                Text(
                                                  shop.rating
                                                      .toStringAsFixed(1),
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color: palette.textPrimary,
                                                  ),
                                                ),
                                                const Spacer(),
                                                Text(
                                                  isOpen ? 'Aberto' : 'Fechado',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                    color: isOpen
                                                        ? const Color(
                                                            0xFF10B981,
                                                          )
                                                        : Colors.red.shade400,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  mapWidget,
                  Positioned(
                    right: 20,
                    top: 20,
                    child: Column(
                      children: [
                        _FloatingCircleButton(
                          icon: Icons.add_rounded,
                          tooltip: 'Aumentar zoom',
                          onTap: () => _zoomBy(1.2),
                        ),
                        const SizedBox(height: 8),
                        _FloatingCircleButton(
                          icon: Icons.remove_rounded,
                          tooltip: 'Diminuir zoom',
                          onTap: () => _zoomBy(-1.2),
                        ),
                        const SizedBox(height: 12),
                        _FloatingCircleButton(
                          icon: _locatingUser
                              ? Icons.hourglass_top_rounded
                              : Icons.my_location_rounded,
                          iconColor: AppColors.primaryOrange,
                          tooltip: 'Minha localização',
                          onTap: _centerOnUserLocation,
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 16,
                    bottom: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: palette.surface.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '© OpenStreetMap',
                        style: TextStyle(
                          fontSize: 10,
                          color: palette.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  if (selectedShop != null)
                    Positioned(
                      right: 20,
                      bottom: 20,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: _SelectedShopCard(
                          shop: selectedShop,
                          resolvedCoords: _coordsFor(selectedShop),
                          onOpenDetails: () {
                            Navigator.pushNamed(
                              context,
                              AppRouter.barberDetail,
                              arguments: selectedShop,
                            );
                          },
                          onOpenRoute: () {
                            final coords = _coordsFor(selectedShop!);
                            ExternalLauncher.openMaps(
                              context,
                              address: selectedShop.address,
                              latitude:
                                  coords?.latitude ?? selectedShop.latitude,
                              longitude:
                                  coords?.longitude ?? selectedShop.longitude,
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: palette.scaffold,
      body: Stack(
        children: [
          mapWidget,

          // Top floating controls
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _FloatingCircleButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: 'Voltar',
                          onTap: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            height: 46,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: palette.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: palette.border),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.14),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.map_outlined,
                                  color: palette.brandOrange,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    pinnedShops.isEmpty
                                        ? 'Mapa de Barbearias'
                                        : '${pinnedShops.length} ${pinnedShops.length == 1 ? 'barbearia' : 'barbearias'} no mapa',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _FloatingCircleButton(
                          icon: Icons.list_rounded,
                          tooltip: 'Ver em lista',
                          onTap: () {
                            Navigator.pushReplacementNamed(
                              context,
                              AppRouter.exploreBarbers,
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Material(
                          color: _onlyOpenNow
                              ? AppColors.primaryOrange
                              : palette.surface,
                          borderRadius: BorderRadius.circular(20),
                          elevation: 3,
                          child: InkWell(
                            onTap: () =>
                                setState(() => _onlyOpenNow = !_onlyOpenNow),
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.access_time_rounded,
                                    size: 15,
                                    color: _onlyOpenNow
                                        ? AppColors.white
                                        : palette.textPrimary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Aberto agora',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: _onlyOpenNow
                                          ? AppColors.white
                                          : palette.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Right side zoom + GPS buttons
          Positioned(
            right: 16,
            bottom: selectedShop != null ? 216 : 36,
            child: Column(
              children: [
                _FloatingCircleButton(
                  icon: Icons.add_rounded,
                  tooltip: 'Aumentar zoom',
                  onTap: () => _zoomBy(1.2),
                ),
                const SizedBox(height: 8),
                _FloatingCircleButton(
                  icon: Icons.remove_rounded,
                  tooltip: 'Diminuir zoom',
                  onTap: () => _zoomBy(-1.2),
                ),
                const SizedBox(height: 12),
                _FloatingCircleButton(
                  icon: _locatingUser
                      ? Icons.hourglass_top_rounded
                      : Icons.my_location_rounded,
                  iconColor: AppColors.primaryOrange,
                  tooltip: 'Minha localização',
                  onTap: _centerOnUserLocation,
                ),
              ],
            ),
          ),

          // OpenStreetMap subtle attribution
          Positioned(
            left: 12,
            bottom: selectedShop != null ? 204 : 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: palette.surface.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '© OpenStreetMap',
                style: TextStyle(fontSize: 10, color: palette.textSecondary),
              ),
            ),
          ),

          // Bottom preview card for selected barbershop or empty notice
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              top: false,
              child: selectedShop != null
                  ? _SelectedShopCard(
                      shop: selectedShop,
                      resolvedCoords: _coordsFor(selectedShop),
                      onOpenDetails: () {
                        Navigator.pushNamed(
                          context,
                          AppRouter.barberDetail,
                          arguments: selectedShop,
                        );
                      },
                      onOpenRoute: () {
                        final coords = _coordsFor(selectedShop!);
                        ExternalLauncher.openMaps(
                          context,
                          address: selectedShop.address,
                          latitude: coords?.latitude ?? selectedShop.latitude,
                          longitude: coords?.longitude ?? selectedShop.longitude,
                        );
                      },
                    )
                  : _EmptyMapNotice(
                      onlyOpenNow: _onlyOpenNow,
                      onClearFilter: _onlyOpenNow
                          ? () => setState(() => _onlyOpenNow = false)
                          : null,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarberPinMarker extends StatelessWidget {
  final bool isSelected;
  final bool isOpen;

  const _BarberPinMarker({
    required this.isSelected,
    required this.isOpen,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isSelected ? AppColors.primaryOrange : AppColors.darkNavy;
    final size = isSelected ? 42.0 : 34.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.28),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: AppIcons.scissorsComb(
                  color: AppColors.white,
                  size: isSelected ? 20 : 16,
                ),
              ),
            ),
            Positioned(
              right: -1,
              top: -1,
              child: Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  color: isOpen ? const Color(0xFF10B981) : Colors.red.shade400,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 1.5),
                ),
              ),
            ),
          ],
        ),
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}

class _UserLocationDot extends StatelessWidget {
  const _UserLocationDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.22),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: Colors.blue.shade600,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.white, width: 2.5),
          ),
        ),
      ),
    );
  }
}

class _FloatingCircleButton extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String tooltip;
  final VoidCallback onTap;

  const _FloatingCircleButton({
    required this.icon,
    this.iconColor,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: palette.surface,
        shape: const CircleBorder(),
        elevation: 4,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              icon,
              color: iconColor ?? palette.textPrimary,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectedShopCard extends StatelessWidget {
  final BarberShop shop;
  final LatLng? resolvedCoords;
  final VoidCallback onOpenDetails;
  final VoidCallback onOpenRoute;

  const _SelectedShopCard({
    required this.shop,
    required this.resolvedCoords,
    required this.onOpenDetails,
    required this.onOpenRoute,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isOpen = shop.isCurrentlyOpen();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 68,
                  height: 68,
                  child: shop.imageUrl.trim().isNotEmpty
                      ? AppNetworkImage(
                          imageUrl: shop.imageUrl,
                          fit: BoxFit.cover,
                          errorWidget: (_, _, _) => const ShopCoverPlaceholder(
                            width: 68,
                            height: 68,
                            iconSize: 28,
                          ),
                        )
                      : const ShopCoverPlaceholder(
                          width: 68,
                          height: 68,
                          iconSize: 28,
                        ),
                ),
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
                            shop.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isOpen
                                ? const Color(0xFF10B981).withValues(alpha: 0.16)
                                : Colors.red.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isOpen ? 'Aberto' : 'Fechado',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isOpen
                                  ? const Color(0xFF10B981)
                                  : Colors.red.shade400,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      shop.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: Colors.amber,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          shop.rating.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: palette.textPrimary,
                          ),
                        ),
                        if (shop.distance.trim().isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(
                            '• ${shop.distance}',
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: onOpenRoute,
                    icon: const Icon(Icons.directions_rounded, size: 18),
                    label: const Text(
                      'Traçar rota',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: palette.brandPurple,
                      side: BorderSide(color: palette.brandPurple),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: onOpenDetails,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryOrange,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Ver barbearia',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyMapNotice extends StatelessWidget {
  final bool onlyOpenNow;
  final VoidCallback? onClearFilter;

  const _EmptyMapNotice({
    required this.onlyOpenNow,
    this.onClearFilter,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.location_searching_rounded,
            color: palette.brandOrange,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              onlyOpenNow
                  ? 'Nenhuma barbearia aberta localizada no mapa agora.'
                  : 'Nenhuma barbearia com localização disponível no mapa.',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: palette.textPrimary,
              ),
            ),
          ),
          if (onClearFilter != null)
            TextButton(
              onPressed: onClearFilter,
              child: const Text('Mostrar todas'),
            ),
        ],
      ),
    );
  }
}
